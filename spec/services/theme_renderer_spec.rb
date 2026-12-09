# frozen_string_literal: true

require "rails_helper"
require "fileutils"

RSpec.describe ThemeRenderer do
  let(:theme_slug) { "rspec-theme" }
  let(:theme_path) { Rails.root.join("themes", theme_slug) }

  before do
    FileUtils.mkdir_p(theme_path.join("layouts"))
    FileUtils.mkdir_p(theme_path.join("partials"))
    FileUtils.mkdir_p(theme_path.join("nested"))
    File.write(theme_path.join("layouts/application.liquid"), "<layout>{{ content }}</layout>")
    File.write(theme_path.join("index.liquid"), "hello {{ blog.name }}")
    File.write(theme_path.join("nested/page.liquid"), "nested {{ title }}")
    File.write(theme_path.join("partials/banner.liquid"), "[banner for {{ name }}]")
    File.write(theme_path.join("includes.liquid"), "{% include 'banner' %}")
  end

  after do
    FileUtils.rm_rf(theme_path)
  end

  describe "#render" do
    it "wraps template content with the application layout" do
      out = described_class.new(theme_slug).render("index", { blog: { name: "LM" } })
      expect(out).to eq("<layout>hello LM</layout>")
    end

    it "supports nested templates and skipping the layout" do
      out = described_class.new(theme_slug).render("nested/page", { title: "Hello" }, layout: nil)
      expect(out).to eq("nested Hello")
    end

    it "resolves partials from the partials directory" do
      out = described_class.new(theme_slug).render("includes", { name: "LM" }, layout: nil)
      expect(out).to eq("[banner for LM]")
    end

    it "raises TemplateNotFound when a template is missing" do
      expect {
        described_class.new(theme_slug).render("missing", {})
      }.to raise_error(ThemeRenderer::TemplateNotFound)
    end
  end

  describe "#template_exists?" do
    let(:renderer) { described_class.new(theme_slug) }

    it "returns true for existing templates" do
      expect(renderer.template_exists?("index")).to be true
    end

    it "returns false for missing templates" do
      expect(renderer.template_exists?("nope")).to be false
    end
  end

  describe "BlogFilters" do
    subject(:filters) { Object.new.extend(ThemeRenderer::BlogFilters) }

    describe "#truncate_words" do
      it "truncates long strings with ellipsis" do
        text = "one two three four five six seven"
        expect(filters.truncate_words(text, 3)).to eq("one two three...")
      end

      it "returns the original string when short enough" do
        expect(filters.truncate_words("one two", 5)).to eq("one two")
      end

      it "handles nil input" do
        expect(filters.truncate_words(nil)).to eq("")
      end
    end

    describe "#strip_html" do
      it "removes HTML tags and collapses whitespace" do
        html = "<p>Hello <strong>world</strong></p><br/><div>foo</div>"
        expect(filters.strip_html(html)).to eq("Hello world foo")
      end
    end

    describe "#reading_time" do
      it "computes estimated minutes based on word count" do
        text = ("word " * 401).strip
        expect(filters.reading_time(text)).to eq("3 min")
      end

      it "handles nil input" do
        expect(filters.reading_time(nil)).to eq("1 min")
      end
    end

    describe "#excerpt" do
      it "returns the text when shorter than the limit" do
        expect(filters.excerpt("short text", 200)).to eq("short text")
      end

      it "appends ellipsis when truncated" do
        text = "a " * 150
        expect(filters.excerpt(text, 50)).to end_with("...")
      end
    end
  end

  describe "DateFilters" do
    subject(:filters) { Object.new.extend(ThemeRenderer::DateFilters) }

    describe "#date_format" do
      it "formats a Time object" do
        expect(filters.date_format(Time.utc(2024, 5, 4, 10, 0, 0))).to eq("04.05.2024")
      end

      it "parses ISO strings" do
        expect(filters.date_format("2024-05-04", "%Y")).to eq("2024")
      end

      it "returns empty string for nil" do
        expect(filters.date_format(nil)).to eq("")
      end
    end

    describe "#time_ago" do
      it "returns 'just now' for recent times" do
        expect(filters.time_ago(10.seconds.ago)).to eq("just now")
      end

      it "returns minutes ago bucket" do
        expect(filters.time_ago(5.minutes.ago)).to match(/\A\d+ minutes ago\z/)
      end

      it "returns hours, days, and an absolute date" do
        expect(filters.time_ago(3.hours.ago)).to match(/\A\d+ hours ago\z/)
        expect(filters.time_ago(3.days.ago)).to match(/\A\d+ days ago\z/)
        expect(filters.time_ago(30.days.ago)).to match(/\A\d{2}\.\d{2}\.\d{4}\z/)
      end

      it "returns the original value when the time cannot be parsed" do
        expect(filters.time_ago("not-a-time")).to eq("not-a-time")
        expect(filters.time_ago(nil)).to eq("")
      end
    end

    it "returns the raw value for an unknown date type and an unparseable string" do
      expect(filters.date_format(42)).to eq("42")
      expect(filters.date_format("nope")).to eq("nope")
    end
  end

  describe "UrlFilters" do
    let(:renderer) { described_class.new(theme_slug) }

    before do
      File.write(theme_path.join("links.liquid"),
        "{{ 'x' | post_url }}|{{ 'v' | video_url }}|{{ 'p' | photo_url }}|" \
        "{{ 't' | tag_url }}|{{ 'c' | category_url }}|{{ 's' | page_url }}")
    end

    it "prefixes slugs with the context base_path" do
      out = renderer.render("links", { "base_path" => "/blogs/am" }, layout: nil)
      expect(out).to eq(
        "/blogs/am/posts/x|/blogs/am/videos/v|/blogs/am/gallery/p|" \
        "/blogs/am/tags/t|/blogs/am/categories/c|/blogs/am/pages/s"
      )
    end

    it "builds gallery and search urls from the context" do
      filters = Object.new.extend(ThemeRenderer::UrlFilters)
      filters.instance_variable_set(:@context, { "base_path" => "/blogs/am" })

      expect(filters.gallery_url("g")).to eq("/blogs/am/gallery/g")
      expect(filters.search_url).to eq("/blogs/am/search")
    end
  end

  describe "AssetFilters" do
    let(:renderer) { described_class.new(theme_slug) }

    before do
      File.write(theme_path.join("assets.liquid"),
        "{{ 'style.css' | theme_asset }}|{{ 'style.css' | stylesheet_tag }}|{{ 'app.js' | javascript_tag }}")
    end

    it "prefixes theme_asset with /themes/:slug and emits tags" do
      out = renderer.render("assets", { "theme_slug" => "custom" }, layout: nil)
      expect(out).to eq(
        "/themes/custom/style.css|<link rel=\"stylesheet\" href=\"/themes/custom/style.css\">" \
        "|<script src=\"/themes/custom/app.js\"></script>"
      )
    end

    it "falls back to default slug when not provided" do
      out = renderer.render("assets", {}, layout: nil)
      expect(out).to include("/themes/default/style.css")
    end
  end

  describe "I18nFilters" do
    let(:renderer) { described_class.new(theme_slug) }

    before do
      File.write(theme_path.join("i18n.liquid"), "{{ 'dashboard.navigation.posts' | t }}")
    end

    it "translates keys using the I18n backend" do
      out = renderer.render("i18n", {}, layout: nil)
      expect(out).to eq("Posts")
    end

    it "loads translations packaged inside the theme folder" do
      FileUtils.mkdir_p(theme_path.join("locales"))
      locale_path = theme_path.join("locales/en.yml")
      File.write(locale_path, <<~YAML)
        en:
          themes:
            #{theme_slug}:
              content:
                top_video: "Theme-local TOP video"
      YAML
      File.write(theme_path.join("i18n.liquid"), "{{ 'content.top_video' | t }}")

      out = described_class.new(theme_slug).render(
        "i18n",
        { "theme_translation_scope" => "themes.#{theme_slug}" },
        layout: nil
      )

      expect(out).to eq("Theme-local TOP video")
      expect(I18n.load_path.map(&:to_s)).not_to include(locale_path.to_s)

      again = described_class.new(theme_slug).render(
        "i18n",
        { "theme_translation_scope" => "themes.#{theme_slug}" },
        layout: nil
      )
      expect(again).to eq("Theme-local TOP video")
    end

    it "localizes a time and falls back when the format is missing" do
      filters = Object.new.extend(ThemeRenderer::I18nFilters)
      expect(filters.localize(nil)).to eq("")
      expect(filters.localize(Time.utc(2024, 5, 4, 10, 0, 0))).to be_present
      expect(filters.localize("not-a-time")).to eq("not-a-time")
    end

    it "returns the key when translation lookup fails" do
      filters = Object.new.extend(ThemeRenderer::I18nFilters)
      filters.instance_variable_set(:@context, { "theme_translation_scope" => "themes.missing" })
      allow(I18n).to receive(:t).and_raise(StandardError, "nope")
      expect(filters.t("missing.key")).to eq("missing.key")
    end
  end

  describe "assigns and liquid errors" do
    it "stringifies nested hashes, arrays, and records" do
      owner = build(:user, email: "reader@example.com")
      File.write(theme_path.join("owner.liquid"), "{{ blog.tags[0] }} {{ blog.owner.email }}")

      out = described_class.new(theme_slug).render(
        "owner",
        { blog: { tags: [ "news" ], owner: owner } },
        layout: nil
      )

      expect(out).to eq("news reader@example.com")
    end

    it "returns an empty string when a template cannot be rendered" do
      File.write(theme_path.join("bad.liquid"), "{% unknown_tag %}")
      expect(described_class.new(theme_slug).render("bad", {}, layout: nil)).to eq("")
    end

    it "drops theme locale files that no longer exist" do
      stale = theme_path.join("locales/stale.yml")
      FileUtils.mkdir_p(stale.dirname)
      File.write(stale, "en:\n  stale: 1\n")
      I18n.load_path << stale.to_s
      File.delete(stale)

      described_class.new(theme_slug)

      expect(I18n.load_path.map(&:to_s)).not_to include(stale.to_s)
    end
  end
end
