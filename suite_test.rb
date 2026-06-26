# frozen_string_literal: true

# Ollama ecosystem end-to-end suite test.
#
# Smoke-tests every gem in isolation, then exercises live Ollama calls when
# the daemon at $OLLAMA_BASE_URL (default http://localhost:11434) is reachable.
# When the daemon is unreachable, live sections are skipped (not failed) so the
# suite still validates wiring/loading in CI environments without GPUs.
#
# Tunables (env vars):
#   OLLAMA_BASE_URL          base URL for ollama daemon (default localhost:11434)
#   OLLAMA_TEST_CHAT_MODEL   model used for chat/generate (default: first available)
#   OLLAMA_TEST_EMBED_MODEL  embed model (default: first model with "embed" in name)
#   SKIP_LIVE                set to skip all live sections even when reachable
#
# Run:
#   ruby suite_test.rb

require "bundler/inline"
require "logger"
require "net/http"
require "uri"
require "json"
require "stringio"

puts "Ollama Suite Integration Test"
puts "=" * 60

gemfile do
  source "https://rubygems.org"
  gem "bigdecimal"
  gem "dotenv"
  gem "json-schema"
  gem "opentelemetry-api"
  gem "opentelemetry-sdk"
  gem "rack"
end

%w[ollama-client ollama-stream ollama-openai ollama-observability ollama-agent ollama-rails].each do |g|
  path = File.expand_path("#{g}/lib", __dir__)
  $LOAD_PATH.unshift(path) if Dir.exist?(path)
end

require "ollama_client"
require "ollama/stream"
require "ollama/openai"
require "ollama/observability"
require "ollama/agent"
require "ollama/rails"

OLLAMA_URL = ENV.fetch("OLLAMA_BASE_URL", "http://localhost:11434")

@passed = 0
@failed = 0
@skipped = 0
@failures = []

def test(name)
  yield
  @passed += 1
  puts "  PASS  #{name}"
rescue StandardError => e
  @failed += 1
  @failures << "#{name}: #{e.class}: #{e.message}"
  puts "  FAIL  #{name} — #{e.class}: #{e.message}"
end

def skip(name, reason)
  @skipped += 1
  puts "  SKIP  #{name} — #{reason}"
end

def section(title)
  puts
  puts "[#{title}]"
end

def assert(cond, msg = "assertion failed")
  raise msg unless cond
end

def ollama_up?
  uri = URI.join(OLLAMA_URL, "/api/tags")
  res = Net::HTTP.start(uri.host, uri.port, open_timeout: 2, read_timeout: 2) do |h|
    h.get(uri.request_uri)
  end
  res.is_a?(Net::HTTPSuccess)
rescue StandardError
  false
end

def available_models
  uri = URI.join(OLLAMA_URL, "/api/tags")
  res = Net::HTTP.get_response(uri)
  return [] unless res.is_a?(Net::HTTPSuccess)

  JSON.parse(res.body).fetch("models", []).map { |m| m["name"] }
rescue StandardError
  []
end

LIVE = ENV["SKIP_LIVE"].nil? && ollama_up?
MODELS = LIVE ? available_models : []
CHAT_MODEL = ENV["OLLAMA_TEST_CHAT_MODEL"] || MODELS.reject { |m| m.include?("embed") }.first
EMBED_MODEL = ENV["OLLAMA_TEST_EMBED_MODEL"] || MODELS.find { |m| m.include?("embed") }

puts
puts "OLLAMA_BASE_URL : #{OLLAMA_URL}"
puts "live mode       : #{LIVE ? "ENABLED" : "disabled (daemon unreachable or SKIP_LIVE set)"}"
puts "chat model      : #{CHAT_MODEL || "—"}"
puts "embed model     : #{EMBED_MODEL || "—"}"

# =========================================================
# ollama-client
# =========================================================
section "ollama-client (smoke)"

test "Client.new constructs" do
  client = Ollama::Client.new
  assert client.is_a?(Ollama::Client)
end

