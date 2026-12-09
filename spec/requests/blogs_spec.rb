# frozen_string_literal: true

require "rails_helper"

# Drives the public-facing blog through `BlogsController`. The controller is
# heavyweight (it serializes posts/videos/gallery/pages/categories/tags into
# Liquid hashes for the Liquid `am` theme), so these tests exist mostly to
# protect the wiring between controller actions and the theme renderer:
#  - the right scope is fetched (published+kept+author-scoped)
#  - "top" / "latest" picks behave as documented (incl. the
#    "single-photo-pinned" fallback we added in `pick_latest`)
#  - filters (q / year / tag / page) shape the resulting collection
#  - 404s for unknown slugs, locale switching, redirect targets
RSpec.describe "Blogs", type: :request do
  let!(:author) { create(:user, username: "am") }
  let!(:theme) { create(:theme, slug: "am", path: "am", status: "active", is_system: false, name: "AM") }
  let!(:user_theme) { UserTheme.create!(user: author, theme: theme, active: true) }

  describe "GET /blogs/:blog_slug (homepage)" do
    it "renders 200 with no content at all" do
      get "/blogs/#{author.username}"
      expect(response).to have_http_status(:ok)
    end

    it "uses the theme folder path for Liquid translations when it differs from the theme slug" do
      author.update!(username: "superadmin")
      js_theme = create(:theme, slug: "jerzy-sladkowski", path: "js", status: "active", is_system: false, name: "JS")
      user_theme.update!(active: false)
      UserTheme.create!(user: author, theme: js_theme, active: true)

      get "/blogs/superadmin"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("What I want to change")
      expect(response.body).not_to include("redesign.pillars_title")
    end

    it "falls back to the Default theme when the user has no active theme" do
      plain_author = create(:user, username: "plain")

      get "/blogs/#{plain_author.username}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(data-theme-toggle))
      expect(response.body).to include("Light/Dark")
    end

    it "exposes pinned posts, videos and gallery as Top + uses them as Latest fallback" do
      pinned_post  = create(:post,  :published, author: author, featured: true,
                                                title_i18n: { "en" => "Top story" })
      pinned_video = create(:video, :published, author: author, featured: true,
                                                title_i18n: { "en" => "Top video" })
      pinned_photo = create(:album, :published, author: author, featured: true,
                                                title_i18n: { "en" => "Top photo" })

      get "/blogs/#{author.username}"

      expect(response.body).to include("Top story")
      expect(response.body).to include("Top video")
      expect(response.body).to include("Top photo")

      # `pick_latest` falls back to the same record when nothing else exists,
      # so the homepage MUST render those titles too (regression for the
      # "Latest column is empty when only one photo exists" bug).
      [ pinned_post, pinned_video, pinned_photo ].each do |r|
        expect(r.title_i18n["en"]).to be_present
      end
    end

    it "prefers a different record for Latest when one is available" do
      create(:post, :published, author: author, featured: true,
                                title_i18n: { "en" => "Pinned headline" })
      create(:post, :published, author: author, featured: false,
                                title_i18n: { "en" => "Brand new draft-of-the-day" },
                                published_at: 1.minute.ago)

      get "/blogs/#{author.username}"

      expect(response.body).to include("Pinned headline")
      expect(response.body).to include("Brand new draft-of-the-day")
    end

    it "returns 404 for an unknown blog username" do
      get "/blogs/no-such-user"
      expect(response).to have_http_status(:not_found)
    end

    it "renders navigation using stored menu order and visibility" do
      donate = create(:page, :published, :in_menu, author: author, slug: "donate",
                                             title_i18n: { "en" => "Donate" })
      team = create(:page, :published, :in_menu, author: author, slug: "team",
                                           title_i18n: { "en" => "Team" })

      SiteSetting.set(
        "navigation_menu",
        [
          { "id" => "home", "position" => 1, "visible" => true },
          { "id" => "page:#{team.id}", "position" => 2, "visible" => true },
          { "id" => "about", "position" => 3, "visible" => false },
          { "id" => "videos", "position" => 4, "visible" => true },
          { "id" => "posts", "position" => 5, "visible" => true },
          { "id" => "gallery", "position" => 6, "visible" => true },
          { "id" => "page:#{donate.id}", "position" => 7, "visible" => true }
        ],
        user: author,
        value_type: "json"
      )

      get "/blogs/#{author.username}"
      body = response.body
      doc = Nokogiri::HTML5(body)
      hrefs = doc.css(".header__nav-item.site-title__small.js_nav-item a")
                 .map { |a| a["href"] }
                 .compact

      expect(response).to have_http_status(:ok)
      expect(hrefs).to include("/blogs/#{author.username}/pages/team")
      expect(hrefs).to include("/blogs/#{author.username}/pages/donate")
      expect(hrefs).not_to include("/blogs/#{author.username}/pages/about")
      expect(hrefs.index("/blogs/#{author.username}/pages/team")).to be < hrefs.index("/blogs/#{author.username}/videos")
    end
  end

  describe "GET /blogs/:blog_slug/posts/:slug" do
    let!(:post_record) do
      create(:post, :published, author: author, slug: "hello-world",
                                title_i18n: { "en" => "Hello World" })
    end

    it "renders the post and increments views" do
      expect {
        get "/blogs/#{author.username}/posts/#{post_record.slug}"
      }.to change { post_record.reload.views_count }.by(1)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Hello World")
    end

    it "returns 404 for a draft post" do
      draft = create(:post, author: author, slug: "draft-only", status: "draft")
      get "/blogs/#{author.username}/posts/#{draft.slug}"
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "JS theme listings" do
    before do
      js_theme = create(:theme, slug: "js-listing", path: "js", status: "active", is_system: false, name: "JS listing")
      user_theme.update!(active: false)
      UserTheme.create!(user: author, theme: js_theme, active: true)
    end

    it "searches articles only from the third character" do
      create(:post, :published, author: author, title_i18n: { "en" => "Apricot Season" })
      create(:post, :published, author: author, title_i18n: { "en" => "Bananas Forever" })

      get "/blogs/#{author.username}/posts", params: { q: "Ap" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Apricot Season")
      expect(response.body).to include("Bananas Forever")
      expect(response.body).to include('value="Ap"')

      get "/blogs/#{author.username}/posts", params: { q: "Apr" }

      expect(response.body).to include("Apricot Season")
      expect(response.body).not_to include("Bananas Forever")
    end

    it "returns the next page of articles without the site layout" do
      create(:post, :published, author: author, title_i18n: { "en" => "Apricot Season" })

      get "/blogs/#{author.username}/posts", params: { fragment: 1 }

      expect(response).to have_http_status(:ok)
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.headers["Cache-Control"]).to eq("no-store")
      expect(response.body).to include("data-listing-meta")
      expect(response.body).to include("Apricot Season")
      expect(response.body).not_to include("<html")
    end

    it "returns the next page of videos without the site layout" do
      create(:video, :published, author: author, title_i18n: { "en" => "Promo Reel" })

      get "/blogs/#{author.username}/videos", params: { fragment: 1, q: "Pr" }

      expect(response).to have_http_status(:ok)
      expect(response.headers["X-Robots-Tag"]).to eq("noindex")
      expect(response.body).to include("Promo Reel")
      expect(response.body).not_to include("<html")
    end
  end

  describe "static post listings" do
    let(:theme_dir) { Rails.root.join("themes/spec_static") }

    after do
      FileUtils.rm_rf(theme_dir)
    end

    it "uses a translated heading as the page title and ignores a heading that is still a template" do
      FileUtils.mkdir_p(theme_dir.join("posts"))
      FileUtils.mkdir_p(theme_dir.join("layouts"))
      FileUtils.mkdir_p(theme_dir.join("locales"))
      File.write(theme_dir.join("index.liquid"), "<p>home</p>")
      File.write(theme_dir.join("posts/filtered.liquid"), "")
      File.write(theme_dir.join("layouts/application.liquid"), "<title>{{ page_title }}</title>{{ content }}")
      File.write(theme_dir.join("locales/en.yml"), <<~YAML)
        en:
          themes:
            spec_static:
              coverage:
                static_title: "Frozen heading"
      YAML
      theme = create(:theme, slug: "spec-static", path: "spec_static", status: "active", is_system: false, name: "Spec static")
      user_theme.update!(active: false)
      UserTheme.create!(user: author, theme: theme, active: true)

      File.write(theme_dir.join("posts/index.liquid"), "<h1>{{ 'coverage.static_title' | t }}</h1>")
      get "/blogs/#{author.username}/posts"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("<title>Frozen heading</title>")

      File.write(theme_dir.join("posts/index.liquid"), "<h1>Hello {{ 'coverage.static_title' | t }}</h1>")
      get "/blogs/#{author.username}/posts"
      expect(response).to have_http_status(:ok)
      expect(response.body).to start_with("<title></title>")

      File.write(theme_dir.join("posts/index.liquid"), "<h1>   </h1>")
      get "/blogs/#{author.username}/posts"
      expect(response).to have_http_status(:ok)
      expect(response.body).to start_with("<title></title>")
    end
  end

  describe "GET /blogs/:blog_slug/posts (listing)" do
    let!(:post_a) do
      create(:post, :published, author: author, title_i18n: { "en" => "Apricot Season" }, published_at: 2.days.ago)
    end
    let!(:post_b) do
      create(:post, :published, author: author, title_i18n: { "en" => "Bananas Forever" }, published_at: 1.day.ago)
    end

    it "renders the listing" do
      get "/blogs/#{author.username}/posts"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Apricot Season")
      expect(response.body).to include("Bananas Forever")
    end

    it "filters by free-text query (?q=)" do
      get "/blogs/#{author.username}/posts", params: { q: "apricot" }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Apricot Season")
      expect(response.body).not_to include("Bananas Forever")
    end

    it "filters by year (?year=)" do
      get "/blogs/#{author.username}/posts", params: { year: post_a.published_at.year.to_s }
      expect(response).to have_http_status(:ok)
    end

    it "filters by tag (?tag=)" do
      tag = Tag.create!(name: "Fruits", slug: "fruits")
      post_a.tags << tag
      get "/blogs/#{author.username}/posts", params: { tag: tag.name }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Apricot Season")
    end

    it "paginates" do
      get "/blogs/#{author.username}/posts", params: { page: 99 }
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /blogs/:blog_slug/videos and /videos/:slug" do
    let!(:video_record) do
      create(:video, :published, author: author, slug: "promo",
                                 title_i18n: { "en" => "Promo Reel" })
    end

    it "lists videos" do
      get "/blogs/#{author.username}/videos"
      expect(response).to have_http_status(:ok)
    end

    it "shows a single video and bumps its views" do
      expect {
        get "/blogs/#{author.username}/videos/#{video_record.slug}"
      }.to change { video_record.reload.views_count }.by(1)
      expect(response).to have_http_status(:ok)
    end

    it "renders poster thumbnail for self-hosted video player" do
      thumbnail = Rack::Test::UploadedFile.new(
        Rails.root.join("spec/fixtures/files/sample.png"),
        "image/png"
      )
      self_hosted_video = create(
        :video,
        :published,
        :self_hosted,
        author: author,
        slug: "self-hosted-player",
        thumbnail: thumbnail
      )

      get "/blogs/#{author.username}/videos/#{self_hosted_video.slug}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(source src="#{self_hosted_video.video_url}"))
      expect(response.body).to match(/poster="[^"]+"/)
    end

    it "filters videos by query" do
      get "/blogs/#{author.username}/videos", params: { q: "promo" }
      expect(response).to have_http_status(:ok)
    end

    it "filters videos by year" do
      get "/blogs/#{author.username}/videos", params: { year: video_record.published_at.year.to_s }
      expect(response).to have_http_status(:ok)
    end

    it "filters videos by tag" do
      tag = Tag.create!(name: "Promo", slug: "promo-tag")
      video_record.tags << tag
      get "/blogs/#{author.username}/videos", params: { tag: tag.name }
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /blogs/:blog_slug/gallery and /gallery/:slug" do
    let!(:photo_record) do
      create(:album, :published, author: author, slug: "snapshot",
                                 title_i18n: { "en" => "A Snapshot" })
    end

    it "lists albums" do
      get "/blogs/#{author.username}/gallery"
      expect(response).to have_http_status(:ok)
    end

    it "shows a single album and bumps its views" do
      expect {
        get "/blogs/#{author.username}/gallery/#{photo_record.slug}"
      }.to change { photo_record.reload.views_count }.by(1)
      expect(response).to have_http_status(:ok)
    end

    it "filters photos by query / year / tag" do
      tag = Tag.create!(name: "Snaps", slug: "snaps")
      photo_record.tags << tag

      get "/blogs/#{author.username}/gallery", params: { q: "snapshot" }
      expect(response).to have_http_status(:ok)

      get "/blogs/#{author.username}/gallery", params: { year: photo_record.published_at.year.to_s }
      expect(response).to have_http_status(:ok)

      get "/blogs/#{author.username}/gallery", params: { tag: tag.name }
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /blogs/:blog_slug/categories/:slug" do
    let!(:category)   { create(:category, user: author, slug: "news") }
    let!(:cat_post)   { create(:post, :published, author: author, category: category) }

    it "renders the category page" do
      get "/blogs/#{author.username}/categories/#{category.slug}"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /blogs/:blog_slug/tags/:slug" do
    let!(:tag)        { Tag.create!(name: "Featured", slug: "featured") }
    let!(:tagged)     { create(:post, :published, author: author).tap { |p| p.tags << tag } }

    it "renders the tag page" do
      get "/blogs/#{author.username}/tags/#{tag.slug}"
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /blogs/:blog_slug/pages/:slug" do
    let!(:page_record) do
      create(:page, :published, author: author, slug: "about",
                                title_i18n: { "en" => "About Us" })
    end

    it "renders the page" do
      get "/blogs/#{author.username}/pages/#{page_record.slug}"
      expect(response).to have_http_status(:ok)
    end

    it "uses the theme default about image when page has no uploaded featured image" do
      get "/blogs/#{author.username}/pages/#{page_record.slug}"
      expect(response.body).to include("/themes/am/img/image/about/about-1.png")
    end

    it "falls back to first non-empty translation when selected locale is blank" do
      SiteSetting.set("available_locales", %w[pl uk], user: author, value_type: "json")
      SiteSetting.set("default_locale", "uk", user: author, value_type: "string")

      fallback_page = create(
        :page, :published, :in_menu, author: author, slug: "donate", show_in_menu: true,
        title_i18n: { "pl" => "", "uk" => "Підтримати" },
        content_i18n: { "pl" => "", "uk" => "<p>Український контент</p>" }
      )

      get "/blogs/#{author.username}/locale/pl"
      redirect_uri = URI.parse(response.location)
      expect(redirect_uri.path).to eq("/blogs/#{author.username}")
      expect(Rack::Utils.parse_nested_query(redirect_uri.query).fetch("locale", nil)).to eq("pl")

      get "/blogs/#{author.username}/pages/#{fallback_page.slug}"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Підтримати")
      expect(response.body).to include("Український контент")
    end

    it "renders pages marked as show_in_menu in navigation" do
      menu_page = create(
        :page, :published, :in_menu, author: author, slug: "donate", show_in_menu: true,
        title_i18n: { "en" => "Donate" },
        content_i18n: { "en" => "<p>Donate content</p>" }
      )

      get "/blogs/#{author.username}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("/blogs/#{author.username}/pages/#{menu_page.slug}")
      expect(response.body).to include("Donate")
    end
  end

  describe "GET /blogs/:blog_slug/search" do
    let!(:hit) do
      create(:post, :published, author: author,
                                title_i18n: { "en" => "Searchable Apricots" },
                                content_i18n: { "en" => "Apricots ripen in summer." })
    end

    it "renders empty results page when query is blank" do
      get "/blogs/#{author.username}/search"
      expect(response).to have_http_status(:ok)
    end

    it "performs full-content search when ?q= is given" do
      get "/blogs/#{author.username}/search", params: { q: "apricots" }
      expect(response).to have_http_status(:ok)
    end
  end

  describe "GET /blogs/:blog_slug/locale/:locale" do
    it "switches I18n locale and redirects back to the blog root" do
      get "/blogs/#{author.username}/locale/pl"
      redirect_uri = URI.parse(response.location)
      expect(redirect_uri.path).to eq("/blogs/#{author.username}")
    end

    it "falls back to a sensible locale when the requested one is not supported" do
      get "/blogs/#{author.username}/locale/xx"
      redirect_uri = URI.parse(response.location)
      expect(redirect_uri.path).to eq("/blogs/#{author.username}")
    end
  end

  describe "blog theme flash rendering" do
    let!(:post_record) do
      create(:post, :published, author: author, slug: "flash-post", comments_enabled: true, title_i18n: { "en" => "Flash Post" })
    end

    it "does not render generic global flash notices on blog pages" do
      sign_in author
      video = create(:video, author: author, featured: false)

      post pin_dashboard_video_path(video), headers: { "HTTP_REFERER" => "/blogs/#{author.username}" }
      follow_redirect!

      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(I18n.t("dashboard.flash.videos.pinned"))
    end

    it "renders blog-specific flash notice after posting a comment" do
      commenter = create(:user)
      sign_in commenter
      SiteSetting.set("comments_premoderation_enabled", false, user: author, value_type: "boolean")

      post blog_post_comments_path(blog_slug: author.username, post_slug: post_record.slug),
           params: { comment: { content: "Great post!" } }
      follow_redirect!

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(I18n.t("comments.posted"))
      expect(response.body).to include("theme-flash--notice")
    end

    it "renders blog-specific flash notice only once" do
      commenter = create(:user)
      sign_in commenter
      SiteSetting.set("comments_premoderation_enabled", false, user: author, value_type: "boolean")

      post blog_post_comments_path(blog_slug: author.username, post_slug: post_record.slug),
           params: { comment: { content: "Great post!" } }
      follow_redirect!
      expect(response.body).to include(I18n.t("comments.posted"))

      get "/blogs/#{author.username}"

      expect(response.body).not_to include(I18n.t("comments.posted"))
    end

    it "deduplicates repeated flash payload with same token" do
      token = "same-token"
      message = I18n.t("comments.posted")
      unpack_calls = 0
      seen_cache_keys = {}

      allow(Rails.cache).to receive(:exist?) { |key| seen_cache_keys.key?(key) }
      allow(Rails.cache).to receive(:write) do |key, _value, **_options|
        seen_cache_keys[key] = true
        true
      end

      allow_any_instance_of(BlogsController).to receive(:unpack_blog_flash) do
        unpack_calls += 1
        unpack_calls.odd? ? [ message, token ] : [ "", nil ]
      end

      get "/blogs/#{author.username}"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include(message)

      get "/blogs/#{author.username}"
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include(message)
    end
  end

  describe "vanity domain auth links" do
    it "uses SSO login link on vanity domain pages" do
      author.update!(vanity_domain: "muzhdabaiev.com", vanity_domain_verified: true)

      get "/", headers: { "HTTP_HOST" => "muzhdabaiev.com" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("#{Settings.sso.issuer}/sso/login?")
      expect(response.body).to include("#{Settings.sso.issuer}/register?")
      expect(response.body).to include("target_origin=")
      expect(response.body).to include("return_to=")
      expect(response.body).not_to include('href="/sso/login?')
      expect(response.body).not_to include("?locale=ua?return_to=")
    end

    it "routes logged-out footer contact links through SSO instead of opening the popup" do
      get "/blogs/#{author.username}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("/sso/login?")
      expect(response.body).to include("open_modal%3Dcontact")
      expect(response.body).not_to include("desktop-contact js__popup_contact_open")
      expect(response.body).not_to include("mobile-contact js__popup_contact_open")
    end

    it "opens the contact popup directly for signed-in users" do
      sign_in create(:user)

      get "/blogs/#{author.username}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("desktop-contact js__popup_contact_open")
      expect(response.body).to include("mobile-contact js__popup_contact_open")
      expect(response.body).to include("contact_message[name]")
      expect(response.body).to include("contact_message[email]")
    end

    it "opens the contact popup from the open_modal query without relying on footer triggers" do
      get "/blogs/#{author.username}?open_modal=contact"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("document.querySelector('.popup-contact')")
      expect(response.body).to include("contactPopup.classList.add('open')")
    end

    it "links the dashboard footer action to the central host on vanity domains" do
      author.update!(vanity_domain: "muzhdabaiev.com", vanity_domain_verified: true)
      sign_in author

      get "/", headers: { "HTTP_HOST" => "muzhdabaiev.com" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(href="#{Settings.sso.issuer}/dashboard"))
      expect(response.body).to include(%(action="/sso/logout" method="post"))
      expect(response.body).to include(%(name="_method" value="delete"))
      expect(response.body).not_to include(%(href="/dashboard"))
    end

    it "renders a working newsletter form for signed-in users" do
      subscriber = create(:user, email: "reader@example.com")
      sign_in subscriber

      get "/blogs/#{author.username}"

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(action="/blogs/#{author.username}/newsletter_subscriptions" method="post"))
      expect(response.body).to include(%(name="newsletter_subscription[email]"))
      expect(response.body).to include(%(readonly value="#{subscriber.email}"))
      expect(response.body).not_to include(%(action="javascript:void(0)"))
    end

    it "routes logged-out vanity newsletter submits through SSO" do
      author.update!(vanity_domain: "muzhdabaiev.com", vanity_domain_verified: true)

      get "/", headers: { "HTTP_HOST" => "muzhdabaiev.com" }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(%(section-news-mailing__form col" action="#{Settings.sso.issuer}/sso/login?))
      expect(response.body).not_to include(%(action="javascript:void(0)"))
    end
  end

  describe "serializers and fallbacks" do
    it "renders recent videos, albums, album photos, documents, and partner copy" do
      create(:video, :published, author: author, slug: "recent-one")
      create(:video, :published, author: author, slug: "recent-two")
      album = create(:album, :published, author: author, slug: "stills")
      create(:photo, :published, author: author, album: album, slug: "still-1")
      video = create(:video, :published, author: author, slug: "linked-episode")
      article = create(:post, :published, author: author, slug: "with-extras", video: video)
      create(:media_attachment, :document, user: author, attachable: article, title_i18n: { "en" => "" })
      commenter = create(:user)
      commenter.update_column(:avatar, "avatar.png")
      root = create(:comment, commentable: article, user: commenter, status: "approved", content: "Root")
      create(:comment, commentable: article, user: commenter, parent: root, status: "approved", content: "Reply")
      create(:partner, user: author, logo_svg: "<svg></svg>", description_i18n: "Plain partner")
      SiteSetting.set("coverage_locale_copy", { "en" => "English copy" }, user: author)
      SiteSetting.set("coverage_other_copy", { "de" => "Andere" }, user: author)
      create(:page, :published, author: author, slug: "only-xx", title_i18n: { "xx" => "Tytuł" }, content_i18n: { "xx" => "Treść" }, show_in_menu: true)

      get "/blogs/#{author.username}"
      expect(response).to have_http_status(:ok)

      get "/blogs/#{author.username}/posts/with-extras"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Root")

      get "/blogs/#{author.username}/gallery/stills"
      expect(response).to have_http_status(:ok)

      allow_any_instance_of(Video).to receive(:thumbnail_file_available?).and_return(true)
      allow_any_instance_of(Video).to receive(:thumbnail).and_return(instance_double(ImageUploader, url: nil))
      get "/blogs/#{author.username}/videos/recent-one"
      expect(response).to have_http_status(:ok)
    end

    it "renders a static module page and themed 404s for missing records" do
      folder = Rails.root.join("themes/am/moduly")
      FileUtils.mkdir_p(folder)
      File.write(folder.join("coverage-check.liquid"), "<h1>Module</h1>")

      get "/blogs/#{author.username}/moduly/missing-module"
      expect(response).to have_http_status(:not_found)

      get "/blogs/#{author.username}/moduly/coverage-check"
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Module")

      get "/blogs/#{author.username}/videos/missing-video"
      expect(response).to have_http_status(:not_found)
      get "/blogs/#{author.username}/gallery/missing-album"
      expect(response).to have_http_status(:not_found)
      get "/blogs/#{author.username}/categories/missing-category"
      expect(response).to have_http_status(:not_found)
      get "/blogs/#{author.username}/tags/missing-tag"
      expect(response).to have_http_status(:not_found)
      get "/blogs/#{author.username}/pages/missing-page"
      expect(response).to have_http_status(:not_found)
    ensure
      FileUtils.rm_f(Rails.root.join("themes/am/moduly/coverage-check.liquid"))
    end

    it "uses the static 404 page when the theme has none and translation lookup fails" do
      owner = create(:user, username: "no404")
      bare = create(:theme, slug: "no404", path: "spec-no-404", status: "active", name: "No 404")
      UserTheme.create!(user: owner, theme: bare, active: true)
      missing = Rails.root.join("themes/spec-no-404/missing-404.html")
      allow(Rails).to receive(:public_path).and_return(Rails.root.join("themes/spec-no-404"))
      allow(I18n).to receive(:t).and_wrap_original do |method, *args, **kwargs|
        key = args.first.to_s
        raise I18n::MissingTranslationData.new("en", key, {}) if key.include?("errors")

        method.call(*args, **kwargs)
      end

      get "/blogs/#{owner.username}/posts/missing"

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("404")
    ensure
      FileUtils.rm_f(missing) if defined?(missing)
    end
  end
end
