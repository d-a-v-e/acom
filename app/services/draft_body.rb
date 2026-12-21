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

    prompt = PROMPT_PATH.read
      .gsub("{{written_on}}", written_on.to_s)
      .gsub("{{events}}", JSON.pretty_generate(events))
    @client.complete(prompt: prompt)
  end
end