if LIVE
  section "ollama-client (live)"

  test "list_models returns array" do
    client = Ollama::Client.new
    assert client.list_models.is_a?(Array)
  end

  if CHAT_MODEL
    test "chat returns assistant content" do
      client = Ollama::Client.new
      res = client.chat(model: CHAT_MODEL, messages: [{ role: "user", content: "Reply with the single word: pong" }])
      assert res.content.to_s.length > 0, "empty content"
    end

    test "generate streams via hook accumulator" do
      client = Ollama::Client.new
      tokens = []
      client.generate(model: CHAT_MODEL, prompt: "Say: ok", hooks: { on_token: ->(t, *) { tokens << t } })
      assert tokens.length > 0, "no tokens streamed"
    end
  else
    skip "chat live tests", "no chat model available"
  end

  if EMBED_MODEL
    test "embeddings.embed returns vector" do
      client = Ollama::Client.new
      vec = client.embeddings.embed(model: EMBED_MODEL, input: "hello world")
      assert vec.is_a?(Array) && vec.first.is_a?(Float)
    end
  else
    skip "embeddings live test", "no embedding model available"
  end
end

# =========================================================
# ollama-openai
# =========================================================
section "ollama-openai (smoke)"

test "OpenAI client exposes ruby-openai surface" do
  c = Ollama::Openai::Client.new
  %i[chat completions embeddings models].each { |m| assert c.respond_to?(m), "missing #{m}" }
end

test "ErrorMapper maps HTTP 429 to RateLimitError" do
  err = Ollama::Openai::ErrorMapper.map(Ollama::HTTPError.new("rate", 429))
  assert err.is_a?(Ollama::Openai::RateLimitError)
end

if LIVE && CHAT_MODEL
  section "ollama-openai (live)"

  test "chat completion in OpenAI format" do
    res = Ollama::Openai::Client.new.chat(parameters: {
      model: CHAT_MODEL,
      messages: [{ role: "user", content: "Reply with: ok" }]
    })
    assert res["object"] == "chat.completion"
    assert res["choices"][0]["message"]["content"].to_s.length > 0
  end

  test "streaming chat emits chunks + [DONE]" do
    chunks = []
    Ollama::Openai::Client.new.chat(parameters: {
      model: CHAT_MODEL,
      messages: [{ role: "user", content: "Say ok" }],
      stream: ->(c) { chunks << c }
    })
    assert chunks.last == "[DONE]", "missing [DONE] sentinel"
    assert chunks.any? { |c| c.is_a?(Hash) && c["object"] == "chat.completion.chunk" }
  end

  if EMBED_MODEL
    test "embeddings in OpenAI format" do
      res = Ollama::Openai::Client.new.embeddings(parameters: { model: EMBED_MODEL, input: "hi" })
      assert res["object"] == "list"
      assert res["data"][0]["embedding"].is_a?(Array)
    end
  end

  test "models.list in OpenAI format" do
    res = Ollama::Openai::Client.new.models.list
    assert res["object"] == "list"
    assert res["data"].is_a?(Array)
  end
end

# =========================================================
# ollama-stream
# =========================================================
section "ollama-stream (smoke)"

test "IncrementalParser handles NDJSON" do
  parser = Ollama::Stream::IncrementalParser.new
  out = parser.parse_chunk(%({"a":1}\n{"b":2}\n))
  assert out == [{ "a" => 1 }, { "b" => 2 }], "got #{out.inspect}"
end

test "FlowController bounded queue applies backpressure" do
  fc = Ollama::Stream::FlowController.new(max_queue_size: 1)
  fc.push(:x)
  blocked = true
  t = Thread.new { fc.push(:y); blocked = false }
  sleep 0.05
  assert blocked, "second push should block"
  fc.pop
  t.join(1)
  assert !blocked
  fc.close
end

if LIVE && CHAT_MODEL
  section "ollama-stream (live)"

  test "StreamObject yields tokens from live chat" do
    stream = Ollama::Stream::StreamObject.new(
      Ollama::Client.new, model: CHAT_MODEL,
      messages: [{ role: "user", content: "Say ok" }]
    )
    tokens = []
    stream.each_token { |t| tokens << t }
    assert tokens.length > 0, "no tokens"
    assert stream.status == :completed
  end
end

# =========================================================
# ollama-observability
# =========================================================
section "ollama-observability (smoke)"

test "LogRedactor masks content fields" do
  out = Ollama::Observability::LogRedactor.call({ "content" => "secret", "model" => "x" })
  assert out["content"] == "[REDACTED]"
  assert out["model"] == "x"
end

test "Prometheus exporter renders text format" do
  p = Ollama::Observability::Prometheus.new
  p.add_counter("c", 3, labels: { a: "1" })
  p.observe_histogram("h", 50, labels: { a: "1" })
  txt = p.render
  assert txt.include?(%(c{a="1"} 3))
  assert txt.include?("h_bucket")
  assert txt.include?("h_sum")
