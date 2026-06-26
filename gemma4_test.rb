# frozen_string_literal: true

require "bundler/inline"

gemfile do
  source "https://rubygems.org"
  gem "bigdecimal"
  gem "dotenv"
  gem "json-schema"
end

# Load local gems
$LOAD_PATH.unshift(File.expand_path("ollama-client/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("ollama-agent/lib", __dir__))

require "ollama_client"
require "ollama/agent"

puts "🦙 Testing Llama.cpp + Gemma-4-IT Agent..."

# 1. Setup Config for llama.cpp server
config = Ollama::Config.new
config.provider = :llama_cpp
config.base_url = "http://localhost:8080"
# Ensure the model name matches the profile pattern for Gemma-4
config.model = "gemma-4-it" 
config.timeout = 60 # Increase timeout for local inference

client = Ollama::Client.new(config: config)

# 2. Define a simple tool
registry = Ollama::Agent::ToolRegistry.new
registry.define(:get_current_time, description: "Get the system time") do
  handler { Time.now.to_s }
end

# 3. Setup Executor
executor = Ollama::Agent::Executor.new(
  client: client,
  model: config.model,
  tools: registry
)

# 4. Run the Agent
puts "\n💬 User: What time is it? Please use your tool."

begin
  # Check connection
  Net::HTTP.get(URI("#{config.base_url}/health"))
  
  # Run the loop
  result = executor.run(
    messages: [
      { role: "user", content: "What time is it? Please use your tool." }
    ]
  )

  puts "\n🎉 Agent Final Answer:"
  puts result[:content]
rescue Errno::ECONNREFUSED
  puts "\n❌ Connection Refused."
  puts "   Ensure your llama-server is running:"
  puts "   ./llama-server -m google_gemma-4-E4B-it-Q4_K_M.gguf --port 8080"
rescue StandardError => e
  puts "\n❌ Error: #{e.message}"
  
  puts "\n--- Integration Check ---"
  profile = client.profile(config.model)
  puts "✅ Model Profile: #{profile.family} (Tool Calling: #{profile.tool_calling?})"
  
  messages = [{ role: "user", content: "hi" }]
  adapter = Ollama::PromptAdapters.for(profile)
  adapted = adapter.adapt_messages(messages, tools: registry.to_ollama_tools)
  
  if adapted.first[:content].include?("access to tools")
    puts "✅ Prompt Adapter is correctly injecting tool instructions for Gemma-4."
  else
    puts "❌ Prompt Adapter failed to inject instructions."
  end
end
