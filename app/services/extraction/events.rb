# frozen_string_literal: true

module Extraction
  # Builds the extract-events prompt and calls the LLM provider.
  # Returns the raw response string — no parse or schema check yet.
  class Events
    PROMPT_PATH = Rails.root.join("config/prompts/extract_events.md")

    def initialize(provider: Llm::Provider.new)
      @provider = provider
    end

    def call(written_on:, body:)
      prompt = render_prompt(written_on: written_on, body: body)
      @provider.complete(prompt: prompt)
    end

    private

    def render_prompt(written_on:, body:)
      date = written_on.is_a?(Date) ? written_on : Date.parse(written_on.to_s)
      next_monday = date - (date.cwday - 1) + 7
      next_sunday = next_monday + 6

      PROMPT_PATH.read
        .gsub("{{written_on}}", date.iso8601)
        .gsub("{{written_on_weekday}}", date.strftime("%A"))
        .gsub("{{next_week_start}}", next_monday.iso8601)
        .gsub("{{next_week_end}}", next_sunday.iso8601)
        .gsub("{{body}}", body.to_s)
    end
  end
end
