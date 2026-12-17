# frozen_string_literal: true

require "digest"
require "json"

class EvalRunLog
  RUN_HEADERS = %w[
    run_id timestamp git_sha git_dirty model prompt_hash fixture_id
    fixture_hash scorer_hash temperature seed tp fp fn precision
    recall f1 fence_count parsed
  ].freeze

  FAILURE_HEADERS = %w[run_id predicted_vs_expected cause].freeze
  CSV_FLOAT_PLACES = 10

  def initialize(root: Rails.root.join("evals"))
    @root = root
  end

  def record(at:, git_sha:, git_dirty:, model:, temperature:, seed:, prompt_path:, fixture_id:, fixture_path:, raw_output:, recovered_events:, result:, thinking: nil)
    payload = snapshot(
      at: at,
      git_sha: git_sha,
      git_dirty: git_dirty,
      model: model,
      temperature: temperature,
      seed: seed,
      prompt_path: prompt_path,
      fixture_id: fixture_id,
      fixture_path: fixture_path,
      raw_output: raw_output,
      recovered_events: recovered_events,
      result: result,
      thinking: thinking
    )
    write_snapshot(payload)
    append_rows(runs_path, RUN_HEADERS, [ csv_row(payload) ])
    append_rows(failures_path, FAILURE_HEADERS, self.class.failure_rows(payload.fetch("run_id"), result))
  end

  def self.failure_rows(run_id, result)
    rows = result.false_positives.map do |predicted|
      failure_row(run_id, predicted: predicted, expected: nil)
    end

    rows + result.false_negatives.map do |expected|
      failure_row(run_id, predicted: nil, expected: expected)
    end
  end

  def self.failure_row(run_id, predicted:, expected:)
    {
      "run_id" => run_id,
      "predicted_vs_expected" => JSON.generate("predicted" => predicted, "expected" => expected),
      "cause" => ""
    }
  end
  private_class_method :failure_row

  private

  def snapshot(at:, git_sha:, git_dirty:, model:, temperature:, seed:, prompt_path:, fixture_id:, fixture_path:, raw_output:, recovered_events:, result:, thinking:)
    moment = at.utc
    run_id = "#{moment.strftime("%Y%m%dT%H%M%SZ")}-#{git_sha[0, 7]}"
    prompt = file_record(prompt_path)
    fixture = file_record(fixture_path)

    {
      "run_id" => run_id,
      "timestamp" => moment.iso8601,
      "git" => { "sha" => git_sha, "dirty" => git_dirty },
      "model" => model,
      "temperature" => temperature,
      "seed" => seed,
      "prompt" => prompt,
      "fixture" => {
        "id" => fixture_id,
        "path" => fixture.fetch("path"),
        "sha256" => fixture.fetch("sha256"),
        "text" => fixture.fetch("text")
      },
      "scorer_sha256" => scorer_sha256,
      "thinking" => thinking,
      "raw_output" => raw_output,
      "recovered_events" => recovered_events,
      "scores" => scores(result),
      "false_positives" => result.false_positives,
      "false_negatives" => result.false_negatives
    }
  end

  def file_record(path)
    bytes = File.binread(path)
    {
      "path" => stored_path(path),
      "sha256" => Digest::SHA256.hexdigest(bytes),
      "text" => bytes.dup.force_encoding(Encoding::UTF_8)
    }
  end

  # A checked-out copy should not record this machine's absolute path.
  def stored_path(path)
    pathname = Pathname.new(path).expand_path
    root = Rails.root.expand_path
    return pathname.relative_path_from(root).to_s if pathname == root || pathname.to_s.start_with?("#{root}/")

    pathname.to_s
  end

  # File bytes in path order, with nothing between them.
  def scorer_sha256
    paths = Dir.glob(Rails.root.join("app/services/eval/*.rb").to_s).sort
    Digest::SHA256.hexdigest(paths.map { |path| File.binread(path) }.join)
  end

  def scores(result)
    {
      "tp" => result.tp,
      "fp" => result.fp,
      "fn" => result.fn,
      "precision" => result.precision,
      "recall" => result.recall,
      "f1" => result.f1,
      "fence_count" => result.fence_counter,
      "parsed" => result.parsed
    }
  end

  def csv_row(payload)
    scores = payload.fetch("scores")
    {
      "run_id" => payload.fetch("run_id"),
      "timestamp" => payload.fetch("timestamp"),
      "git_sha" => payload.fetch("git").fetch("sha"),
      "git_dirty" => payload.fetch("git").fetch("dirty"),
      "model" => payload.fetch("model"),
      "prompt_hash" => payload.fetch("prompt").fetch("sha256"),
      "fixture_id" => payload.fetch("fixture").fetch("id"),
      "fixture_hash" => payload.fetch("fixture").fetch("sha256"),
      "scorer_hash" => payload.fetch("scorer_sha256"),
      "temperature" => payload.fetch("temperature"),
      "seed" => payload.fetch("seed"),
      "tp" => scores.fetch("tp"),
      "fp" => scores.fetch("fp"),
      "fn" => scores.fetch("fn"),
      "precision" => scores.fetch("precision"),
      "recall" => scores.fetch("recall"),
      "f1" => scores.fetch("f1"),
      "fence_count" => scores.fetch("fence_count"),
      "parsed" => scores.fetch("parsed")
    }
  end

  def write_snapshot(payload)
    directory = @root.join("runs")
    FileUtils.mkdir_p(directory)
    path = directory.join("#{payload.fetch("run_id")}.json")
    temporary = directory.join("#{payload.fetch("run_id")}.json.tmp")
    File.write(temporary, "#{JSON.pretty_generate(payload)}\n")
    File.rename(temporary, path)
  end

  def runs_path
    @root.join("runs.csv")
  end

  def failures_path
    @root.join("failures.csv")
  end

  def append_rows(path, headers, rows)
    write_header = !File.exist?(path) || File.empty?(path)
    File.open(path, "a") do |file|
      file.puts(csv_line(headers)) if write_header
      rows.each { |row| file.puts(csv_line(headers.map { |header| row[header] })) }
    end
  end

  def csv_line(values)
    values.map { |value| csv_field(value) }.join(",")
  end

  def csv_field(value)
    # Ten places drops binary noise such as 0.4000000000000001.
    value = value.round(CSV_FLOAT_PLACES) if value.is_a?(Float)
    text = value.nil? ? "" : value.to_s
    return text unless text.match?(/[",\n]/)

    "\"#{text.gsub('"', '""')}\""
  end
end