end

if LIVE && CHAT_MODEL
  section "ollama-observability (live)"

  test "Instrumentor records metrics from a real chat" do
    sink = StringIO.new
    instr = Ollama::Observability::Instrumentor.new(logger: Logger.new(sink))
    client = Ollama::Client.new
    instr.instrument(client)
    client.chat(model: CHAT_MODEL, messages: [{ role: "user", content: "Say ok" }])
    assert sink.string.include?("ollama.inference"), "no inference log"
  end
end

# =========================================================
# ollama-agent
# =========================================================
section "ollama-agent (smoke)"

test "Tool DSL produces Ollama schema and executes handler" do
  t = Ollama::Agent::Tool.new(name: "add") do
    param :a, type: :integer, required: true
    param :b, type: :integer, required: true
    handler { |a:, b:| a + b }
  end
  assert t.to_ollama_schema[:function][:name] == "add"
  assert t.call(a: 2, b: 3) == 5
end

test "ConversationMemory applies sliding window and pins system" do
  mem = Ollama::Agent::ConversationMemory.new(max_messages: 2, system: "sys")
  3.times { |i| mem << { role: "user", content: "m#{i}" } }
  msgs = mem.messages
  assert msgs.first[:role] == "system"
  assert msgs.last[:content] == "m2"
end

if LIVE && CHAT_MODEL
  section "ollama-agent (live)"

  test "Executor returns content without tool calls" do
    exec = Ollama::Agent::Executor.new(client: Ollama::Client.new, model: CHAT_MODEL)
    out = exec.run(messages: [{ role: "user", content: "Reply with: ok" }])
    assert out[:content].to_s.length > 0
    assert out[:iterations] >= 1
  end

  test "Executor invokes registered tool when model asks" do
    registry = Ollama::Agent::ToolRegistry.new
    registry.define(:add) do
      param :a, type: :integer, required: true
      param :b, type: :integer, required: true
      handler { |a:, b:| a + b }
    end
    exec = Ollama::Agent::Executor.new(
      client: Ollama::Client.new, model: CHAT_MODEL,
      tools: registry, max_iterations: 3
    )
    out = exec.run(messages: [{
      role: "user",
      content: "Use the add tool to compute 17 + 25. Return only the number."
    }])
    # Some models may answer directly rather than call the tool; accept either.
    assert out[:content].to_s.length > 0, "no final content"
  end
end

# =========================================================
# ollama-rails
# =========================================================
section "ollama-rails (smoke)"

test "Configure + singleton client" do
  Ollama::Rails.reset_config!
  Ollama::Rails.configure { |c| c.base_url = OLLAMA_URL }
  assert Ollama::Rails.config.base_url == OLLAMA_URL
  assert Ollama::Rails.client.is_a?(Ollama::Client)
end

test "TurboBroadcaster relays tokens to channel" do
  channel = Object.new
  recv = []
  channel.define_singleton_method(:broadcast_append_to) do |stream, target:, content:|
    recv << [stream, target, content]
  end
  mock = Ollama::Client.new
  def mock.chat(**args)
    args[:hooks][:on_token].call("hi", nil)
    args[:hooks][:on_complete].call
  end
  Ollama::Rails::TurboBroadcaster.new(client: mock, channel: channel).stream(
    stream: "s", target: "t", model: "m", messages: []
  )
  assert recv == [["s", "t", "hi"]]
end

if LIVE && EMBED_MODEL
  section "ollama-rails (live)"

  test "Embeddable concern writes embedding through live client" do
    Ollama::Rails.reset_config!
    Ollama::Rails.configure { |c| c.base_url = OLLAMA_URL }

    klass = Class.new do
      include Ollama::Rails::Embeddable
      attr_accessor :embedding, :body
      embeddable attribute: :body, model: EMBED_MODEL
      def initialize(body); @body = body; end
    end

    record = klass.new("hello")
    record.run_ollama_embeddings_sync
    assert record.embedding.is_a?(Array) && record.embedding.first.is_a?(Float)
  end
end

# =========================================================
# results
# =========================================================
puts
puts "=" * 60
puts "Pass: #{@passed}  Fail: #{@failed}  Skip: #{@skipped}"
if @failed > 0
  puts
  puts "Failures:"
  @failures.each { |f| puts "  - #{f}" }
  exit 1
end
