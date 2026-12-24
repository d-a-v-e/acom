# frozen_string_literal: true

class DraftBody
  PROMPT_PATH = Rails.root.join("config/prompts/draft_entry_body.md")

  def self.available?
    PROMPT_PATH.exist? && ENV["ANTHROPIC_API_KEY"].present?
  end

  def initialize(client: Llm::Claude.new)
    @client = client
  end

  def call(written_on:, events:)
    raise Llm::Claude::Error, "Body prompt is missing" unless PROMPT_PATH.exist?

    @client.complete(prompt: render_prompt(written_on: written_on, events: events))
  end

  def render_prompt(written_on:, events:)
    date = written_on.is_a?(Date) ? written_on : Date.parse(written_on.to_s)
    next_monday = date - (date.cwday - 1) + 7
    next_sunday = next_monday + 6

    PROMPT_PATH.read
      .gsub("{{written_on}}", date.iso8601)
      .gsub("{{weekday}}", date.strftime("%A"))
      .gsub("{{next_week_start}}", next_monday.iso8601)
      .gsub("{{next_week_end}}", next_sunday.iso8601)
      .gsub("{{events}}", JSON.pretty_generate(events))
  end
end
