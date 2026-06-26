Using the ollama-client gem I want to check which of the cloud models are accessible free and create a list of them <https://github.com/shubhamtaywade82/ollama-client>

# Ollama::Client

[![CI](https://github.com/shubhamtaywade82/ollama-client/actions/workflows/main.yml/badge.svg)](https://github.com/shubhamtaywade82/ollama-client/actions)
[![Gem Version](https://badge.fury.io/rb/ollama-client.svg)](https://rubygems.org/gems/ollama-client)
[![Ruby](https://img.shields.io/badge/ruby-%3E%3D%203.0-ruby.svg)](https://www.ruby-lang.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE.txt)

> **A production-safe Ollama client for Rails & agent systems.**

Not a chatbot UI. Not a 1:1 API wrapper.
A failure-aware, contract-driven client that covers **all 12 Ollama API endpoints** with production guarantees.

**Correctness. Determinism. Failure-aware design. Nothing else.**

## Why This Gem Exists

Other Ollama clients give you raw HTTP access. This one gives you **production guarantees**:

| What goes wrong | What other gems do | What `ollama-client` does |
|---|---|---|
| Model isn't downloaded | Raise error | Auto-pull → retry |
| Ollama server is down | Hang for 60s | Fast-fail instantly |
| LLM returns broken JSON | Crash your parser | Repair prompt → retry |
| Request times out | Raise immediately | Exponential backoff |
| Schema violation | You find out in prod | `SchemaViolationError` before it reaches your code |

## Installation

```ruby
gem "ollama-client"
```

## Quick Start

Works out of the box — all defaults are production-safe:

```ruby
require "ollama_client"

client = Ollama::Client.new
# model: "llama3.2:3b", timeout: 30, retries: 2, strict_json: true
```

### Chat (Multi-turn Conversations)

The primary endpoint for agentic usage:

```ruby
response = client.chat(
  messages: [
    { role: "system", content: "You are a helpful assistant." },
    { role: "user", content: "What is Ruby?" }
  ]
)

response.message.content  # => "Ruby is a dynamic, open source..."
response.message.role     # => "assistant"
response.done?            # => true
response.done_reason      # => "stop"
response.total_duration   # => 1234567 (nanoseconds)
```

#### Tool Calling

```ruby
messages = [{ role: "user", content: "What is the weather in London?" }]

tools = [
  {
    type: "function",
    function: {
      name: "get_weather",
      description: "Get weather for a city",
      parameters: {
        type: "object",
        properties: { city: { type: "string" } },
        required: ["city"]
      }
    }
  }
]

response = client.chat(messages: messages, tools: tools)
response.message.tool_calls.first.name       # => "get_weather"
response.message.tool_calls.first.arguments  # => { "city" => "London" }
```

#### Structured Output (JSON Schema)

```ruby
messages = [{ role: "user", content: "What is the capital of France? Answer in JSON." }]
schema = { type: "object", properties: { answer: { type: "string" } } }

response = client.chat(messages: messages, format: schema)
JSON.parse(response.message.content)  # => { "answer" => "Paris" }
```

#### Thinking Mode

> **Note:** Requires a thinking-capable model (e.g. `deepseek-coder:6.7b`, `qwen3:0.6b`).

```ruby
messages = [{ role: "user", content: "What is the square root of 144?" }]

response = client.chat(messages: messages, model: "qwen3:0.6b", think: true)
response.message.thinking  # => "Let me reason through this..."
response.message.content   # => "The answer is 12."
```

#### Chat Options

```ruby
messages = [{ role: "user", content: "Hello" }]

client.chat(
  messages: messages,
  model: "qwen2.5-coder:7b",             # Override default model
  options: { temperature: 0.8 }, # Runtime options
  keep_alive: "10m",           # Keep model loaded
  logprobs: true,              # Return log probabilities
  top_logprobs: 5
)
```

### Generate (Prompt → Completion)

```ruby
client.generate(prompt: "Explain Ruby blocks in one sentence.")
# => "Ruby blocks are anonymous closures passed to methods..."
```

#### Structured JSON (Agents / Planners)

```ruby
schema = {
  "type" => "object",
  "required" => ["action", "confidence"],
  "properties" => {
    "action" => { "type" => "string", "enum" => ["search", "calculate", "finish"] },
    "confidence" => { "type" => "number" }
  }
}

result = client.generate(prompt: "User wants weather in Paris.", schema: schema)
result["action"]     # => "search"
result["confidence"] # => 0.95
```

If the LLM returns invalid JSON, the client automatically retries with a repair prompt. You get valid output or a typed exception — never a silent failure.

#### Structured Thinking (Zero-Magic CoT extraction)

You can ask reasoning models to output their thoughts separately from the final answer. `ollama-client` enforces this via strict JSON schema prompting.

> **Note:** Requires a thinking model. Supported defaults: `/deepseek/i`, `/qwen/i`, `/r1/i`.

```ruby
schema = {
  "type" => "object",
  "required" => ["decision"],
  "properties" => {
    "decision" => { "type" => "string" }
  }
}

result = client.generate(
  model: "deepseek-r1",
  prompt: "Should we BUY or WAIT?",
  schema: schema,
  think: true,
  return_reasoning: true
)

result["reasoning"]          # => "...step by step analysis..."
result["final"]["decision"]  # => "WAIT"
```

#### Generate Options

```ruby
client.generate(
  prompt: "Write a poem",
  model: "qwen3:0.6b",               # Explicitly use a thinking model
  system: "You are a poet",          # System prompt
  think: true,                       # Thinking output
  keep_alive: "5m",                  # Keep model loaded
  options: { temperature: 0.8 }      # Runtime options
)
```

### Streaming (Observer Hooks)

No raw SSE. No state corruption risk. Works with both `chat` and `generate`:

```ruby
# Stream generate tokens
client.generate(
  prompt: "Write a haiku about code.",
  hooks: {
    on_token:    ->(token) { print token },
    on_error:    ->(err)   { warn err.message },
    on_complete: ->        { puts "\nDone" }
  }
)

# Stream chat tokens with log probabilities
client.chat(
  messages: [{ role: "user", content: "Tell me a story" }],
  logprobs: true,
  hooks: {
    # If your block takes 2 args, it receives the logprobs array for that token
    on_token: ->(token, logprobs) {
      print token
      # logprobs is an Array of Hashes, e.g. [{"token"=>"Once", "logprob"=>-0.12}, ...]
    },
    on_complete: -> { puts }
  }
)
```

### Embeddings (RAG)

```ruby
client.embeddings.embed(model: "nomic-embed-text:latest", input: "What is Ruby?")
# => [0.12, -0.05, 0.88, ...]

# Batch embeddings
client.embeddings.embed(model: "nomic-embed-text:latest", input: ["text1", "text2"])

# With options
client.embeddings.embed(
  model: "nomic-embed-text:latest",
  input: "text",
  truncate: true,        # Truncate long inputs
  dimensions: 256,       # Embedding dimensions
  keep_alive: "5m"       # Keep model loaded
)
```

### Model Management

```ruby
client.list_models              # Returns models with details & automatic capabilities map
# => [{ "name" => "llama3.1", "capabilities" => { "tools" => true, "thinking" => false, ... }, ... }]
client.list_model_names         # Just names: ["qwen2.5-coder:7b", "llama3.2:3b", ...]
client.list_running             # Currently loaded models (aliased as `ps`)
client.show_model(model: "qwen2.5-coder:7b")           # Model details, capabilities
client.show_model(model: "qwen2.5-coder:7b", verbose: true)  # Include model_info
client.pull("llama3.2:3b")                      # Download a model
client.delete_model(model: "old-model")      # Remove a model
client.copy_model(source: "qwen2.5-coder:7b", destination: "qwen2.5-coder:7b-backup")
client.create_model(model: "my-model", from: "qwen2.5-coder:7b", system: "You are Alpaca")
client.push_model(model: "user/my-model")    # Push to registry
client.version                               # => "0.12.6"
```

### Runtime Options

Pass via `options:` on `chat` or `generate`:

```ruby
messages = [{ role: "user", content: "Tell me a joke" }]

options = Ollama::Options.new(
  temperature: 0.7,
  num_predict: 256,
  stop: ["END"],
  presence_penalty: 0.5,
  frequency_penalty: -0.3
)

client.chat(messages: messages, options: options.to_h)
```

<details>
<summary>All supported options</summary>

| Option | Type | Description |
|---|---|---|
| `temperature` | Float (0–2) | Sampling temperature |
| `top_p` | Float (0–1) | Nucleus sampling |
| `top_k` | Integer | Top-K sampling |
| `num_ctx` | Integer | Context window size |
| `num_predict` | Integer | Max tokens to generate |
| `repeat_penalty` | Float (0–2) | Repeat penalty |
| `seed` | Integer | Random seed |
| `stop` | Array | Stop sequences |
| `tfs_z` | Float | Tail-free sampling |
| `mirostat` | 0/1/2 | Mirostat sampling mode |
| `mirostat_tau` | Float | Mirostat target entropy |
| `mirostat_eta` | Float | Mirostat learning rate |
| `typical_p` | Float (0–1) | Typical-p sampling |
| `presence_penalty` | Float (-2–2) | Presence penalty |
| `frequency_penalty` | Float (-2–2) | Frequency penalty |
| `num_gpu` | Integer | GPU layers |
| `num_thread` | Integer | CPU threads |
| `num_keep` | Integer | Tokens to keep for context |

</details>

## CLI

A strict, JSON-first CLI ships with the gem:

```bash
# Generate text
ollama-client generate --prompt "Explain Ruby blocks"

# Structured output with schema
echo '{"type":"object","properties":{"category":{"type":"string"}}}' > schema.json
ollama-client generate --prompt "Classify this" --schema schema.json --json

# Stream tokens
ollama-client generate --prompt "Write a poem" --stream

# Embeddings
ollama-client embed --input "What is Ruby?" --model nomic-embed-text:latest

# List models
ollama-client models

# Pull a model
ollama-client pull llama3.2:3b
```

All errors output as structured JSON to stderr. No hidden behavior.

## Console (Debug Mode)

```bash
bin/console
```

```ruby
verbose!  # Enable HTTP request/response logging
quiet!    # Disable it

client = Ollama::Client.new
client.version  # Prints full HTTP request/response to STDERR
```

## Failure Behaviors

| Scenario | What happens |
|---|---|
| **Model missing (404)** | Auto-pull → retry your request |
| **Server unreachable** | Instant `Ollama::Error` — no waiting |
| **Timeout** | Exponential backoff (`2^attempt` seconds) |
| **Invalid JSON** | Repair prompt → retry → `InvalidJSONError` if exhausted |
| **Schema violation** | Repair prompt → retry → `SchemaViolationError` if exhausted |
| **Streaming error** | `StreamError` raised with Ollama's error message |

## v1.0 Stability Contract

The public API is locked. See [API_CONTRACT.md](API_CONTRACT.md) for the full specification.

1. All method signatures are stable until v2.0
2. Error class hierarchy is stable until v2.0
3. Recovery behaviors (auto-pull, backoff, repair) are guaranteed
4. No silent coercion of malformed JSON — ever
5. Typed errors over generic exceptions — always

## Testing

```bash
# Unit + lint
bundle exec rake

# Integration (requires running Ollama)
OLLAMA_INTEGRATION=1 bundle exec rspec spec/integration/
```

## License

MIT. See [LICENSE.txt](LICENSE.txt).

## OpenAI-Compatible Facade (Optional Extension)

OpenAI compatibility is intentionally isolated from the core runtime.
Load it explicitly when needed:

```ruby
require "ollama_client"
require "ollama/openai"

client = Ollama::Client.new

client.openai.models.list
client.openai.chat.completions.create(
  model: "qwen2.5-coder:7b",
  messages: [{ role: "user", content: "hello" }]
)
client.openai.completions.create(model: "llama3.2:3b", prompt: "Write one line")
client.openai.embeddings.create(model: "nomic-embed-text", input: "ruby")
```

## Raw Endpoint Escape Hatch (New)

Access unsupported and future endpoints without waiting for wrapper updates:

```ruby
client = Ollama::Client.new

client.raw.post("/api/chat", payload: {
  model: "llama3.2:3b",
  messages: [{ role: "user", content: "hello" }],
  stream: false
})
```

## Transport Adapter (Foundation)

The client now resolves HTTP through a transport adapter boundary.
Default remains Net::HTTP, and the API is forward-compatible with future adapters.

```ruby
config = Ollama::Config.new
config.transport_adapter = :net_http
client = Ollama::Client.new(config: config)
```

Transport internals now normalize responses through a transport response object
(`status`, `headers`, `body`, `duration_ms`) to support future adapters and observability.
A stream transport contract (`transport.stream`) is also defined as the next expansion point.

### Mock transport (testing)

For deterministic tests without a live Ollama server:

```ruby
config = Ollama::Config.new
config.transport_adapter = :mock
client = Ollama::Client.new(config: config)

transport = client.instance_variable_get(:@transport)
transport.enqueue(status: 200, body: '{"version":"0.0.0-test"}')
client.version # => "0.0.0-test"
```

### Error taxonomy foundation

Runtime now includes explicit typed transport/runtime errors such as:
`UnauthorizedError`, `ModelUnavailableError`, `ConnectionFailedError`, and
`MalformedResponseError` for safer retry and policy layering.

For `ollama-client`, the cleanest approach is to query Ollama Cloud directly and build the list dynamically instead of hardcoding model names.

## What Ollama Exposes

Ollama Cloud provides:

```http
GET https://ollama.com/api/tags
```

which returns the cloud-accessible models. ([docs.ollama.com][1])

Cloud-enabled models are also visible in Ollama's cloud catalog. ([ollama.com][2])

---

## Problem

Ollama currently does **not** expose a documented API field saying:

```json
{
  "free": true
}
```

or

```json
{
  "plan": "free"
}
```

for models. ([docs.ollama.com][1])

Therefore there is no guaranteed API-only way to determine whether a model is available under the Free plan.

---

## Practical Solution

Maintain a capability probe.

### Step 1

List cloud models:

```ruby
response = client.raw.get("https://ollama.com/api/tags")
```

or add a wrapper:

```ruby
client.cloud_models
```

### Step 2

Attempt a tiny inference:

```ruby
client.chat(
  model: model_name,
  messages: [
    { role: "user", content: "ping" }
  ]
)
```

### Step 3

Interpret result:

| Result | Meaning                      |
| ------ | ---------------------------- |
| 200    | Available to current account |
| 403    | Plan restriction             |
| 402    | Usage limit reached          |
| 404    | Model unavailable            |
| 429    | Rate limit                   |

This gives the actual truth for the signed-in account.

---

## Models Known To Be Usable On Free Tier

Based on Ollama's Free plan documentation and community testing, these have been reported as available on Free accounts: ([ollama.com][3])

| Model              |
| ------------------ |
| `gpt-oss:20b`      |
| `gpt-oss:120b`     |
| `deepseek-v3.2`    |
| `qwen3-coder-next` |
| `glm-5`            |
| `minimax-m2.5`     |
| `kimi-k2.6`        |

Ollama states that Free accounts have access to cloud models, but with light usage limits and lower concurrency than paid plans. ([ollama.com][3])

---

## Recommended ollama-client API

I would add a Cloud namespace:

```ruby
client.cloud.models
```

returns:

```ruby
[
  {
    name: "gpt-oss:20b",
    cloud: true,
    accessible: true
  },
  {
    name: "deepseek-v4-pro",
    cloud: true,
    accessible: false,
    reason: "plan_restricted"
  }
]
```

Implementation:

```ruby
module Ollama
  class CloudModels
    def initialize(client)
      @client = client
    end

    def accessible
      models.select do |model|
        available?(model["name"])
      end
    end

    private

    def available?(name)
      @client.chat(
        model: name,
        messages: [{ role: "user", content: "ping" }]
      )

      true
    rescue Ollama::UnauthorizedError,
           Ollama::ModelUnavailableError
      false
    end
  end
end
```

This is more reliable than maintaining a static free-model list because Ollama changes cloud offerings frequently. ([ollama.com][2])

For `ollama-client`, I would treat **"accessible by the authenticated account"** as the source of truth rather than **"free model"**, because availability depends on plan, quotas, and Ollama's evolving cloud catalog.

[1]: https://docs.ollama.com/cloud?utm_source=chatgpt.com "Cloud"
[2]: https://ollama.com/search?c=cloud&utm_source=chatgpt.com "Cloud models"
[3]: https://ollama.com/pricing?utm_source=chatgpt.com "Pricing"
If you're talking about checking **hundreds of cloud models for accessibility**, you absolutely should not do:

```ruby
models.each do |model|
  check_model(model)
end
```

That will be painfully slow.

## Recommended Architecture

### Layer 1: Concurrent HTTP Requests

Use a bounded thread pool.

Ruby MRI releases the GVL during HTTP I/O, so network-bound requests benefit from threads.

```ruby
require "concurrent-ruby"

pool = Concurrent::FixedThreadPool.new(10)

results = Concurrent::Array.new

models.each do |model|
  pool.post do
    accessible = accessible?(model["name"])

    results << {
      name: model["name"],
      accessible: accessible
    }
  end
end

pool.shutdown
pool.wait_for_termination

results
```

---

### Layer 2: Async Gem (Best Option)

For large model catalogs:

```ruby
gem "async"
gem "async-http"
```

```ruby
require "async"
require "async/http/internet"

Async do
  internet = Async::HTTP::Internet.new

  tasks = models.map do |model|
    Async do
      response =
        internet.post(
          "https://ollama.com/api/chat",
          {},
          payload(model)
        )

      {
        model: model["name"],
        status: response.status
      }
    end
  end

  results = tasks.map(&:wait)

  pp results
end
```

This scales significantly better than hundreds of threads.

---

### Layer 3: Future-Based API Inside ollama-client

I would expose:

```ruby
future =
  client.chat_async(
    model: "gpt-oss:20b",
    messages: [...]
  )

# do work

response = future.value
```

Implementation:

```ruby
def chat_async(...)
  Concurrent::Promises.future do
    chat(...)
  end
end
```

Usage:

```ruby
futures =
  models.map do |model|
    client.chat_async(
      model: model,
      messages: [{ role: "user", content: "ping" }]
    )
  end

results = futures.map(&:value!)
```

---

## Streaming Async

For agent systems, a better abstraction is:

```ruby
client.chat_stream_async(...)
```

Returns:

```ruby
Async::Queue
```

Example:

```ruby
queue =
  client.chat_stream_async(...)

while token = queue.dequeue
  puts token
end
```

This allows:

* Parallel model execution
* Parallel tool calls
* Fan-out reasoning
* Multi-model consensus

---

## What I'd Add To ollama-client

### Concurrent Batch

```ruby
client.batch_chat(
  requests: [
    { model: "qwen3", messages: [...] },
    { model: "gpt-oss:20b", messages: [...] },
    { model: "deepseek-v3.2", messages: [...] }
  ],
  concurrency: 10
)
```

Returns:

```ruby
[
  Success(...),
  Success(...),
  Failure(...)
]
```

---

### Async Future

```ruby
future = client.chat_async(...)
future.value
```

---

### Async Streaming

```ruby
stream = client.chat_stream_async(...)

stream.each do |token|
  puts token
end
```

---

For an agent framework like your Ollama Agent, I'd implement the internals using the Async gem rather than raw threads. It gives:

* Lower memory usage
* Better scalability
* Structured concurrency
* Cancellation support
* Timeouts
* Fan-out/fan-in execution

which becomes important when you start running multiple models, tool calls, embeddings, rerankers, and planners concurrently.
**Short answer: No, not in the core gem.**

For `ollama-client`, adding async as a **hard dependency** would be a mistake.

## Why

`ollama-client` is fundamentally:

* HTTP client
* Request/response wrapper
* Error recovery layer
* Schema enforcement layer

It is **not**:

* Agent runtime
* Workflow engine
* Orchestrator
* Concurrency framework

Most users do:

```ruby
client.chat(...)
client.generate(...)
client.embeddings.embed(...)
```

and don't need async at all.

---

## What Should Exist

### Core Gem

Keep:

```ruby
client.chat(...)
client.generate(...)
client.embed(...)
```

Synchronous.

This should remain the primary API.

---

### Optional Async Extension

Like your OpenAI facade:

```ruby
require "ollama_client"
require "ollama/async"
```

Then:

```ruby
future =
  client.chat_async(
    messages: [...]
  )

response = future.value
```

or

```ruby
client.batch_chat(...)
```

---

## Why Not Build Around Async Gem

The Async ecosystem is excellent, but introduces:

### Runtime assumptions

```ruby
Async do
  ...
end
```

Now users must understand:

* reactors
* tasks
* cancellation
* async-compatible libraries

Many Rails apps don't use Async.

Many Sidekiq jobs don't use Async.

Many scripts don't use Async.

---

## What Production Rails Users Actually Need

Usually:

```ruby
Parallel.map(models, in_threads: 10) do |model|
  client.chat(...)
end
```

or

```ruby
Concurrent::Promises.future do
  client.chat(...)
end
```

That's enough.

The bottleneck is almost always:

* model inference
* network latency

not Ruby thread scheduling.

---

## What I Would Add Instead

### 1. Configurable Connection Pool

More valuable than async.

```ruby
config.connection_pool_size = 20
```

using persistent HTTP connections.

---

### 2. Batch API

Very useful.

```ruby
client.batch_chat(
  requests: [...],
  concurrency: 10
)
```

Internally:

```ruby
Concurrent::FixedThreadPool
```

No Async dependency.

---

### 3. Future API (Optional)

```ruby
future = client.chat_async(...)
future.value
```

Implemented via:

```ruby
Concurrent::Promises.future
```

Dependency:

[concurrent-ruby](https://github.com/ruby-concurrency/concurrent-ruby?utm_source=chatgpt.com)

This is already battle-tested in Rails, Sidekiq, and production Ruby systems.

---

## For Ollama Agent

The agent framework is where async belongs.

Example:

```ruby
planner_task
tool_task
memory_task
reasoning_task
```

running concurrently.

That is orchestration logic, not HTTP client logic.

Architecture:

```text
ollama-client
├── chat
├── generate
├── embeddings
└── model management

ollama-agent
├── async execution
├── planners
├── validators
├── memory
├── tools
├── workflows
└── multi-model routing
```

That's a clean separation of responsibilities.

## Recommendation

For `ollama-client`:

* Keep core API synchronous.
* Do not add `async` gem as a required dependency.
* Consider adding:

  * `batch_chat`
  * `batch_generate`
  * optional `chat_async` / `generate_async`
* Implement concurrency with `concurrent-ruby`, not `async`.

For `ollama-agent`:

* Use Async (or another structured concurrency layer) there, where orchestration and parallel execution actually provide value.
For **`ollama-client` specifically**, I would not add full async infrastructure to the core runtime.

## What belongs in ollama-client

### Definitely Yes

#### 1. Future-based API

This is lightweight and useful.

```ruby
future = client.chat_async(
  model: "gpt-oss:20b",
  messages: [...]
)

# do other work

response = future.value!
```

Implementation:

```ruby
def chat_async(**args)
  Concurrent::Promises.future do
    chat(**args)
  end
end
```

Same for:

```ruby
client.generate_async(...)
client.embed_async(...)
```

---

#### 2. Batch Operations

Very valuable for cloud models.

```ruby
client.batch_chat(
  requests: [
    { model: "qwen3", messages: [...] },
    { model: "deepseek-v3.2", messages: [...] }
  ],
  concurrency: 5
)
```

Internally:

```ruby
Concurrent::FixedThreadPool
```

Use cases:

* Model benchmarking
* Accessibility checks
* Multi-model comparison
* Consensus generation

---

#### 3. Concurrent Cloud Capability Detection

Exactly the use case you asked about.

```ruby
client.cloud.accessible_models
```

Implementation:

```ruby
models.parallel_map do |model|
  probe(model)
end
```

No user-facing async complexity.

---

### Maybe

#### Streaming Enumerator

Instead of only callbacks:

Current:

```ruby
client.chat(
  hooks: {
    on_token: ->(token) { puts token }
  }
)
```

Could support:

```ruby
stream = client.chat_stream(...)

stream.each do |token|
  puts token
end
```

This feels more Ruby-like.

---

## What does NOT belong

### Async Reactor

Don't introduce:

```ruby
Async do
  ...
end
```

into the public API.

Problems:

* Additional dependency
* Different execution model
* Not needed for most users
* Increases maintenance burden

---

### Background Jobs

Don't add:

```ruby
client.chat_later(...)
```

That's a Sidekiq/ActiveJob concern.

---

### Workflow Engine

Don't add:

```ruby
client.parallel(
  planner: ...,
  researcher: ...,
  critic: ...
)
```

That's agent-runtime territory.

---

## If I Were Designing v1.1

I'd add only:

```ruby
client.chat_async(...)
client.generate_async(...)
client.embed_async(...)

client.batch_chat(...)
client.batch_generate(...)
client.batch_embed(...)
```

Backed by:

```ruby
gem "concurrent-ruby"
```

which is effectively the standard concurrency library in Ruby.

## Example

Checking cloud model accessibility:

```ruby
results = client.batch_chat(
  requests: models.map do |model|
    {
      model: model,
      messages: [
        { role: "user", content: "ping" }
      ]
    }
  end,
  concurrency: 10
)
```

Result:

```ruby
[
  {
    model: "gpt-oss:20b",
    success: true
  },
  {
    model: "deepseek-v4",
    success: false,
    error: "plan_restricted"
  }
]
```

That gives you concurrency where it is useful without turning `ollama-client` into an async framework. The gem remains a transport/runtime client, while orchestration stays in your `ollama-agent` project.
