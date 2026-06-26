# frozen_string_literal: true

require "bundler/inline"

gemfile do
  source "https://rubygems.org"
  gem "bigdecimal"
  gem "dotenv"
  gem "json-schema"
end

$LOAD_PATH.unshift(File.expand_path("ollama-client/lib", __dir__))
$LOAD_PATH.unshift(File.expand_path("ollama-agent/lib", __dir__))

require "ollama_client"
require "ollama/agent"

puts "🦙 Testing Ollama::Agent with Llama.cpp Integration..."

# 1. Setup Config for llama.cpp server
config = Ollama::Config.new
config.provider = :llama_cpp
config.base_url = "http://localhost:8080" # Default llama-server port
config.timeout = 180 # Allow longer timeout for llama.cpp generation

client = Ollama::Client.new(config: config)
puts "  Configured Client with provider: #{client.provider.class}"

# 2. Define Tools via ToolRegistry
tools = Ollama::Agent::ToolRegistry.new
tools.define(:calculate, description: "Perform basic arithmetic calculation") do
  param :operation, type: :string, description: "The operation: add, subtract, multiply, divide", required: true
  param :a, type: :number, description: "First number", required: true
  param :b, type: :number, description: "Second number", required: true
  handler do |operation:, a:, b:|
    puts "  🔧 [Tool Executing] calculate(operation: #{operation.inspect}, a: #{a}, b: #{b})"
    case operation
    when "add" then a + b
    when "subtract" then a - b
    when "multiply" then a * b
    when "divide" then a / b.to_f
    else "unknown operation"
    end
  end
end

puts "  Registered Tools: #{tools.names.join(', ')}"

# 3. Execute Agent Loop
model_name = "google_gemma-4-E4B-it-Q4_K_M.gguf"
puts "\n--- Running Agent Executor on #{model_name} ---"
puts "  User Prompt: What is 15 multiplied by 4?"

executor = Ollama::Agent::Executor.new(client: client, model: model_name, tools: tools)

begin
  result = executor.run(
    messages: [{ role: "user", content: "What is 15 multiplied by 4? Use the calculate tool." }]
  )

  puts "\n✅ Final Agent Response:"
  puts "  #{result[:content]}"
  puts "\n📊 Execution Stats:"
  puts "  Total Iterations: #{result[:iterations]}"
  puts "  Halted Reason: #{result[:halted] || 'Clean Completion'}"
  puts "\n📜 Conversation History:"
  result[:messages].each do |msg|
    puts "  [#{msg[:role].upcase}]: #{msg[:content] || msg[:tool_calls].inspect}"
  end
rescue StandardError => e
  puts "❌ Agent Execution Failed: #{e.message}"
  puts e.backtrace.join("\n")
end
