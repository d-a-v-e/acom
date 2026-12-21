# frozen_string_literal: true

require "json"
require "net/http"
require "uri"

module Llm
  # Calls the Anthropic Messages API. Used only to draft Set B journal bodies.
  class Claude
    Error = Class.new(StandardError)

    DEFAULT_MODEL = "claude-sonnet-5-5"
    API_URL = "https://api.anthropic.com/v1/messages"
    API_VERSION = "2023-06-01"

    attr_reader :model

    def initialize(api_key: ENV["ANTHROPIC_API_KEY"], model: ENV.fetch("ACOM_CLAUDE_MODEL", DEFAULT_MODEL))
      @api_key = api_key
      @model = model
    end

    def complete(prompt:)
      raise Error, "ANTHROPIC_API_KEY is missing" if @api_key.blank?

      status, body = post_json(
        URI(API_URL),
        {
          model: @model,
          max_tokens: 1024,
          messages: [ { role: "user", content: prompt } ]
        }
      )
      unless status.between?(200, 299)
        raise Error, "Claude request failed (#{status}): #{body.to_s.truncate(200)}"
      end

      text = extract_text(JSON.parse(body))
      raise Error, "Claude response missing text" if text.blank?

      text
    rescue Errno::ECONNREFUSED, SocketError, Timeout::Error => e
      raise Error, "Claude unreachable: #{e.message}"
    end

    private

    def extract_text(parsed)
      Array(parsed["content"]).filter_map { |block| block["text"] if block["type"] == "text" }.join
    end

    # Returns [status_code Integer, body String]. Stubbed in specs.
    def post_json(uri, payload)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 120) do |http|
        request = Net::HTTP::Post.new(uri)
        request["Content-Type"] = "application/json"
        request["x-api-key"] = @api_key
        request["anthropic-version"] = API_VERSION
        request.body = JSON.generate(payload)
        response = http.request(request)
        [ response.code.to_i, response.body.to_s ]
      end
    end
  end
end
