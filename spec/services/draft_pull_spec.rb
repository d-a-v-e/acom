# frozen_string_literal: true

require "rails_helper"
require "tmpdir"

RSpec.describe DraftPull do
  def entry(id, body: "Went to the pub.")
    {
      "id" => id,
      "written_on" => "2026-11-27",
      "source" => "journal",
      "origin" => "other",
      "body" => body,
      "expected" => {
        "events" => [
          { "summary" => "Went to the pub", "start_date" => "2026-11-27", "end_date" => "2026-11-27", "status" => "occurred" }
        ]
      }
    }
  end

  def pull_with(entries_dir, payload, skipped: "")
    pull = described_class.new(
      url: "https://acom.example/drafts/export",
      user: "family",
      password: "secret",
      entries_dir: entries_dir
    )
    allow(pull).to receive(:get).and_return([ 200, YAML.dump(payload), skipped ])
    pull
  end

  it "writes one YAML file per draft id" do
    Dir.mktmpdir do |dir|
      result = pull_with(dir, [ entry("draft_12") ]).call

      path = File.join(dir, "draft_12.yml")
      expect(result.fetch(:written)).to eq([ "draft_12" ])
      expect(File).to exist(path)
      loaded = YAML.safe_load_file(path, permitted_classes: [ Date ], aliases: true)
      expect(loaded["id"]).to eq("draft_12")
      expect(loaded["body"]).to eq("Went to the pub.")
    end
  end

  it "overwrites an existing draft file" do
    Dir.mktmpdir do |dir|
      path = File.join(dir, "draft_12.yml")
      File.write(path, YAML.dump(entry("draft_12", body: "Old body.")))

      pull_with(dir, [ entry("draft_12", body: "New body.") ]).call

      loaded = YAML.safe_load_file(path, permitted_classes: [ Date ], aliases: true)
      expect(loaded["body"]).to eq("New body.")
    end
  end

  it "prunes local draft files that are absent from the export" do
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "draft_12.yml"), YAML.dump(entry("draft_12")))
      File.write(File.join(dir, "draft_13.yml"), YAML.dump(entry("draft_13")))
      File.write(File.join(dir, "notes.txt"), "keep me")

      result = pull_with(dir, [ entry("draft_12") ], skipped: "4").call

      expect(result.fetch(:pruned)).to eq([ "draft_13" ])
      expect(result.fetch(:skipped_ids)).to eq([ "4" ])
      expect(File).to exist(File.join(dir, "draft_12.yml"))
      expect(File).not_to exist(File.join(dir, "draft_13.yml"))
      expect(File).to exist(File.join(dir, "notes.txt"))
    end
  end
end
