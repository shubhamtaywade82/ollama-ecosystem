# frozen_string_literal: true

require "bundler/inline"

gemfile do
  source "https://rubygems.org"
  gem "bigdecimal"
  gem "dotenv"
  gem "json-schema"
end

$LOAD_PATH.unshift(File.expand_path("ollama-client/lib", __dir__))
require "ollama_client"

puts "🦙 Testing Llama.cpp Integration..."

# 1. Setup Config for llama.cpp server
# Assumes llama-server is running (e.g. ./llama-server -m models/llama.gguf)
config = Ollama::Config.new
config.provider = :llama_cpp
config.base_url = "http://localhost:8080" # Default llama-server port

client = Ollama::Client.new(config: config)

puts "  Configured with provider: #{client.provider.class}"

# 2. Test simple completion (uses native /completion endpoint)
begin
  puts "\n--- Testing /completion (Native) ---"
  response = client.generate(model: "google_gemma-4-E4B-it-Q4_K_M.gguf", prompt: "Say hello world!", options: { num_predict: 10 })
  puts "  ✅ Response: #{response.strip}"

  puts "\n--- Testing /v1/chat/completions (OpenAI compat on llama.cpp) ---"
  chat_resp = client.chat(model: "google_gemma-4-E4B-it-Q4_K_M.gguf", messages: [{ role: "user", content: "Say hello world!" }], options: { temperature: 0.0 })
  puts "  ✅ Chat Response: #{chat_resp.message.content.strip}"
  puts "  📊 Chat Usage: #{chat_resp.usage}"
rescue StandardError => e
  puts "  ❌ Failed: #{e.message}"
  puts e.backtrace.join("\n")
end

# 3. Benefits of this integration
puts "\n✅ EFFECTIVE USAGE TIPS:"
puts "1. Start llama-server: CD to your /home/nemesis/llama.cpp and run the server."
puts "2. Provider Abstraction: By setting config.provider = :llama_cpp, you use native"
puts "   llama.cpp endpoints which are often faster than the OpenAI-compat ones."
puts "3. GBNF Grammars: You can pass raw GBNF strings to client.generate(format: '...') "
puts "   for extremely strict structural output."
puts "4. Ecosystem Compatibility: All other gems (agent, rails, observability) "
puts "   work perfectly because they consume the Ollama::Client abstraction."
