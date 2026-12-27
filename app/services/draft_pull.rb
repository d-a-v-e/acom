# frozen_string_literal: true

require "net/http"
require "uri"
require "yaml"
require "fileutils"

# Fetches the live export and writes one YAML fixture per draft id.
class DraftPull
  Error = Class.new(StandardError)

  ENTRIES_DIR = "spec/fixtures/evals/entries"
  DRAFT_FILE = /\Adraft_\d+\.yml\z/

  def initialize(
    url: ENV["ACOM_EXPORT_URL"],
    user: ENV["ACOM_BASIC_AUTH_USER"],
    password: ENV["ACOM_BASIC_AUTH_PASSWORD"],
    entries_dir: Rails.root.join(ENTRIES_DIR)
  )
    @url = url.to_s.strip
    @user = user.to_s
    @password = password.to_s
    @entries_dir = Pathname.new(entries_dir)
  end

  def call
    raise Error, "ACOM_EXPORT_URL must be set" if @url.blank?

    status, body, skipped_header = get(@url)
    raise Error, "Draft export failed (#{status}): #{body.to_s.truncate(200)}" unless status.between?(200, 299)

    entries = parse_entries(body)
    FileUtils.mkdir_p(@entries_dir)

    written = entries.map { |entry| write_entry(entry) }
    pruned = prune(written)

    {
      written: written,
      pruned: pruned,
      skipped_ids: parse_skipped(skipped_header)
    }
  end

  private

  # Returns [status_code Integer, body String, skipped header String]. Stubbed in specs.
  def get(url)
    uri = URI.parse(url)
    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 5, read_timeout: 30) do |http|
      request = Net::HTTP::Get.new(uri)
      request.basic_auth(@user, @password) if @user.present? || @password.present?
      response = http.request(request)
      [ response.code.to_i, response.body.to_s, response["X-Skipped-Draft-Ids"].to_s ]
    end
  rescue Errno::ECONNREFUSED, SocketError, Timeout::Error, URI::InvalidURIError => e
    raise Error, "Draft export unreachable at #{@url}: #{e.message}"
  end

  def parse_entries(body)
    loaded = YAML.safe_load(body, permitted_classes: [ Date ], aliases: true)
    raise Error, "Draft export was not a YAML list" unless loaded.is_a?(Array)

    loaded.map do |entry|
      raise Error, "Draft export entry was not a mapping" unless entry.is_a?(Hash)

      entry = entry.stringify_keys
      id = entry["id"].to_s
      raise Error, "Draft export entry has a bad id: #{id.inspect}" unless id.match?(/\Adraft_\d+\z/)

      entry
    end
  end

  def write_entry(entry)
    id = entry.fetch("id")
    path = @entries_dir.join("#{id}.yml")
    File.write(path, YAML.dump(entry))
    id
  end

  def prune(kept_ids)
    kept = kept_ids.to_set
    pruned = []

    Dir.glob(@entries_dir.join("draft_*.yml")).each do |path|
      name = File.basename(path)
      next unless name.match?(DRAFT_FILE)

      id = name.delete_suffix(".yml")
      next if kept.include?(id)

      File.delete(path)
      pruned << id
    end

    pruned.sort
  end

  def parse_skipped(header)
    header.to_s.split(",").map(&:strip).reject(&:blank?)
  end
end
