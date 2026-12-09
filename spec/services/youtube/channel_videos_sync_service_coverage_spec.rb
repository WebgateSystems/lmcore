# frozen_string_literal: true

require "rails_helper"

RSpec.describe Youtube::ChannelVideosSyncService, type: :service do
  let(:author) { create(:user, :author, locale: "en") }
  let(:logger) { Logger.new(nil) }
  let(:ok_status) { instance_double(Process::Status, success?: true) }
  let(:failed_status) { instance_double(Process::Status, success?: false) }

  def build_service(**options)
    described_class.new(
      user: author,
      channel_url: "https://www.youtube.com/@example/videos",
      logger: logger,
      download_thumbnails: false,
      retry_limit: 2,
      retry_base_delay: 0,
      sleep_requests: 0,
      **options
    )
  end

  it "checks yt-dlp, lists ids, and reads one video's metadata" do
    service = build_service(playlist_items: 3, cookies_path: "/tmp/cookies.txt")
    allow(service).to receive(:run_command).and_return([ "2024.01.01", "", ok_status ])
    expect { service.send(:ensure_yt_dlp_available!) }.not_to raise_error

    allow(service).to receive(:run_command).and_return([ "missing", "no binary", failed_status ])
    expect { service.send(:ensure_yt_dlp_available!) }.to raise_error(/yt-dlp is required/)

    allow(service).to receive(:run_command).and_return(
      [ '{"entries":[{"id":"abc"},{"id":""},null]}', "", ok_status ]
    )
    expect(service.send(:fetch_video_ids)).to eq([ "abc" ])

    allow(service).to receive(:run_command).and_return([ "", "denied", failed_status ])
    expect { service.send(:fetch_video_ids) }.to raise_error(/Failed to fetch video ids/)

    allow(service).to receive(:run_command).and_return([ "not-json", "", ok_status ])
    expect { service.send(:fetch_video_ids) }.to raise_error(/Failed to parse/)

    allow(service).to receive(:run_command).and_return([ '{"id":"abc"}', "", ok_status ])
    expect(service.send(:fetch_video_metadata, "abc")).to eq("id" => "abc")
    expect(service.send(:fetch_video_metadata, "abc", tolerant_mode: true)).to eq("id" => "abc")

    allow(service).to receive(:run_command).and_return([ "", "age-restricted", failed_status ])
    expect { service.send(:fetch_video_metadata, "abc") }.to raise_error(/age-restricted/)

    allow(service).to receive(:run_command).and_return([ "{", "", ok_status ])
    expect { service.send(:fetch_video_metadata, "abc") }.to raise_error(/Failed to parse video metadata/)
  end

  it "runs a command, reports a timeout, and loads an unexpected payload" do
    service = build_service
    allow(Open3).to receive(:capture3).and_return([ "ok", "", ok_status ])
    expect(service.send(:run_command, "yt-dlp", "--version", phase_name: "probe")).to eq([ "ok", "", ok_status ])

    allow(Timeout).to receive(:timeout).and_raise(Timeout::Error)
    expect { service.send(:run_command, "yt-dlp", "--version") }.to raise_error(/timed out/)

    file = Tempfile.new([ "entries", ".json" ])
    file.write('{"id":1}')
    file.flush
    expect(service.send(:load_entries_from_file, file.path)).to eq([])
  ensure
    file&.close!
  end

  it "walks bot, age, and rate-limit fallbacks" do
    service = build_service(cookies_path: "/tmp/cookies.txt")
    allow(service).to receive(:sleep)
    stats = { age_auth_fallbacks: 0, format_fallbacks: 0 }

    service.instance_variable_set(:@preferred_player_clients, %w[tv])
    attempts = 0
    allow(service).to receive(:fetch_video_metadata) do
      attempts += 1
      raise "Sign in to confirm you're not a bot" if attempts == 1

      { "id" => "abc" }
    end
    expect(service.send(:fetch_video_metadata_with_retry, "abc", 1, 1, stats)[:status]).to eq(:ok)

    allow(service).to receive(:fetch_video_metadata).and_raise("Sign in to confirm you're not a bot")
    exhausted = service.send(:fetch_video_metadata_with_retry, "abc", 1, 1, stats)
    expect(exhausted[:status]).to eq(:error)

    attempts = 0
    allow(service).to receive(:fetch_video_metadata) do
      attempts += 1
      raise "Sign in to confirm your age" if attempts == 1

      { "id" => "aged" }
    end
    expect(service.send(:fetch_video_metadata_with_retry, "aged", 1, 1, stats)[:status]).to eq(:ok)
    expect(stats[:age_auth_fallbacks]).to eq(1)

    attempts = 0
    allow(service).to receive(:fetch_video_metadata) do
      attempts += 1
      raise "rate-limited by YouTube" if attempts == 1

      { "id" => "slow" }
    end
    expect(service.send(:fetch_video_metadata_with_retry, "slow", 1, 1, stats)[:status]).to eq(:ok)
  end

  it "skips an unchanged video, attaches thumbnails, and records an import error" do
    service = build_service(category_slug: "media")
    create(:category, user: author, slug: "media")
    allow(service).to receive(:reachable_thumbnail_url?).and_return(false)
    entry = {
      "id" => "abc123",
      "title" => "Coverage video",
      "description" => "Body",
      "upload_date" => "20241399",
      "thumbnail" => "https://img.example/thumb.jpg"
    }

    expect(service.send(:parse_published_at, { "upload_date" => "20241399" })).to be_a(Time)
    allow(service).to receive(:parse_published_at).and_return(Time.zone.parse("2024-01-02"))
    expect(service.send(:upsert_video_from_entry, entry)).to eq(:created)
    expect(service.send(:upsert_video_from_entry, entry)).to eq(:skipped)

    thumbnail = Rails.root.join("spec/fixtures/files/sample.png")
    attaching = build_service(download_thumbnails: true, thumbnail_base_dir: Dir.tmpdir)
    allow(attaching).to receive(:reachable_thumbnail_url?).and_return(false)
    allow_any_instance_of(Video).to receive(:thumbnail=)
    allow_any_instance_of(Video).to receive(:remote_thumbnail_url=)
    allow_any_instance_of(Video).to receive(:save!).and_return(true)
    expect(attaching.send(:upsert_video_from_entry, entry.merge("thumbnail_local_path" => thumbnail.to_s))).to eq(:updated)
    expect(attaching.send(:upsert_video_from_entry, entry.merge("id" => "def456"))).to eq(:created)

    stats = { processed: 0, created: 0, updated: 0, skipped: 0, errors: 0, thumbnail_backfilled: 0 }
    allow(service).to receive(:upsert_video_from_entry).and_raise(StandardError, "boom")
    service.send(:process_entry, entry, 2, 4, stats)
    expect(stats[:errors]).to eq(1)

    expect(service.send(:backfill_missing_thumbnails, [], stats)).to be_nil
    service.send(:backfill_missing_thumbnails, [ "abc123" ], stats)

    http = instance_double(Net::HTTP)
    response = Net::HTTPSuccess.new("1.1", "200", "OK")
    allow(Net::HTTP).to receive(:new).and_return(http)
    allow(http).to receive(:use_ssl=)
    allow(http).to receive(:open_timeout=)
    allow(http).to receive(:read_timeout=)
    allow(http).to receive(:start).and_yield(http)
    allow(http).to receive(:request).and_return(response)
    fresh = build_service
    expect(fresh.send(:reachable_thumbnail_url?, "https://i.ytimg.com/vi/abc/hqdefault.jpg")).to be(true)
    allow(http).to receive(:start).and_raise(StandardError, "down")
    expect(fresh.send(:reachable_thumbnail_url?, "https://i.ytimg.com/vi/abc/hqdefault.jpg")).to be(false)
  end
end
