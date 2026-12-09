# frozen_string_literal: true

require "rails_helper"

RSpec.describe Wordpress::DumpPostsImportService do
  let(:user) { create(:user) }
  let(:logger) { instance_double(Logger, info: nil, error: nil) }

  def sql_value(value)
    return "NULL" if value.nil?

    "'#{value.to_s.gsub('\\', '\\\\\\').gsub("'", "\\\\'")}'"
  end

  def post_tuple(overrides = {}, raw = {})
    fields = Array.new(21)
    fields[0] = "10"
    fields[2] = "2024-03-04 05:06:07"
    fields[3] = "2024-03-04 04:06:07"
    fields[4] = "<!-- wp:paragraph --><p>Hello &amp; <img src=\"/wp-content/uploads/2024/03/a.jpg\"> <a href=\"/wp-includes/js/x.js\">x</a></p>"
    fields[5] = "Tytuł &amp; więcej"
    fields[6] = "Krótko"
    fields[7] = "publish"
    fields[8] = "open"
    fields[10] = ""
    fields[11] = "my-slug"
    fields[20] = "post"
    overrides.each { |index, value| fields[index] = value }
    "(" + fields.each_with_index.map { |value, index| raw.fetch(index) { sql_value(value) } }.join(",") + ")"
  end

  def write_dump(tuples, extra_lines: [])
    file = Tempfile.new([ "wp", ".sql" ])
    file.write("INSERT INTO `wp_options` VALUES (1,'siteurl');\n")
    file.write("INSERT INTO `wp_posts` VALUES #{tuples.join(",")};\n")
    extra_lines.each { |line| file.write("#{line}\n") }
    file.flush
    file
  end

  it "imports published posts, rewrites upload URLs, and skips everything else" do
    create(:post, author: user, slug: "my-slug")
    dump = write_dump(
      [
        post_tuple,
        post_tuple(0 => "11", 5 => nil, 6 => "", 7 => "publish", 8 => "closed", 11 => "my-slug", 3 => "0000-00-00 00:00:00", 2 => "not-a-date"),
        post_tuple(0 => "12", 4 => "<!-- wp:paragraph -->", 11 => "empty"),
        post_tuple(0 => "13", 7 => "draft", 11 => "draft-one"),
        post_tuple(0 => "14", 20 => "page", 11 => "a-page"),
        post_tuple(0 => "15", 10 => "99", 11 => "child"),
        post_tuple({ 0 => "16", 5 => "Escaped", 6 => nil, 11 => "", 8 => "closed" }, { 4 => "'Line\\nwith\\tquote \\'ok\\0\\a\\r'" }),
        post_tuple(0 => "17", 11 => "my-slug"),
        post_tuple(0 => "18", 5 => "---", 11 => "---")
      ],
      extra_lines: [
        "INSERT INTO `wp_posts` (id) SELECT 1",
        "INSERT INTO `wp_posts` VALUES ;"
      ]
    )

    stats = described_class.new(user: user, dump_path: dump.path, logger: logger).call

    expect(stats[:created]).to eq(5)
    expect(stats[:skipped]).to eq(1)
    expect(stats[:errors]).to eq(0)
    expect(stats[:seen]).to eq(6)

    imported = user.posts.find_by(external_id: "10")
    expect(imported.title_i18n["pl"]).to eq("Tytuł & więcej")
    expect(imported.lead_i18n["pl"]).to eq("Krótko")
    expect(imported.content_source_i18n["pl"]).to include("https://cdn.firmotron.pl/website/2024/03/a.jpg")
    expect(imported.content_source_i18n["pl"]).to include("https://website.firmotron.pl/wp-includes/js/x.js")
    expect(imported.content_source_i18n["pl"]).not_to include("wp:paragraph")
    expect(imported.slug).to eq("my-slug-1")
    expect(user.posts.find_by(external_id: "17").slug).to eq("my-slug-3")
    expect(user.posts.find_by(external_id: "18").slug).to eq("wp-18")
    expect(imported.source_url).to eq("https://website.firmotron.pl/my-slug/")
    expect(imported.comments_enabled).to be(true)

    untitled = user.posts.find_by(external_id: "11")
    expect(untitled.title_i18n["pl"]).to eq("Wpis 11")
    expect(untitled.lead_i18n).to be_blank
    expect(untitled.comments_enabled).to be(false)
    expect(untitled.source_url).to eq("https://website.firmotron.pl/my-slug/")

    escaped = user.posts.find_by(external_id: "16")
    expect(escaped.content_source_i18n["pl"]).to eq("Line\nwith\tquote 'oka\r")
    expect(escaped.slug).to eq("escaped")
    expect(escaped.source_url).to eq("https://website.firmotron.pl")

    again = described_class.new(user: user, dump_path: dump.path, logger: nil).call
    expect(again[:created]).to eq(0)
    expect(again[:skipped]).to eq(6)
  ensure
    dump&.close!
  end

  it "moves upload URLs already stored on imported posts onto the CDN" do
    post = create(
      :post,
      author: user,
      external_source: "wordpress_firmotron",
      external_id: "77",
      content_source_i18n: {
        "pl" => "https://website.firmotron.pl/wp-content/uploads/2024/01/a.jpg //website.firmotron.pl/wp-content/uploads/2024/01/b.jpg /wp-content/uploads/2024/01/c.jpg",
        "en" => 1
      },
      lead_i18n: { "pl" => "http://website.firmotron.pl/wp-content/uploads/2020/02/d.jpg" }
    )
    untouched = create(:post, author: user, content_source_i18n: { "pl" => "/wp-content/uploads/keep.jpg" })
    dump = write_dump([])

    updated = described_class.new(user: user, dump_path: dump.path, logger: logger).rewrite_stored_media_urls!

    expect(updated).to eq(1)
    post.reload
    expect(post.content_source_i18n["pl"]).to include("https://cdn.firmotron.pl/website/2024/01/a.jpg")
    expect(post.content_source_i18n["pl"]).to include("https://cdn.firmotron.pl/website/2024/01/b.jpg")
    expect(post.content_source_i18n["pl"]).to include("https://cdn.firmotron.pl/website/2024/01/c.jpg")
    expect(post.content_source_i18n["en"]).to eq(1)
    expect(post.lead_i18n["pl"]).to eq("https://cdn.firmotron.pl/website/2020/02/d.jpg")
    expect(untouched.reload.content_source_i18n["pl"]).to eq("/wp-content/uploads/keep.jpg")
    expect(described_class.new(user: user, dump_path: dump.path).rewrite_stored_media_urls!).to eq(0)
  ensure
    dump&.close!
  end

  it "counts a post that cannot be saved" do
    dump = write_dump([ post_tuple(0 => "21") ])
    allow_any_instance_of(Post).to receive(:save!).and_raise(StandardError, "nope")

    stats = described_class.new(user: user, dump_path: dump.path, logger: logger).call

    expect(stats[:errors]).to eq(1)
    expect(stats[:created]).to eq(0)
    expect(logger).to have_received(:error).with(/post 21 failed: StandardError: nope/)
  ensure
    dump&.close!
  end

  it "rewrites upload URLs in plain strings" do
    expect(described_class.rewrite_upload_urls(nil)).to eq("")
    expect(described_class.rewrite_upload_urls("http://website.firmotron.pl/keep")).to eq("http://website.firmotron.pl/keep")
  end
end
