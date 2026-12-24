# frozen_string_literal: true

require "rails_helper"

RSpec.describe Llm::Claude do
  it "POSTs to the messages API and returns the text blocks" do
    client = described_class.new(api_key: "test-key", model: "claude-sonnet-5-5")
    allow(client).to receive(:post_json) do |uri, payload|
      expect(uri.to_s).to eq("https://api.anthropic.com/v1/messages")
      expect(payload[:model]).to eq("claude-sonnet-5-5")
      expect(payload[:messages]).to eq([ { role: "user", content: "write an entry" } ])
      [ 200, { "content" => [ { "type" => "thinking", "thinking" => "plan" }, { "type" => "text", "text" => "Went to the pub." } ] }.to_json ]
    end

    expect(client.complete(prompt: "write an entry")).to eq("Went to the pub.")
  end
end
