# frozen_string_literal: true

# Shared helper for per-gem integration specs.
# Provides Ollama daemon detection + chat/embed model selection.
# Specs tag examples with `:integration` and call `skip_unless_live!`
# (or rely on the configured filter) so they no-op when the daemon is down.

require "net/http"
require "uri"
require "json"

module IntegrationHelper
  OLLAMA_URL = ENV.fetch("OLLAMA_BASE_URL", "http://localhost:11434")

  module_function

  def ollama_up?
    return @ollama_up if defined?(@ollama_up)

    uri = URI.join(OLLAMA_URL, "/api/tags")
    res = Net::HTTP.start(uri.host, uri.port, open_timeout: 2, read_timeout: 2) do |h|
      h.get(uri.request_uri)
    end
    @ollama_up = res.is_a?(Net::HTTPSuccess)
  rescue StandardError
    @ollama_up = false
  end

  def models
    return @models if defined?(@models)

    uri = URI.join(OLLAMA_URL, "/api/tags")
    res = Net::HTTP.get_response(uri)
    @models = if res.is_a?(Net::HTTPSuccess)
                JSON.parse(res.body).fetch("models", []).map { |m| m["name"] }
              else
                []
              end
  rescue StandardError
    @models = []
  end

  def chat_model
    ENV["OLLAMA_TEST_CHAT_MODEL"] || models.reject { |m| m.include?("embed") }.first
  end

  def embed_model
    ENV["OLLAMA_TEST_EMBED_MODEL"] || models.find { |m| m.include?("embed") }
  end

  # Returns nil when prerequisites are met; otherwise returns a skip reason string.
  def skip_reason(requires_chat: false, requires_embed: false)
    return "ollama daemon unreachable at #{OLLAMA_URL}" unless ollama_up?
    return "no chat model available" if requires_chat && chat_model.nil?
    return "no embedding model available" if requires_embed && embed_model.nil?

    nil
  end
end

RSpec.configure do |config|
  # Exclude :integration examples by default. Run with `INTEGRATION=1` to include.
  config.filter_run_excluding(:integration) unless ENV["INTEGRATION"]
end
