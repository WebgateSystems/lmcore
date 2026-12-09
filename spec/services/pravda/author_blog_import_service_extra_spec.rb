# frozen_string_literal: true

require "rails_helper"

# Targets the slug-generation, attachment-binding, and orphan-youtube-embed
# helpers inside Pravda::AuthorBlogImportService. The base spec covers the
# happy path; this one focuses on the private/branching surface so that the
# service edges land in the coverage report.
RSpec.describe Pravda::AuthorBlogImportService do
  let(:user) { create(:user, :author) }
  let(:scraper) { instance_double(Pravda::BlogIndexScraper, article_urls: []) }
  let(:http) { instance_double(Pravda::HttpClient) }

  let(:service) do
    described_class.new(
      user: user,
      author_slug: "muzhdabaev",
      locale: "uk",
      download_images: false,
      http: http,
      scraper: scraper
    )
  end

  describe "#slug_base_from_import" do
    it "uses the title parameterized with the import locale" do
      base = service.send(:slug_base_from_import, { title: "Hello World", external_id: "abc/123" })
      expect(base).to eq("hello-world")
    end

    it "falls back to :uk parameterize for non-uk locales when the first attempt is empty" do
      svc = described_class.new(user: user, author_slug: "x", locale: "en",
                                download_images: false, http: http, scraper: scraper)
      base = svc.send(:slug_base_from_import, { title: "Привіт", external_id: "abc/123" })
      expect(base).not_to be_empty
      expect(base).to match(/\A[a-z0-9\-]+\z/)
    end

    it "ultimately falls back to the external_id when nothing parameterizes" do
      base = service.send(:slug_base_from_import, { title: "", external_id: "muzhdabaev/abc1234" })
      expect(base).to be_present
      expect(base).to match(/\A[a-z0-9\-]+\z/)
    end

    it "returns 'pravda' when both title and external_id are blank" do
      base = service.send(:slug_base_from_import, { title: "", external_id: "" })
      expect(base).to eq("pravda")
    end
  end

  describe "#unique_slug_for_author" do
    it "returns the base when no collision exists" do
      post = user.posts.new
      expect(service.send(:unique_slug_for_author, post, "fresh")).to eq("fresh")
    end

    it "increments counter suffix on collisions" do
      create(:post, author: user, slug: "dup")
      create(:post, author: user, slug: "dup-1")
      post = user.posts.new
      expect(service.send(:unique_slug_for_author, post, "dup")).to eq("dup-2")
    end
  end

  describe "#append_orphan_youtube_embeds" do
    it "appends marker figures for ids missing from the html" do
      html = '<p>Hello</p>'
      out = service.send(:append_orphan_youtube_embeds, html, %w[abc XYZ])
      expect(out).to include('class="embed-youtube"')
      expect(out).to include('data-video-id="abc"')
      expect(out).to include('data-video-id="XYZ"')
    end

    it "skips ids already present in the html" do
      html = '<figure class="embed-youtube" data-video-id="already"></figure>'
      out = service.send(:append_orphan_youtube_embeds, html, %w[already])
      expect(out.scan('data-video-id="already"').size).to eq(1)
    end

    it "is a no-op when video_ids is blank" do
      expect(service.send(:append_orphan_youtube_embeds, "<p>x</p>", [])).to eq("<p>x</p>")
      expect(service.send(:append_orphan_youtube_embeds, "<p>x</p>", nil)).to eq("<p>x</p>")
    end
  end

  describe "#bind_attachments_into_html" do
    let(:post) { create(:post, author: user) }
    let(:attachment) { create(:media_attachment, attachable: post, user: user, attachment_type: "image") }

    it "rewrites figure[data-image-url] into figure[data-attachment-id] when matched" do
      url = "https://example.com/img.jpg"
      html = %(<figure data-image-url="#{url}" data-image-alt="alt"><img src="#{url}"/></figure>)
      out = service.send(:bind_attachments_into_html, html, { url => attachment })
      expect(out).to include(%(data-attachment-id="#{attachment.id}"))
      expect(out).not_to include("data-image-url")
      expect(out).not_to include("data-image-alt")
    end

    it "leaves figures untouched when no attachment matches" do
      html = %(<figure data-image-url="missing"><img/></figure>)
      out = service.send(:bind_attachments_into_html, html, {})
      expect(out).to include("data-image-url")
    end

    it "returns html as-is when blank" do
      expect(service.send(:bind_attachments_into_html, "", {})).to eq("")
    end
  end

  describe "#mime_for" do
    it "maps common extensions to the correct mime type" do
      expect(service.send(:mime_for, "pic.png")).to eq("image/png")
      expect(service.send(:mime_for, "pic.gif")).to eq("image/gif")
      expect(service.send(:mime_for, "pic.webp")).to eq("image/webp")
      expect(service.send(:mime_for, "pic.jpeg")).to eq("image/jpeg")
      expect(service.send(:mime_for, "pic.JPG")).to eq("image/jpeg")
      expect(service.send(:mime_for, "noext")).to eq("image/jpeg")
    end
  end

  describe "#youtube_embed_html" do
    it "html-escapes the video id into the marker figure" do
      out = service.send(:youtube_embed_html, %(<bad>&"))
      expect(out).to include("&lt;bad&gt;&amp;&quot;")
      expect(out).to start_with('<figure class="embed-youtube"')
    end
  end

  describe "#resolve_category" do
    it "returns nil when no category_slug and no name_uk are given" do
      expect(service.send(:resolve_category, nil)).to be_nil
    end

    it "uses category_slug.find_by when given" do
      cat = create(:category, user: user, slug: "media")
      svc = described_class.new(user: user, author_slug: "x", locale: "uk",
                                category_slug: "media",
                                download_images: false, http: http, scraper: scraper)
      expect(svc.send(:resolve_category, "Anything")).to eq(cat)
    end

    it "matches by name_i18n->>'uk' when no category_slug is set" do
      cat = create(:category, user: user, name_i18n: { "uk" => "Політика", "en" => "Politics" })
      expect(service.send(:resolve_category, "Політика")).to eq(cat)
    end
  end

  describe "#emit error swallowing" do
    it "does not raise when the progress callback explodes" do
      logger = instance_double(Logger, info: nil, warn: nil, error: nil)
      svc = described_class.new(user: user, author_slug: "x", locale: "uk",
                                download_images: false, http: http, scraper: scraper,
                                progress: ->(*) { raise "boom" }, logger: logger)
      expect { svc.send(:emit, :start) }.not_to raise_error
      expect(logger).to have_received(:warn).with(/progress callback raised/)
    end
  end

  describe "#call" do
    it "respects max_articles by capping the discovered URL list" do
      allow(scraper).to receive(:article_urls).and_return(
        Array.new(5) { |i| "https://blogs.pravda.com.ua/authors/x/abcdef#{i}/" }
      )
      svc = described_class.new(user: user, author_slug: "x", locale: "uk",
                                max_articles: 2,
                                download_images: false, http: http, scraper: scraper)
      allow(http).to receive(:get_html).and_return("<html><body><article class='post'></article></body></html>")
      stats = svc.call
      expect(stats[:total]).to eq(2)
    end

    it "tracks errors when the http client raises" do
      allow(scraper).to receive(:article_urls).and_return([
        "https://blogs.pravda.com.ua/authors/x/abcdef0/"
      ])
      allow(http).to receive(:get_html).and_raise("network down")
      stats = service.call
      expect(stats[:errors]).to eq(1)
    end

    it "skips articles with empty title or content" do
      allow(scraper).to receive(:article_urls).and_return([
        "https://blogs.pravda.com.ua/authors/x/abcdef0/"
      ])
      allow(http).to receive(:get_html).and_return("<html></html>")
      stats = service.call
      expect(stats[:skipped]).to eq(1)
    end
  end

  describe "fixtures-driven happy path with media" do
    let(:html) do
      path = Rails.root.join("spec/fixtures/pravda/article_with_media.html")
      File.exist?(path) ? File.read(path) : nil
    end

    it "imports an article and returns :created when the fixture exists" do
      skip "no media fixture present" if html.nil?

      url = "https://blogs.pravda.com.ua/authors/x/abc1234/"
      allow(scraper).to receive(:article_urls).and_return([ url ])
      allow(http).to receive(:get_html).with(url).and_return(html)

      stats = service.call
      expect(stats[:created] + stats[:updated]).to be >= 1
    end
  end

  describe "image downloads" do
    let(:bytes) { File.binread(Rails.root.join("spec/fixtures/files/sample.png")) }
    let(:downloading) do
      described_class.new(
        user: user,
        author_slug: "muzhdabaev",
        locale: "uk",
        download_images: true,
        http: http,
        scraper: scraper,
        logger: Logger.new(nil)
      )
    end

    it "stores inline images and a featured image, then updates on the next import" do
      url = "https://blogs.pravda.com.ua/authors/muzhdabaev/69da50522c55e/"
      allow(scraper).to receive(:article_urls).and_return([ url ])
      allow(http).to receive(:get_html).with(url).and_return(File.read(Rails.root.join("spec/fixtures/pravda/sample_article.html")))
      allow(http).to receive(:get_binary).and_return(bytes)

      first = downloading.call
      expect(first[:created]).to eq(1)

      second = downloading.call
      expect(second[:updated]).to eq(1)
    end

    it "counts an upsert that reports itself as skipped" do
      url = "https://blogs.pravda.com.ua/authors/muzhdabaev/69da50522c55e/"
      allow(scraper).to receive(:article_urls).and_return([ url ])
      allow(http).to receive(:get_html).and_return(File.read(Rails.root.join("spec/fixtures/pravda/sample_article.html")))
      allow(downloading).to receive(:upsert_post!).and_return(:skipped)

      expect(downloading.call[:skipped]).to eq(1)
    end

    it "skips blank image payloads and survives a tempfile that cannot be closed" do
      post = create(:post, author: user, external_source: "ukr_pravda_blog", external_id: "muzhdabaev/img1")
      allow(http).to receive(:get_binary).and_return("", bytes)

      expect(downloading.send(:create_attachment_from_url!, post, "https://cdn.example/blank.png", {})).to be_nil
      attachment = downloading.send(
        :create_attachment_from_url!,
        post,
        "https://cdn.example/photo",
        { alt: "Alt", caption: "Cap" }
      )
      expect(attachment).to be_present

      mapping = downloading.send(:build_attachments_for, post, [ { src: "" }, { src: "https://cdn.example/photo.png", alt: "A" } ])
      expect(mapping.values).to all(be_present)

      broken = instance_double(Tempfile)
      allow(broken).to receive(:close).and_raise(StandardError, "close")
      allow(broken).to receive(:unlink).and_raise(StandardError, "unlink")
      allow(http).to receive(:get_binary).and_return(bytes)
      allow(downloading).to receive(:attach_featured_image!).and_wrap_original do |_method, _post, _url, files|
        files << broken
      end

      parsed = {
        external_id: "muzhdabaev/img1",
        title: "Again",
        lead: "Lead",
        content_html: "<p>Body</p>",
        published_at: Time.current,
        images: [],
        youtube_video_ids: [],
        featured_image_url: "https://cdn.example/featured.png",
        category_name_uk: nil,
        views_count: 1
      }
      expect(downloading.send(:upsert_post!, parsed)).to eq(:updated)
    end

    it "warns and continues when an image download fails" do
      post = create(:post, author: user)
      allow(http).to receive(:get_binary).and_raise(StandardError, "timeout")

      expect(downloading.send(:create_attachment_from_url!, post, "https://cdn.example/x.png", {})).to be_nil
      expect(downloading.send(:build_attachments_for, post, [ { src: "https://cdn.example/x.png" } ])).to eq({})
      expect { downloading.send(:attach_featured_image!, post, "https://cdn.example/feat.png", []) }.not_to raise_error
    end
  end
end
