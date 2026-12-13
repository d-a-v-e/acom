# frozen_string_literal: true

require "json"

class EvalRunLog
  RUN_HEADERS = %w[
    run_id timestamp git_sha model prompt_hash temperature seed
    tp fp fn precision recall f1 fence_count parsed
  ].freeze

  FAILURE_HEADERS = %w[run_id predicted_vs_expected cause].freeze

  def initialize(root: Rails.root.join("evals"))
    @root = root
  end

  def append(run:, failures:)
    FileUtils.mkdir_p(@root)
    append_rows(runs_path, RUN_HEADERS, [ run ])
    append_rows(failures_path, FAILURE_HEADERS, failures)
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
    text = value.nil? ? "" : value.to_s
    return text unless text.match?(/[",\n]/)

    "\"#{text.gsub('"', '""')}\""
  end
end
