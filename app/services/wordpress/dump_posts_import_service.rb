# frozen_string_literal: true

module Wordpress
  # Imports published WordPress blog posts from a mysqldump without downloading
  # media. Upload URLs are rewritten to the Firmotron CDN; other links stay
  # on the original site.
  class DumpPostsImportService
    EXTERNAL_SOURCE = "wordpress_firmotron"
    MEDIA_ORIGIN = "https://website.firmotron.pl"
    # The WordPress uploads directory is published as-is, without the
    # /wp-content/uploads prefix: .../wp-content/uploads/2026/03/file.jpg
    # becomes https://cdn.firmotron.pl/website/2026/03/file.jpg
    UPLOAD_CDN = "https://cdn.firmotron.pl/website"

    def initialize(user:, dump_path:, logger: Rails.logger)
      @user = user
      @dump_path = Pathname(dump_path)
      @logger = logger
    end

    def call
      stats = { seen: 0, created: 0, skipped: 0, errors: 0 }
      each_published_post do |row|
        stats[:seen] += 1
        import_row(row, stats)
        logger&.info("[Firmotron] imported #{stats[:created]} / seen #{stats[:seen]}") if (stats[:seen] % 25).zero?
      end
      stats[:media_rewritten] = rewrite_stored_media_urls!
      stats
    end

    # Existing imports are left untouched except for upload URLs, so a re-seed
    # keeps posts and only moves their media onto the CDN.
    def rewrite_stored_media_urls!
      updated = 0
      Post.with_discarded.where(author_id: user.id, external_source: EXTERNAL_SOURCE).find_each do |post|
        source = rewrite_i18n(post.content_source_i18n)
        lead = rewrite_i18n(post.lead_i18n)
        next if source == post.content_source_i18n && lead == post.lead_i18n

        post.content_source_i18n = source
        post.lead_i18n = lead
        post.save!
        updated += 1
      end
      updated
    end

    private

    attr_reader :user, :dump_path, :logger

    def import_row(row, stats)
      external_id = row[:id].to_s
      if Post.with_discarded.exists?(external_source: EXTERNAL_SOURCE, external_id: external_id)
        stats[:skipped] += 1
        return
      end

      title = decode_text(row[:title]).presence || "Wpis #{external_id}"
      content = absolutize_media_urls(strip_wp_blocks(decode_text(row[:content])))
      excerpt = decode_text(row[:excerpt])
      return stats[:skipped] += 1 if content.blank?

      post = user.posts.new(
        status: "published",
        content_format: "html",
        published_at: parse_time(row[:date_gmt]) || parse_time(row[:date]) || Time.current,
        external_date: parse_time(row[:date_gmt]) || parse_time(row[:date]),
        external_source: EXTERNAL_SOURCE,
        external_id: external_id,
        source_name: "Firmotron",
        source_url: permalink_for(row[:slug]),
        comments_enabled: row[:comment_status] == "open",
        published_by: user,
        slug: unique_slug(row[:slug].presence || title, external_id)
      )
      post.title_i18n = { "pl" => title }
      post.lead_i18n = { "pl" => excerpt } if excerpt.present?
      post.content_source_i18n = { "pl" => content }
      post.save!
      stats[:created] += 1
    rescue StandardError => e
      stats[:errors] += 1
      logger&.error("[Firmotron] post #{row[:id]} failed: #{e.class}: #{e.message}")
    end

    def each_published_post
      File.foreach(dump_path) do |line|
        next unless line.start_with?("INSERT INTO `wp_posts`")

        parse_tuples(line) do |fields|
          next unless fields[20] == "post" && fields[7] == "publish" && fields[10].to_s.empty?

          yield({
            id: fields[0],
            date: fields[2],
            date_gmt: fields[3],
            content: fields[4],
            title: fields[5],
            excerpt: fields[6],
            comment_status: fields[8],
            slug: fields[11]
          })
        end
      end
    end

    def parse_tuples(line)
      bytes = line.b
      i = bytes.index("VALUES".b)
      return unless i

      i += 6
      while i < bytes.bytesize
        i += 1 while i < bytes.bytesize && whitespace_or_comma?(bytes.getbyte(i))
        break if bytes.getbyte(i).nil? || bytes.getbyte(i) == 59
        next i += 1 unless bytes.getbyte(i) == 40

        i += 1
        fields = []
        loop do
          i += 1 while whitespace?(bytes.getbyte(i))
          byte = bytes.getbyte(i)
          if byte == 39
            value, i = read_string(bytes, i + 1)
            fields << value
          elsif byte == 41
            i += 1
            break
          else
            start = i
            i += 1 while i < bytes.bytesize && ![ 44, 41 ].include?(bytes.getbyte(i))
            token = bytes.byteslice(start, i - start).to_s.strip
            fields << (token == "NULL" ? nil : token)
          end
          i += 1 while whitespace?(bytes.getbyte(i))
          if bytes.getbyte(i) == 44
            i += 1
          elsif bytes.getbyte(i) == 41
            i += 1
            break
          end
        end
        yield fields
      end
    end

    def read_string(bytes, index)
      out = +"".b
      i = index
      while i < bytes.bytesize
        byte = bytes.getbyte(i)
        if byte == 92
          nxt = bytes.getbyte(i + 1)
          out << case nxt
          when 110 then 10
          when 114 then 13
          when 116 then 9
          when 48 then 0
          else nxt.to_i
          end
          i += 2
        elsif byte == 39
          return [ out.force_encoding("UTF-8").scrub, i + 1 ]
        else
          out << byte
          i += 1
        end
      end
      [ out.force_encoding("UTF-8").scrub, i ]
    end

    def whitespace?(byte)
      [ 9, 10, 13, 32 ].include?(byte)
    end

    def whitespace_or_comma?(byte)
      whitespace?(byte) || byte == 44
    end

    def decode_text(value)
      CGI.unescapeHTML(value.to_s).gsub("\u0000", "")
    end

    def strip_wp_blocks(html)
      html.gsub(/<!--\s*\/?wp:.*?-->/m, "")
    end

    def absolutize_media_urls(html)
      rewrite_upload_urls(html)
        .gsub(%r{(src|href)=(['"])/(wp-content|wp-includes)/}i, "\\1=\\2#{MEDIA_ORIGIN}/\\3/")
        .gsub("http://website.firmotron.pl", MEDIA_ORIGIN)
    end

    def rewrite_upload_urls(html)
      self.class.rewrite_upload_urls(html)
    end

    def rewrite_i18n(value)
      return value unless value.is_a?(Hash)

      value.each_with_object({}) do |(locale, text), rewritten|
        rewritten[locale] = text.is_a?(String) ? self.class.rewrite_upload_urls(text) : text
      end
    end

    class << self
      def rewrite_upload_urls(html)
        text = html.to_s
        text = text.gsub(%r{https?://website\.firmotron\.pl/wp-content/uploads/}i, "#{UPLOAD_CDN}/")
        text = text.gsub(%r{(?<!:)//website\.firmotron\.pl/wp-content/uploads/}i, "#{UPLOAD_CDN}/")
        text.gsub("/wp-content/uploads/", "#{UPLOAD_CDN}/")
      end
    end

    def permalink_for(slug)
      name = slug.to_s.delete_prefix("/")
      return MEDIA_ORIGIN if name.blank?

      "#{MEDIA_ORIGIN}/#{name}/"
    end

    def parse_time(value)
      text = value.to_s
      return nil if text.blank? || text.start_with?("0000-00-00")

      Time.zone.parse(text)
    rescue ArgumentError
      nil
    end

    def unique_slug(source, external_id)
      base = source.to_s.parameterize.presence || "wp-#{external_id}"
      base = base.gsub(/[^a-z0-9\-]/, "-").squeeze("-").gsub(/\A-|-\z/, "")
      base = "wp-#{external_id}" if base.blank?
      slug = base
      counter = 1
      scope = Post.with_discarded.where(author_id: user.id)
      while scope.exists?(slug: slug)
        slug = "#{base}-#{counter}"
        counter += 1
      end
      slug
    end
  end
end
