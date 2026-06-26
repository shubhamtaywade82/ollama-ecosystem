I think your repository is already solving the **wrong problem correctly**.

From the repository description:

> *"An agent-first Ruby client for Ollama..."* ([GitHub][1])

That sounds good, but if your goal is **the Ruby SDK every AI developer reaches for**, then "agent-first" is too narrow.

People don't wake up wanting an **agent library**.

They want an **Ollama SDK**.

Your SDK should be useful whether someone is building:

* a Rails AI feature
* a CLI
* a chatbot
* an AI agent
* an autonomous coding system
* a workflow engine
* embeddings
* RAG
* structured outputs
* MCP servers
* evaluation pipelines

Agents are **one layer above** the client.

---

# What I think is missing

## 1. You're selling features instead of developer experience

When I compare it mentally against libraries developers love:

* Faraday
* HTTParty
* Octokit
* Stripe
* OpenAI Ruby SDK

They all feel like Ruby.

Your client still feels like

> "wrapper around Ollama REST API"

instead of

> "Ruby-native AI SDK"

That is a huge difference.

---

## 2. Missing Rails-first experience

This is probably the biggest weakness.

Imagine if installation looked like

```ruby
bundle add ollama-client

rails g ollama:install
```

Creates

```
config/ollama.yml

app/ai

app/prompts

app/tools

app/agents
```

Instant productivity.

---

## 3. No opinionated architecture

Developers love batteries included.

Today they ask

> Where do prompts live?

Where do tools live?

How do I structure memories?

How do I stream?

How do I retry?

How do I cache?

Your SDK should answer those questions.

---

## 4. Prompt system

This should be world class.

Imagine

```ruby
class ExplainCode < Ollama::Prompt
  input :code

  system <<~PROMPT
  You are...
  PROMPT

  user do
    code
  end
end
```

instead of

```ruby
client.chat(...)
```

---

## 5. Tool DSL

This is where most Ruby SDKs fail.

Imagine

```ruby
class WeatherTool < Ollama::Tool
  description "Current weather"

  input do
    string :city
  end

  output do
    number :temperature
  end

  def call(city:)
  end
end
```

Not hashes.

Not JSON.

Ruby.

Ollama supports structured tool calling, so the SDK should expose it naturally. ([GitHub][2])

---

## 6. Structured Outputs

One of Ollama's biggest recent features.

Instead of

```ruby
format: schema
```

Developers should write

```ruby
class TradeSignal
  include Ollama::Schema

  string :direction
  number :confidence
  number :stop_loss
end
```

Then

```ruby
client.generate(
  schema: TradeSignal
)
```

---

## 7. Ruby Objects Everywhere

No hashes.

No JSON.

Everything becomes objects.

Example

```ruby
response.message.content

response.model

response.duration

response.tokens.input

response.tokens.output
```

instead of

```ruby
response["message"]["content"]
```

---

## 8. Streaming API

Should feel like Ruby IO.

```ruby
client.stream do |chunk|

end
```

or

```ruby
client.chat.each do |token|

end
```

---

## 9. Middleware

Faraday became successful because middleware existed.

Imagine

```ruby
client.use Logger

client.use Retry

client.use Cache

client.use Metrics

client.use RateLimiter

client.use Tracing
```

---

## 10. Plugin ecosystem

Instead of

```
ollama-client
```

Imagine

```
ollama-client

ollama-client-rails

ollama-client-rag

ollama-client-pgvector

ollama-client-redis

ollama-client-langfuse

ollama-client-opentelemetry

ollama-client-mcp

ollama-client-activejob

ollama-client-sidekiq
```

Tiny gems.

Huge ecosystem.

---

## 11. ActiveModel integration

Huge opportunity.

```ruby
class ArticleSummary
  include ActiveModel::Model

  attribute :summary

  ai_generated
end
```

---

## 12. ActiveRecord integration

```ruby
class Product < ApplicationRecord

  ai do

    summary

    embedding

    keywords

  end

end
```

This alone would attract Rails developers.

---

## 13. RAG

Today everyone rebuilds RAG.

Instead

```ruby
knowledge = Ollama::Knowledge.new

knowledge.add_pdf

knowledge.add_directory

knowledge.add_github

knowledge.ask(...)
```

---

## 14. Evaluation Framework

Huge missing ecosystem.

```ruby
suite = Ollama::Evaluation.new

suite.add ...

suite.run
```

---

## 15. Benchmarks

```ruby
client.benchmark do

end
```

Measure

* latency
* tokens/sec
* memory
* GPU utilization
* cost
* throughput

---

## 16. Multi-provider abstraction

You already have this in your agent project.

Move it lower.

```ruby
provider :ollama

provider :vllm

provider :lmstudio

provider :llamacpp

provider :openai

provider :anthropic
```

One interface.

---

## 17. DevTools

Developers love diagnostics.

Imagine

```
OLLAMA_DEBUG=1
```

prints

```
Prompt

Messages

Tools

Schema

Latency

Retries

Streaming

Raw Response

Token Usage
```

---

## 18. Generator ecosystem

```
rails g ollama:tool

rails g ollama:prompt

rails g ollama:agent

rails g ollama:schema

rails g ollama:workflow
```

---

## 19. Observability

Built in.

```
OpenTelemetry

Prometheus

StatsD

Honeycomb

Langfuse

Phoenix

Arize

Helicone
```

No manual integration.

---

## 20. "Rails way"

This is probably the biggest missed opportunity.

Right now the project feels inspired by Python AI frameworks.

It should instead feel inspired by:

* Ruby on Rails
* Faraday
* Active Record
* Sidekiq

A Ruby developer should never have to think about JSON payloads unless they explicitly want raw access.

## If I were designing `ollama-client` from scratch

I would split it into five layers:

```
Layer 1
Transport
------------
HTTP
Streaming
Retries
Middleware
Authentication

↓

Layer 2
Core SDK
------------
Chat
Generate
Embeddings
Vision
Structured Outputs
Tools
Models
Pull
Push
Async

↓

Layer 3
Ruby Abstractions
------------
Prompt DSL
Schema DSL
Tool DSL
Workflow DSL
Streaming Enumerators
Typed Responses

↓

Layer 4
Rails Integration
------------
Generators
Configuration
Background Jobs
Caching
Instrumentation
ActiveRecord
ActionCable

↓

Layer 5
Ecosystem
------------
RAG
Memory
MCP
Evaluations
Tracing
Vector Stores
Provider Adapters
```

## The strategic issue

Your current positioning is **too close to your `ollama_agent` project**. ([BestGems][3])

I would make a much sharper separation:

* **`ollama-client`** → The definitive Ruby SDK for Ollama. Focus: API coverage, Ruby ergonomics, Rails integration, extensibility.
* **`ollama_agent`** → Autonomous agent framework built on top of `ollama-client`. Focus: planning, memory, orchestration, permissions, workflows.

If `ollama-client` becomes the dependency that every Ruby AI project uses—even those that never build agents—then `ollama_agent` naturally becomes the advanced layer for developers who need autonomous behavior. That separation gives both projects a clear identity and significantly increases the chance that `ollama-client` becomes the default choice in the Ruby ecosystem.

[1]: https://github.com/shubhamtaywade82/ollama-client?utm_source=chatgpt.com "shubhamtaywade82/ollama-client"
[2]: https://github.com/ollama/ollama/blob/main/docs/api.md?utm_source=chatgpt.com "ollama/docs/api.md at main"
[3]: https://bestgems.org/gems/ollama_agent?utm_source=chatgpt.com "ollama_agent"


Now I have a clear picture of both the feedback doc and the actual repo. Let me give you an honest, direct assessment.

---

## The Real Gap: Identity Crisis

The repo and the feedback doc are talking past each other. The feedback doc says "you're too narrow." But looking at the actual README, your problem is the **opposite** — you're already trying to be everything, but you're not *excellent* at any one thing yet.

Here's what I actually see when I read your README as a developer discovering this gem for the first time:

---

## 1. Your positioning headline is doing real damage

> "A production-safe Ollama client for Rails & agent systems."

That's two audiences in one sentence. Rails developers and agent builders have different mental models. Pick one to lead with. **"Production-safe Ollama client for Ruby"** is cleaner and broader. Rails can be a subsection.

---

## 2. The failure table is your best feature — lead with it harder

This table:

| What goes wrong | What other gems do | What ollama-client does |
|---|---|---|
| Model isn't downloaded | Raise error | Auto-pull → retry |

...is genuinely great positioning and probably the strongest thing in the README. A developer comparing gems will immediately see value. But it's buried. It should be the **first thing** after installation, not the third section.

---

## 3. The response object is already good but you're not showing it off

```ruby
response.message.content
response.message.role
response.done?
response.total_duration
```

You already have typed responses. The feedback doc says this is missing — but it's not. You just don't *market* it. Add a comparison block somewhere:

```ruby
# Other gems
response["message"]["content"]

# ollama-client
response.message.content
```

One line. Huge difference in perception.

---

## 4. The critique about Rails generators is right, but it's a Phase 2 problem

Don't let "what we're not" distract from "what we are." Right now your gem needs to be **the most reliable, best-documented Ollama client in Ruby**. Generators come after adoption. Premature Rails integration is how you end up with a gem no one can use without Rails.

The 5-layer architecture in the feedback doc is sound, but that's a **6-month roadmap**, not today's gap.

---

## 5. What's actually missing that would win developers today

These are the concrete gaps I see after reading the actual repo:

**Missing: Prompt DSL** — This one is actually worth doing now. Even a simple version:

```ruby
class SummarizePrompt < Ollama::Prompt
  system "You are a summarizer"
  user { |text| text }
end

client.chat(SummarizePrompt.call(article_body))
```

This is a 150-line addition that makes the gem feel *Ruby* instead of *wrapper*.

**Missing: Tool DSL** — Your current tool calling requires raw hashes. That's the Java way, not the Ruby way. A `Ollama::Tool` base class with a simple DSL would be a genuine differentiator.

**Missing: `Ollama.configure` global** — Stripe and OpenAI both do this. Developers want to set the model once in an initializer, not pass it everywhere.

```ruby
# config/initializers/ollama.rb
Ollama.configure do |c|
  c.default_model = "qwen2.5-coder:7b"
  c.base_url = ENV["OLLAMA_URL"]
end
```

**Missing: Test helpers** — The mock transport exists but there's no `Ollama::Testing` module developers can `include` in their specs. This is the gap that kills adoption in Rails projects, because people can't test their AI features without a live server.

```ruby
# spec/rails_helper.rb
include Ollama::Testing
stub_ollama_chat(content: "mocked response")
```

**Missing: `README` examples that look like real Rails code** — All your examples use bare `client = Ollama::Client.new`. Show what it looks like in a Rails controller, a background job, a service object.

---

## 6. The `devagent_proper.rb` file at the root is a problem

That file sitting at the root of the repo says "this is a personal project" to any developer who sees it. Same with `test_tool.rb`, `print_capabilities.rb`, `market.jpg`. Clean those up before you promote this anywhere. First impressions matter enormously for gem adoption.

---

## Priority order if I were you

1. **Clean root directory** — 30 minutes, massive perception improvement
2. **Add `Ollama.configure` global** — 1 day, unlocks Rails usage patterns
3. **Add `Ollama::Testing` test helpers** — 2 days, removes the biggest adoption blocker
4. **Rewrite README** — lead with the failure table, add Rails examples, add the "other gems vs this gem" object syntax comparison
5. **Prompt DSL** — 3-4 days, the single biggest "feels like Ruby" improvement
6. **Tool DSL** — 1 week, the biggest gap versus Python AI libraries
7. **Rails generator** — after you have 50 stars, not before

The feedback doc has good long-term vision but don't chase all 20 points at once. You'll end up with a shallow version of everything. Go deep on the foundation first.@Thinking

Your revised diagnosis is closer than the original feedback doc: the repo is **not** suffering from “too narrow” positioning alone; it is suffering from **mixed positioning plus uneven polish**. The README currently leads with “A production-safe Ollama client for Rails & agent systems,” then immediately widens into “not a chatbot UI,” “not a 1:1 API wrapper,” “all 12 Ollama API endpoints,” and a long list of guarantees. That is a lot of identity in one breath. ([GitHub][1])

What you called out correctly is that the README already contains real strength, but it is not being staged in the best order. The failure table is strong because it translates abstract reliability into concrete developer pain points: model missing, server down, broken JSON, timeout, schema violation. The typed response examples are also already there: `response.message.content`, `response.message.role`, `response.done?`, `response.total_duration`. So the problem is not “missing capability”; it is **weak narrative hierarchy**. ([GitHub][1])

You are also right that the repo has visible clutter at the root: `devagent_proper.rb`, `market.jpg`, `print_capabilities.rb`, and `test_tool.rb` are sitting beside the gemspec and README. That is not a cosmetic nit; it signals “internal experiment” instead of “default production dependency.” ([GitHub][1])

Where I would tighten your assessment: the repo is already beyond a raw wrapper. It includes a raw endpoint escape hatch, a transport adapter boundary, mock transport for deterministic tests, a CLI, and an OpenAI-compatible facade. That means the real gap is not “missing architecture” in the abstract; it is **missing a crisp default path for adoption**. Inference: the project already has enough surface area, but the onboarding story is not yet forcing a single, obvious use case. ([GitHub][1])

So the priority stack should be:

1. **Remove root clutter** and make the repo look intentional. ([GitHub][1])
2. **Reorder the README** so the failure table and typed response examples come first. ([GitHub][1])
3. **Pick one primary audience on the first line** and push Rails, agents, CLI, and compatibility sections below that. ([GitHub][1])
4. **Add Ruby-native ergonomics next** only if they reinforce adoption, not because they sound ambitious.

Net: your takeaway is right. The repo does **not** need more scattered features first. It needs a cleaner identity, a cleaner root, and a sharper onboarding story.

[1]: https://github.com/shubhamtaywade82/ollama-client "GitHub - shubhamtaywade82/ollama-client · GitHub"

Based on the current state of **`ollama-client`**, I would split the work into **three phases**.

* **Phase 1 → Become the best Ollama Ruby SDK**
* **Phase 2 → Become the best AI SDK for Ruby**
* **Phase 3 → Become the AI foundation for Rails**

Don't jump to Phase 3 before Phase 1 is complete.

---

# Phase 1 — Make it the Best Ollama Client

## 1. Repository Cleanup

## Current problem

The repository root should look like a professional Ruby gem.

Bad

```text
devagent_proper.rb
market.jpg
test_tool.rb
print_capabilities.rb
random experiments
```

Good

```text
.
├── lib/
├── spec/
├── examples/
├── docs/
├── benchmark/
├── scripts/
├── README.md
├── CHANGELOG.md
├── LICENSE
├── CONTRIBUTING.md
├── SECURITY.md
├── CODE_OF_CONDUCT.md
├── ollama-client.gemspec
```

Move

```text
devagent_proper.rb
```

↓

```text
examples/dev_agent.rb
```

Move

```text
test_tool.rb
```

↓

```text
examples/tools/basic_tool.rb
```

Move

```text
market.jpg
```

↓

```text
docs/images/
```

---

## 2. Better Configuration API

Instead of

```ruby
client = Ollama::Client.new(
  host: "http://localhost:11434",
  model: "qwen3:8b"
)
```

Allow

```ruby
Ollama.configure do |config|
  config.host = "http://localhost:11434"
  config.default_model = "qwen3:8b"
  config.timeout = 120
  config.auto_pull = true
  config.retry_attempts = 3
  config.debug = false
end
```

Then

```ruby
client = Ollama.client
```

or

```ruby
Ollama.chat(
  messages: [...]
)
```

---

Configuration class

```ruby
module Ollama
  class Configuration
    attr_accessor \
      :host,
      :default_model,
      :timeout,
      :retry_attempts,
      :auto_pull,
      :debug
  end
end
```

---

Module

```ruby
module Ollama
  class << self

    attr_accessor :configuration

    def configure
      self.configuration ||= Configuration.new
      yield(configuration)
    end

    def client
      Client.new(configuration)
    end

  end
end
```

---

## 3. Beautiful Typed Responses

Instead of

```ruby
response["message"]["content"]
```

Always

```ruby
response.message.content

response.message.role

response.model

response.done?

response.metrics.total_duration

response.metrics.load_duration

response.metrics.eval_duration

response.metrics.prompt_tokens

response.metrics.completion_tokens
```

Even better

```ruby
response.success?

response.failure?

response.stream?

response.structured?
```

---

## 4. Prompt DSL

Current

```ruby
client.chat(
  messages: [
    {
      role: "system",
      content: "You are..."
    }
  ]
)
```

Desired

```ruby
class CodeReviewPrompt < Ollama::Prompt

  system <<~PROMPT
    You are a senior Ruby engineer.
  PROMPT

  user do |code|
    code
  end

end
```

Usage

```ruby
client.chat(
  CodeReviewPrompt.call(file)
)
```

Even better

```ruby
client.chat(
  prompt: CodeReviewPrompt,
  input: file
)
```

---

Implementation

```ruby
class Ollama::Prompt

  class << self

    def system(text)

    end

    def user(&block)

    end

    def call(input)

    end

  end

end
```

---

## 5. Tool DSL

Current

```ruby
tools = [
  {
    type: "function",
    function: {
      name: "...",
      parameters: ...
    }
  }
]
```

Ruby developers hate this.

Desired

```ruby
class WeatherTool < Ollama::Tool

  description "Weather"

  input do

    string :city

  end

  output do

    number :temperature

    string :condition

  end

  def call(city:)

  end

end
```

Then

```ruby
client.chat(
  tools: [
    WeatherTool
  ]
)
```

---

## 6. Schema DSL

Current

```ruby
schema = {
  type: "object"
}
```

Desired

```ruby
class TradeSignal < Ollama::Schema

  string :direction

  float :entry

  float :sl

  float :target

end
```

Then

```ruby
client.generate(
  schema: TradeSignal
)
```

---

Generated JSON Schema

```json
{
  "type":"object",
  "properties":{
    "direction":{
      "type":"string"
    }
  }
}
```

Automatically.

---

## 7. Streaming Enumerator

Instead of callback only

```ruby
client.stream do |chunk|

end
```

Support

```ruby
client.chat(...).each do |token|

end
```

or

```ruby
response = client.stream(...)

response.each do |token|

end
```

Ruby developers expect Enumerators.

---

## 8. Middleware

```ruby
client.use LoggerMiddleware

client.use RetryMiddleware

client.use CacheMiddleware

client.use MetricsMiddleware

client.use TracingMiddleware
```

Like Faraday.

---

## 9. Logging

```ruby
client.logger = Logger.new(STDOUT)
```

Output

```text
POST /api/chat

Model:
qwen3:8b

Duration:
1.25s

Prompt tokens:
512

Completion tokens:
120
```

---

## 10. Better Errors

Instead of

```ruby
RuntimeError
```

Provide

```ruby
Ollama::ConnectionError

Ollama::TimeoutError

Ollama::ModelNotFound

Ollama::SchemaError

Ollama::AuthenticationError

Ollama::ToolError

Ollama::RateLimitError
```

---

# Phase 2 — AI SDK

---

## Workflow DSL

```ruby
class CodeWorkflow < Ollama::Workflow

  step :review

  step :refactor

  step :test

end
```

---

Memory

```ruby
memory = Ollama::Memory.new

memory.add(...)

memory.search(...)
```

---

Conversation

```ruby
chat = Ollama::Conversation.new

chat.ask(...)

chat.ask(...)

chat.ask(...)
```

---

Embeddings

```ruby
collection = Ollama::Embeddings.new

collection.add(...)

collection.search(...)
```

---

RAG

```ruby
knowledge = Ollama::Knowledge.new

knowledge.add_directory("docs")

knowledge.add_pdf("manual.pdf")

knowledge.ask(question)
```

---

Evaluator

```ruby
suite = Ollama::Evaluation.new

suite.add_case(...)

suite.run
```

---

Benchmarks

```ruby
benchmark = Ollama::Benchmark.run do

  client.chat(...)

end
```

Result

```text
Latency

TPS

Tokens

Memory

GPU
```

---

# Phase 3 — Rails

---

Generator

```bash
rails generate ollama:install
```

Creates

```text
config/ollama.yml

app/prompts

app/tools

app/workflows

app/schemas

app/ai
```

---

Initializer

```ruby
Ollama.configure do |config|

  config.default_model = "qwen3"

end
```

---

Prompt Generator

```bash
rails generate ollama:prompt Summarizer
```

Creates

```ruby
class SummarizerPrompt < Ollama::Prompt

end
```

---

Tool Generator

```bash
rails generate ollama:tool Weather
```

Creates

```ruby
class WeatherTool < Ollama::Tool

end
```

---

Schema Generator

```bash
rails generate ollama:schema TradeSignal
```

Creates

```ruby
class TradeSignal < Ollama::Schema

end
```

---

Background Jobs

```ruby
SummarizeJob.perform_later(document)
```

---

ActionCable Streaming

```ruby
client.stream do |chunk|

  ActionCable.server.broadcast(
    "chat",
    chunk.text
  )

end
```

---

Caching

```ruby
client.chat(
  prompt,
  cache: true
)
```

Uses `Rails.cache`.

---

Instrumentation

```ruby
ActiveSupport::Notifications.subscribe("ollama.chat") do |event|

end
```

---

# Testing Support

One area I would prioritize much higher than Rails generators is testing.

```ruby
RSpec.describe Summarizer do
  include Ollama::Testing

  stub_ollama_chat(
    content: "Hello World"
  )

  it "summarizes" do
    expect(service.call).to eq("Hello World")
  end
end
```

Support helpers such as:

```ruby
stub_ollama_chat(content: "...")
stub_ollama_generate(content: "...")
stub_ollama_embeddings(vectors: [...])
stub_ollama_error(:timeout)
stub_ollama_stream(["Hel", "lo", " World"])
```

This removes the need for a running Ollama instance in CI and is a major adoption driver for Rails and Ruby projects.

---

# Documentation Improvements

The documentation should be treated as part of the API.

```
README.md
docs/
├── getting-started.md
├── installation.md
├── configuration.md
├── chat.md
├── generate.md
├── embeddings.md
├── structured-output.md
├── tools.md
├── streaming.md
├── testing.md
├── rails.md
├── middleware.md
├── troubleshooting.md
└── migration.md
```

Also include an `examples/` directory with complete, runnable applications:

```
examples/
├── basic_chat.rb
├── streaming.rb
├── vision.rb
├── structured_output.rb
├── tool_calling.rb
├── rails_service.rb
├── sidekiq_worker.rb
├── sinatra_app.rb
├── cli_chatbot.rb
└── coding_agent/
```

---

## Suggested 6-Month Roadmap

| Priority | Feature                                                  | Impact    | Effort |
| -------- | -------------------------------------------------------- | --------- | ------ |
| P0       | Repository cleanup & README redesign                     | Very High | Low    |
| P0       | Global configuration (`Ollama.configure`)                | Very High | Low    |
| P0       | Comprehensive testing helpers                            | Very High | Medium |
| P0       | Improve typed responses & error hierarchy                | Very High | Medium |
| P1       | Prompt DSL                                               | High      | Medium |
| P1       | Tool DSL                                                 | High      | Medium |
| P1       | Schema DSL                                               | High      | Medium |
| P1       | Enumerator-based streaming                               | High      | Medium |
| P1       | Middleware architecture                                  | High      | Medium |
| P2       | Workflow & Conversation APIs                             | Medium    | High   |
| P2       | RAG, Memory, Evaluation, Benchmarking                    | Medium    | High   |
| P3       | Rails generators, ActionCable, ActiveSupport integration | Medium    | Medium |

This roadmap focuses first on making `ollama-client` the **most ergonomic, reliable, and Ruby-idiomatic Ollama SDK**, then expands it into a broader AI SDK, and finally adds Rails-specific conveniences once the core library is mature.


Your README is **not weak on features**. It is weak on **order, identity, and adoption flow**. The file already includes a strong production-safety pitch, a failure table, typed response examples, configuration, tool calling, structured output, streaming, embeddings, model management, testing, CLI, and an OpenAI-compatible facade. That is enough substance; the problem is that the best parts are not leading.

## What is actually wrong

## 1. The headline is too broad

“Rails & agent systems” is two products in one sentence. That muddies the first impression. A developer should instantly know whether this is the default Ruby Ollama client or an agent framework. Right now it tries to be both.

## 2. The failure table is the real hook, but it is not the first thing that should hit

That table is the strongest conversion asset in the README because it shows practical production value, not marketing. It should be the first major section after installation, not buried after the intro.

## 3. Typed responses are already good, but the README does not exploit them hard enough

The docs already show object-style access like `response.message.content`, `response.done?`, and `response.total_duration`. That is a major differentiator. It should be contrasted directly against hash digging to make the Ruby ergonomics obvious in one glance.

## 4. The repo looks like a project, not a product

Anything sitting at the root that is clearly experimental needs to move out of the top-level path. A gem’s root directory is part of the sales pitch. If the root looks messy, trust drops before a single line of code is used.

## 5. Testing support is a major adoption blocker

The README mentions a mock transport, which is good. But the real gap is a first-class test helper layer that makes specs trivial in Rails and non-Rails apps. If testing feels painful, people will skip the gem.

# What to do first

## P0 — Fix repo presentation

Move experimental files out of the root, add a clean `examples/` folder, and make the gem look intentional.

## P0 — Rewrite README hierarchy

Lead with:

1. production-safe pitch,
2. failure table,
3. typed response example,
4. configuration,
5. minimal install/quick start.

## P0 — Add test helpers

Make it easy to stub chat, generate, embeddings, errors, and streaming.

## P1 — Add Ruby-native DSLs

Prompt DSL, Tool DSL, Schema DSL. These are the features that make the gem feel Ruby-native instead of just API-shaped.

## P2 — Add Rails sugar

Only after the core SDK is excellent: generators, initializers, jobs, ActionCable, ActiveSupport instrumentation.

# Bottom line

The repo does **not** need more ambition right now. It needs sharper positioning, a cleaner root, stronger onboarding, and a first-class test story. The README already has the raw material; it just needs discipline.

I can turn this into a **prioritized implementation checklist with exact file-by-file changes** next.


Yes — give me the exact checklist. File by file, change by change. Skip the rationale, I already have it. Just tell me what to do and in what order.

---

Here it is. Organized by priority tier, then by file. Each item is a concrete action, not a direction.

---

## P0-A — Repo root cleanup

**Delete from root:**
```
devagent_proper.rb
print_capabilities.rb
test_tool.rb
market.jpg
schema.json
```

**Create `examples/` with these files (move/adapt from root or create fresh):**
```
examples/basic_chat.rb
examples/structured_output.rb
examples/tool_calling.rb
examples/streaming.rb
examples/embeddings.rb
examples/thinking_mode.rb
examples/cloud_multi_key.rb
```

Each example file: 20–40 lines, standalone, runnable with `ruby examples/basic_chat.rb`. No framework dependency.

---

## P0-B — README rewrite

**Section order (exact):**

```
1.  Title + badges
2.  One-line pitch (single audience)
3.  "Why this gem" → failure table  ← FIRST major section
4.  Typed response contrast block   ← SECOND major section
5.  Installation
6.  Configuration (global + per-client)
7.  Quick Start (3 lines, links to sections below)
8.  Chat
9.  Generate
10. Streaming
11. Embeddings
12. Model Management
13. Runtime Options
14. Testing
15. Failure Reference (full table)
16. CLI
17. Extensions (OpenAI facade, raw escape hatch)
18. Stability Contract
19. Contributing
20. License
```

**Specific copy changes:**

Headline: change from
```
A production-safe Ollama client for Rails & agent systems.
```
to
```
The production-safe Ruby client for Ollama.
```

Sub-line: change from
```
Not a chatbot UI. Not a 1:1 API wrapper.
A failure-aware, contract-driven client that covers all 12 Ollama API endpoints with production guarantees.
Correctness. Determinism. Failure-aware design. Nothing else.
```

to
```
Drop it into a Rails app, a CLI, a background job, or an agent system.
All 12 Ollama endpoints. Production failure handling built in. Typed Ruby objects throughout.
```

Add this contrast block immediately after the failure table, before Installation:

```markdown
## Ruby objects, not hash digging

Other gems:
```ruby
response["message"]["content"]
response["message"]["role"]
response["done"]
```

`ollama-client`:
```ruby
response.message.content
response.message.role
response.done?
response.total_duration
response.done_reason
```
```

---

## P0-C — Test helpers

**Create `lib/ollama/testing.rb`:**

```ruby
module Ollama
  module Testing
    def self.included(base)
      base.extend(ClassMethods)
    end

    module ClassMethods
      # no-op hook for future class-level setup
    end

    # Stub a successful chat response
    def stub_ollama_chat(content:, role: "assistant", model: nil)
      body = {
        "model"   => model || "llama3.2:3b",
        "message" => { "role" => role, "content" => content },
        "done"    => true,
        "done_reason" => "stop",
        "total_duration" => 0
      }.to_json

      _ollama_enqueue(body)
    end

    # Stub a generate response (returns string or hash if schema given)
    def stub_ollama_generate(response:)
      body = {
        "response" => response.is_a?(Hash) ? response.to_json : response,
        "done"     => true
      }.to_json

      _ollama_enqueue(body)
    end

    # Stub an embeddings response
    def stub_ollama_embeddings(vectors:)
      body = { "embedding" => Array(vectors).first, "embeddings" => vectors }.to_json
      _ollama_enqueue(body)
    end

    # Stub a tool_calls response
    def stub_ollama_tool_call(name:, arguments: {})
      body = {
        "message" => {
          "role"       => "assistant",
          "content"    => "",
          "tool_calls" => [{ "function" => { "name" => name, "arguments" => arguments } }]
        },
        "done" => true
      }.to_json

      _ollama_enqueue(body)
    end

    # Stub a typed error
    def stub_ollama_error(error_class, message: "stubbed error")
      raise error_class, message
    end

    # Build a mock client — use this instead of Ollama::Client.new in tests
    def ollama_mock_client
      config = Ollama::Config.new
      config.transport_adapter = :mock
      @_ollama_mock_client = Ollama::Client.new(config: config)
    end

    private

    def _ollama_enqueue(body)
      raise "Call ollama_mock_client first" unless @_ollama_mock_client
      transport = @_ollama_mock_client.instance_variable_get(:@transport)
      transport.enqueue(status: 200, body: body)
    end
  end
end
```

**Add to `lib/ollama_client.rb`** (require only when explicitly loaded):
```ruby
# Do NOT auto-require. Users load this in spec_helper.rb.
# require "ollama/testing"
```

**Add Testing section to README** (slot 14 in the order above):

````markdown
## Testing

`ollama-client` ships with test helpers so you never need a live Ollama server in CI.

### RSpec setup

```ruby
### spec/spec_helper.rb or spec/rails_helper.rb
require "ollama/testing"

RSpec.configure do |config|
  config.include Ollama::Testing
end
```

### Usage

```ruby
RSpec.describe MyService do
  before { @client = ollama_mock_client }

  it "summarizes an article" do
    stub_ollama_chat(content: "This article is about Ruby.")
    result = MyService.new(client: @client).summarize("...article text...")
    expect(result).to eq("This article is about Ruby.")
  end

  it "calls the weather tool" do
    stub_ollama_tool_call(name: "get_weather", arguments: { "city" => "London" })
    result = MyService.new(client: @client).weather_response("What's the weather in London?")
    expect(result.tool_name).to eq("get_weather")
  end

  it "handles embeddings" do
    stub_ollama_embeddings(vectors: [[0.1, 0.2, 0.3]])
    vec = MyService.new(client: @client).embed("hello")
    expect(vec.length).to eq(3)
  end
end
```

Mock transport is built in. No VCR cassettes. No webmock setup. No live server.
````

---

## P1-A — Prompt DSL

**Create `lib/ollama/prompt.rb`:**

```ruby
module Ollama
  class Prompt
    class << self
      def system(text = nil, &block)
        @system_template = block || -> { text }
      end

      def user(&block)
        @user_template = block
      end

      def build(...)
        new(...).to_messages
      end
      alias call build

      def system_template = @system_template
      def user_template   = @user_template
    end

    def initialize(**inputs)
      @inputs = inputs
    end

    def to_messages
      messages = []

      if (st = self.class.system_template)
        messages << { role: "system", content: instance_exec(&st) }
      end

      if (ut = self.class.user_template)
        messages << { role: "user", content: instance_exec(**@inputs, &ut) }
      end

      messages
    end

    private

    def method_missing(name, ...)
      @inputs.fetch(name) { super }
    end

    def respond_to_missing?(name, include_private = false)
      @inputs.key?(name) || super
    end
  end
end
```

**Usage (add to README under a "Prompt DSL" sub-section in the Chat section):**

```ruby
class ExplainCode < Ollama::Prompt
  system "You are a senior Ruby engineer. Be concise."

  user do |code:|
    "Explain this code:\n\n#{code}"
  end
end

response = client.chat(messages: ExplainCode.build(code: "def foo = 42"))
response.message.content  # => "This defines a method foo that returns 42."
```

---

## P1-B — Tool DSL

**Create `lib/ollama/tool.rb`:**

```ruby
module Ollama
  class Tool
    class << self
      def description(text = nil)
        @description = text if text
        @description
      end

      def input(&block)
        @input_schema = SchemaBuilder.build(&block)
      end

      def input_schema = @input_schema || { type: "object", properties: {}, required: [] }

      def to_h
        {
          type: "function",
          function: {
            name:        tool_name,
            description: description,
            parameters:  input_schema
          }
        }
      end

      def tool_name
        name.split("::").last
            .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
            .gsub(/([a-z\d])([A-Z])/, '\1_\2')
            .downcase
            .delete_suffix("_tool")
      end
    end

    def call(**args)
      raise NotImplementedError, "#{self.class}#call must be implemented"
    end
  end

  module SchemaBuilder
    def self.build(&block)
      builder = Builder.new
      builder.instance_eval(&block)
      builder.to_schema
    end

    class Builder
      def initialize
        @properties = {}
        @required   = []
      end

      def string(name, description: nil, required: true)
        @properties[name] = { type: "string" }.tap { |h| h[:description] = description if description }
        @required << name.to_s if required
      end

      def number(name, description: nil, required: false)
        @properties[name] = { type: "number" }.tap { |h| h[:description] = description if description }
        @required << name.to_s if required
      end

      def boolean(name, description: nil, required: false)
        @properties[name] = { type: "boolean" }.tap { |h| h[:description] = description if description }
        @required << name.to_s if required
      end

      def to_schema
        { type: "object", properties: @properties, required: @required }
      end
    end
  end
end
```

**Usage (add to README under "Tool DSL" sub-section):**

```ruby
class WeatherTool < Ollama::Tool
  description "Get current weather for a city"

  input do
    string :city, description: "City name", required: true
  end

  def call(city:)
    # your weather API call
    { temperature: 22, unit: "celsius", city: city }
  end
end

# Pass to client
response = client.chat(
  messages: [{ role: "user", content: "Weather in London?" }],
  tools:    [WeatherTool.to_h]
)

# Execute the tool call
tool_call = response.message.tool_calls.first
result = WeatherTool.new.call(**tool_call.arguments.transform_keys(&:to_sym))
```

---

## P1-C — Schema DSL

**Create `lib/ollama/schema.rb`:**

```ruby
module Ollama
  module Schema
    def self.included(base)
      base.extend(ClassMethods)
      base.instance_variable_set(:@_properties, {})
      base.instance_variable_set(:@_required, [])
    end

    module ClassMethods
      def string(name, required: true)
        @_properties[name] = { type: "string" }
        @_required << name.to_s if required
      end

      def number(name, required: false)
        @_properties[name] = { type: "number" }
        @_required << name.to_s if required
      end

      def boolean(name, required: false)
        @_properties[name] = { type: "boolean" }
        @_required << name.to_s if required
      end

      def array(name, items:, required: false)
        @_properties[name] = { type: "array", items: { type: items.to_s } }
        @_required << name.to_s if required
      end

      def to_schema
        { type: "object", properties: @_properties, required: @_required }
      end
    end

    def initialize(attrs = {})
      attrs.each { |k, v| instance_variable_set(:"@#{k}", v) }
    end

    def self.from_hash(klass, hash)
      klass.new(hash)
    end
  end
end
```

**Usage (add to README under "Structured Output" or new "Schema DSL" sub-section):**

```ruby
class TradeSignal
  include Ollama::Schema

  string  :direction   # "BUY" | "SELL" | "HOLD"
  number  :confidence
  number  :stop_loss
  boolean :urgent
end

result = client.generate(
  prompt: "Analyze BTC/USDT: strong uptrend, volume spike.",
  schema: TradeSignal.to_schema
)

signal = TradeSignal.new(result)
signal.direction   # => "BUY"
signal.confidence  # => 0.87
```

---

## P2 — Rails integration (do not start until P0 and P1 are done)

Files to create when ready:

```
lib/ollama/railtie.rb
lib/generators/ollama/install/install_generator.rb
lib/generators/ollama/install/templates/ollama.yml
lib/generators/ollama/prompt/prompt_generator.rb
lib/generators/ollama/tool/tool_generator.rb
lib/generators/ollama/schema/schema_generator.rb
```

Railtie responsibilities:
- Auto-load `config/ollama.yml` into `Ollama::Config`
- Register `ActiveSupport::Notifications` hook on every request
- Add `log_subscriber` for `OLLAMA_DEBUG=1`

Generator responsibilities:
- `rails g ollama:install` → creates `config/ollama.yml`, `app/ai/`, `app/prompts/`, `app/tools/`
- `rails g ollama:prompt SummarizeArticle` → stubs a `Ollama::Prompt` subclass
- `rails g ollama:tool Weather` → stubs a `Ollama::Tool` subclass
- `rails g ollama:schema TradeSignal` → stubs a `Ollama::Schema` class

**Do not ship P2 until:**
- Test helpers are live and documented
- Prompt DSL is live and documented
- Tool DSL is live and documented
- Schema DSL is live and documented

---

## Commit order

```
1. chore: remove root experiment files, add examples/
2. docs: rewrite README hierarchy and copy
3. feat: add Ollama::Testing test helpers
4. feat: add Ollama::Prompt DSL
5. feat: add Ollama::Tool DSL
6. feat: add Ollama::Schema DSL
7. feat: add Railtie and Rails generators  ← P2, separate PR
```

Each commit is a standalone PR. Ship and document before moving to the next.

This is a solid roadmap, but if your goal is **"make `ollama-client` the Faraday/Octokit/Stripe SDK of local AI for Ruby"**, I would change several things before writing a single line of code.

Some of these proposals would actually hurt the long-term architecture.

---

## Overall Score

| Area                       | Rating |
| -------------------------- | ------ |
| Vision                     | 9.8/10 |
| Priorities                 | 9.5/10 |
| Ruby API Design            | 8.5/10 |
| Extensibility              | 7/10   |
| Rails Integration          | 9/10   |
| Long-term SDK Architecture | 7.5/10 |

---

## 1. ❌ Don't create a Prompt DSL first

This is where almost every AI framework goes wrong.

Your proposed API:

```ruby
class ExplainCode < Ollama::Prompt
  system "..."

  user do |code:|
    ...
  end
end
```

looks nice...

until people need

* few-shot prompts
* images
* audio
* templates
* variables
* conditional prompts
* tool context
* memory injection
* RAG injection

Now your simple DSL becomes a programming language.

Instead...

Create a **Prompt Builder**.

```ruby
prompt = Ollama::Prompt.new

prompt.system("You are...")

prompt.user(code)

prompt.assistant(previous)

prompt.image(file)

prompt.tool(result)
```

or

```ruby
prompt = Ollama.prompt do

  system "..."

  user code

end
```

No inheritance.

No subclasses.

No DSL explosion.

**Priority: P2 instead of P1.**

---

## 2. ❌ Tool DSL should NOT build JSON manually

Instead

```ruby
class Weather < Ollama::Tool

  input do

    string :city

  end

end
```

should automatically expose

```ruby
Weather.schema

Weather.name

Weather.description
```

The user should never call

```ruby
Weather.to_h
```

The client should detect

```ruby
tools: [
    Weather
]
```

and serialize internally.

Meaning

```ruby
client.chat(
    tools: [
        Weather
    ]
)
```

---

## 3. ❌ Schema DSL should use ActiveModel Attributes

Instead of

```ruby
class TradeSignal

  include Ollama::Schema

end
```

I'd rather have

```ruby
class TradeSignal < Ollama::Schema

  attribute :direction, :string

  attribute :confidence, :float

end
```

Now

```ruby
TradeSignal.from_json(...)
```

works automatically.

Validation becomes trivial.

Serialization becomes trivial.

Rails compatibility becomes free.

---

## 4. ❌ Testing API

Current proposal

```ruby
stub_ollama_chat(...)
```

Better

```ruby
stub_chat(...)

stub_generate(...)

stub_embeddings(...)
```

Even better

```ruby
ollama.stub.chat(...)

ollama.stub.generate(...)
```

Cleaner namespace.

---

## 5. Biggest Missing Feature

This roadmap ignores what makes SDKs successful.

## Middleware.

Faraday.

AWS SDK.

OpenAI SDK.

Stripe SDK.

All won because middleware exists.

```ruby
client.use Logger

client.use Retry

client.use Cache

client.use Tracing

client.use Metrics

client.use RateLimiter

client.use OpenTelemetry
```

I would build middleware before Prompt DSL.

---

## 6. Biggest Missing Feature

Response Pipeline.

Instead of

```ruby
client.chat(...)
```

Imagine

```ruby
client
    .chat(...)
    .validate(schema)
    .retry(2)
    .parse(TradeSignal)
```

Composable.

---

## 7. Biggest Missing Feature

Provider abstraction.

Today

```ruby
Ollama::Client
```

Tomorrow

```ruby
OpenAI

Anthropic

LM Studio

vLLM

llama.cpp

OpenRouter
```

Don't duplicate SDKs.

Instead

```ruby
AI::Client
```

with adapters

```ruby
AI::Provider::Ollama

AI::Provider::OpenAI
```

Your `ollama-client` can still be Ollama-specific internally, but the abstractions should not hard-code Ollama assumptions everywhere.

---

## 8. Biggest Missing Feature

Observability.

Every request should emit

```ruby
ActiveSupport::Notifications

OpenTelemetry

Logger
```

events automatically.

Example

```ruby
ollama.chat.start

ollama.chat.finish

ollama.chat.error

ollama.generate.start

ollama.generate.finish
```

This becomes invaluable in production.

---

## 9. Biggest Missing Feature

Connection Pool.

Imagine Puma.

20 threads.

Every request creates HTTP.

Bad.

Need

```ruby
Ollama.pool
```

or

```ruby
client = Ollama.client
```

internally pooled.

---

## 10. Biggest Missing Feature

Model Registry.

Instead of

```ruby
model:
"qwen3"
```

Imagine

```ruby
Ollama.models.coder

Ollama.models.reasoner

Ollama.models.vision
```

User config

```ruby
Ollama.configure do |c|

    c.models.coder = "qwen3:8b"

    c.models.fast = "gemma3:4b"

end
```

Then

```ruby
client.chat(
    model: :coder
)
```

---

## 11. Biggest Missing Feature

Capability Detection.

You already expose capabilities.

Go further.

```ruby
client.supports?(:thinking)

client.supports?(:vision)

client.supports?(:tool_calling)

client.supports?(:structured_output)
```

or

```ruby
model.supports.tools?

model.supports.vision?
```

No one else in Ruby is doing this well.

---

## 12. Biggest Missing Feature

Retries should become Policies.

Instead of

```ruby
retry: 3
```

```ruby
policy RetryPolicy.new

policy RepairJsonPolicy.new

policy SchemaRepairPolicy.new

policy AutoPullPolicy.new
```

Then

```ruby
client.use AutoPullPolicy
```

Everything becomes composable.

---

## 13. Biggest Missing Feature

Developer tooling.

Need

```bash
ollama-client doctor
```

Checks

* server
* GPU
* models
* API
* permissions
* capabilities
* version

Need

```bash
ollama-client benchmark
```

Need

```bash
ollama-client inspect qwen3
```

Need

```bash
ollama-client capabilities
```

These become the commands people use daily.

---

## 14. Biggest Missing Feature

Documentation site.

The README is already approaching 500+ lines. Keep it focused and move depth into `/docs`.

```text
docs/
├── getting-started.md
├── configuration.md
├── chat.md
├── generate.md
├── streaming.md
├── tools.md
├── structured-output.md
├── testing.md
├── middleware.md
├── observability.md
├── architecture.md
├── migration.md
└── troubleshooting.md
```

Treat documentation as a first-class feature.

---

## My Revised Priority

## P0 — Product Quality

* Repository cleanup
* README redesign
* Examples
* Documentation split
* CI/CD polish
* Benchmarks
* Coverage badge
* Changelog discipline

## P1 — SDK Foundation

* Configuration
* Middleware
* Connection pooling
* Error hierarchy
* Typed responses
* Observability
* Test helpers

## P2 — Ruby Ergonomics

* Tool abstraction (accept classes, serialize internally)
* Schema abstraction
* Prompt builder (not inheritance-based DSL)
* Streaming enumerators
* Response pipeline

## P3 — AI Platform

* Memory
* RAG
* Workflow
* Evaluations
* Benchmarks
* Multi-provider adapters

## P4 — Rails

* Railtie
* Generators
* ActionCable
* ActiveSupport integration
* ActiveJob helpers

---

## One architectural recommendation

Given your broader project—which includes `ollama_agent`, trading systems, and Ruby AI infrastructure—I would **avoid putting agent-level abstractions into `ollama-client`**.

The dependency graph should remain:

```text
                   Rails App
                      │
              ┌───────┴────────┐
              │                │
      ollama-client      Other SDKs
              │
      ┌───────┴────────┐
      │                │
 Prompt Builder   Tool Support
 Schema Support   Middleware
 Streaming        Observability
 Typed Responses  Policies
              │
         HTTP Transport
              │
            Ollama API

----------------------------

          ollama_agent
              │
     Memory / RAG / Planning
     Workflows / MCP / Skills
     Multi-agent orchestration
              │
       depends on ollama-client
```

That separation keeps `ollama-client` small, stable, and attractive to the entire Ruby ecosystem, while allowing `ollama_agent` to evolve rapidly without destabilizing the SDK.


This feedback is sharper than the first two rounds. Let me read it carefully before responding.

The reviewer is making 14 points but they collapse into 5 real architectural positions. Let me separate what's correct, what's debatable, and what's wrong for your specific situation.

---

## What's correct and should change your implementation

**Point 2 — Tool DSL serialization is right**

The current checklist has you calling `WeatherTool.to_h` manually. The reviewer is correct that this is wrong. The client should accept tool classes directly and serialize internally:

```ruby
client.chat(messages: messages, tools: [WeatherTool])
```

That's a one-line change to the client's chat method — detect whether each element responds to `.to_h` or is already a hash, and normalize there. This is strictly better and costs almost nothing to implement.

**Point 5 — Middleware before Prompt DSL**

This is the most important correction in the whole document. Faraday's middleware stack is why Faraday won. The transport adapter boundary you already have *is the right foundation* — but it needs to become a real pipeline:

```ruby
client = Ollama::Client.new do |c|
  c.use Ollama::Middleware::Logger
  c.use Ollama::Middleware::Retry, max: 3
  c.use Ollama::Middleware::Cache, store: Rails.cache
end
```

This also makes the existing retry/backoff/repair logic first-class instead of buried in transport internals. Middleware belongs in P1, before the DSLs.

**Point 8 — Observability should be automatic**

`ActiveSupport::Notifications` instrumentation costs 20 lines and makes the gem immediately useful to anyone running Rails in production. This belongs in P1 alongside middleware, not P2.

**Point 12 — Retry as policies**

Your current retry logic is hardcoded behavior. Making it a policy object:

```ruby
client.use Ollama::Policy::AutoPull
client.use Ollama::Policy::RepairJson
client.use Ollama::Policy::SchemaRepair
```

...means each behavior is testable, replaceable, and optional. This is the right model and it falls out naturally from implementing middleware first.

---

## What's debatable

**Point 1 — Prompt DSL vs Prompt Builder**

The reviewer argues inheritance-based DSL becomes a programming language when you add images, audio, tool context, and memory injection. That's true *eventually*. But the builder pattern they propose:

```ruby
prompt = Ollama::Prompt.new
prompt.system("You are...")
prompt.user(code)
prompt.image(file)
```

...is not actually simpler — it's the same thing with imperative syntax instead of declarative. The real answer is: start with the builder, because it's easier to build a class-based DSL *on top of* a builder than to retrofit multimodal content into a class-based DSL. So the reviewer is right about the order, not necessarily right that class-based DSLs are always wrong.

Concretely: implement `Ollama::Prompt` as a builder object now, keep the door open for a class-based convenience layer later.

**Point 3 — Schema DSL via ActiveModel Attributes**

Using `ActiveModel::Attributes` for schema definition would give you free validation, serialization, and Rails compatibility. The tradeoff is you're now requiring ActiveModel in a gem that should work without Rails. The right answer is to make ActiveModel *optional*: if it's loaded, `Ollama::Schema` can delegate to it. If not, use the lightweight implementation from the checklist.

**Point 7 — Provider abstraction now**

The reviewer wants `AI::Client` with `AI::Provider::Ollama` adapters so the gem can eventually abstract over OpenAI, Anthropic, etc. This is architecturally sound but premature as a P1 item. The OpenAI-compatible facade you already have covers the migration path. Don't restructure the entire namespace before the core SDK is stable.

---

## What's wrong for your situation

**Point 6 — Response pipeline**

```ruby
client.chat(...).validate(schema).retry(2).parse(TradeSignal)
```

This is aesthetically appealing but architecturally broken. Retries happen at the transport level, before you have a response object. Chaining `.retry(2)` on a response object means the retry logic doesn't have access to the original request. This pattern works for data transformation pipelines (Enumerable, ActiveRecord scopes) but not for request/response cycles where retry requires re-sending the original request. Don't build this.

**Point 9 — Connection pool now**

Connection pooling matters when you have high concurrency and persistent connections. For local Ollama over loopback HTTP, connection overhead is negligible compared to inference time. For Ollama Cloud, you'd want pooling — but the multi-key failover you already have addresses that differently. This is real infrastructure work for a problem that doesn't exist yet at your scale. P3 at earliest.

**Point 10 — Model Registry**

```ruby
Ollama.models.coder    # => "qwen3:8b"
client.chat(model: :coder)
```

This is nice ergonomics but it's a config layer, not a registry. The capability detection you already have (`show_model` returning a capabilities hash) is more useful. Implement `client.supports?(:thinking)` (Point 11, which is genuinely good) before building a named-model aliasing system.

---

## Revised implementation order

Taking your original P0/P1/P2/P3 and correcting it against this feedback:

**P0 — unchanged:** root cleanup, README rewrite (already done)

**P1 — reordered:**
1. Middleware pipeline (replaces hardcoded retry/repair/pull logic)
2. Policy objects (AutoPull, RepairJson, SchemaRepair as middleware)
3. `ActiveSupport::Notifications` instrumentation (20 lines, huge production value)
4. Test helpers (unchanged from checklist)
5. Tool DSL — but client accepts classes, serializes internally
6. `client.supports?(:thinking)` / `model.supports.tools?`

**P2 — rethought:**
1. Prompt Builder (not class-based DSL — imperative builder)
2. Schema DSL (with optional ActiveModel backend)
3. Streaming enumerators (so you can `client.chat(...).each { |token| }`)

**P3 — Rails:**
- Railtie (auto-loads config, hooks `ActiveSupport::Notifications`)
- Generators

**P4 — platform features:**
- Memory, RAG, multi-provider — these belong in `ollama_agent`, not here

---

## One concrete action from this review

Before touching any DSL code: **extract the retry/repair/auto-pull logic from wherever it currently lives into discrete policy classes, then wire them through the transport adapter as middleware.** That single refactor will make every subsequent feature easier to implement, easier to test, and easier for contributors to understand. It also makes the test helpers trivially simple — you can stub individual middleware instead of mocking entire HTTP responses.

Everything else in this review is downstream of that decision.

I agree with about **85–90%** of this review. The remaining **10–15%** is where the long-term architecture will either become exceptional or accumulate technical debt.

Here's what I would lock in before writing more code.

---

# Final Architecture

## Layer 0 — Pure HTTP Transport

This layer should know **nothing** about Ollama semantics.

```text
Transport
├── Net::HTTP
├── Faraday
├── HTTPX
├── Mock
└── Custom
```

Responsibilities:

* HTTP
* SSE
* Timeouts
* Connection reuse
* Compression

Nothing else.

---

## Layer 1 — Request Pipeline

This is where the previous review was absolutely right.

Do **not** hardcode:

* retry
* repair
* auto pull
* schema validation

Instead

```text
Request

↓

Middleware

↓

Policy

↓

Transport

↓

Response

↓

Middleware

↓

Typed Objects
```

Example

```ruby
client.use Logger

client.use Metrics

client.use Retry

client.use AutoPull

client.use JsonRepair

client.use SchemaRepair

client.use Tracing
```

Notice something important.

AutoPull

isn't

```text
Transport
```

It isn't

```text
Client
```

It isn't

```text
Response
```

It is

```text
Policy Middleware
```

Huge architectural difference.

---

## Layer 2 — Ollama Client

This layer should expose exactly the Ollama API.

Nothing AI-framework specific.

```ruby
client.chat

client.generate

client.embed

client.models

client.ps

client.pull

client.push

client.copy
```

Everything here maps naturally to Ollama.

---

## Layer 3 — Ruby Abstractions

This is where I disagree with both previous proposals.

Instead of

```ruby
Prompt
```

and

```ruby
PromptBuilder
```

I would create

```ruby
Messages
```

Because **messages are the primitive**, not prompts.

Example

```ruby
messages = Ollama::Messages.new

messages.system(...)

messages.user(...)

messages.assistant(...)

messages.tool(...)
```

Need images?

```ruby
messages.image(file)
```

Need PDFs?

```ruby
messages.file(...)
```

Need vision?

Same API.

Need few-shot?

```ruby
messages.assistant(...)
```

Need RAG?

```ruby
messages.context(...)
```

No redesign required.

This is future-proof.

---

## Tool API

I completely agree with serialization being automatic.

User writes

```ruby
class WeatherTool < Ollama::Tool

end
```

Client receives

```ruby
tools: [
    WeatherTool
]
```

Client internally

```ruby
WeatherTool.schema

↓

JSON
```

Developer never sees JSON.

---

## Schema

This is where I disagree with ActiveModel.

Not because it's bad.

Because it creates a dependency inversion.

Today

```
Ruby

↓

ollama-client

↓

ActiveModel
```

Tomorrow

Sinatra

Hanami

Roda

Crystal

JRuby

becomes awkward.

Instead

Build your own.

Around

300-500 LOC.

Then provide

```ruby
require "ollama/schema/active_model"
```

optional integration.

Exactly how

Faraday

does adapters.

---

## Response Pipeline

I agree with rejecting it.

Requests retry.

Responses don't.

Retry belongs before transport.

Not after response creation.

---

## Connection Pool

I'd delay even further.

HTTP keep-alive already gives most of the benefit.

---

## Biggest Missing Piece

No reviewer mentioned this.

## Capability Objects

Right now

```ruby
client.show(...)
```

returns

```ruby
{
 tools: true
}
```

Instead

```ruby
model = client.model("qwen3")

model.supports.tools?

model.supports.vision?

model.supports.reasoning?

model.supports.embedding?

model.context_length

model.quantization

model.family

model.parameters
```

Now the SDK becomes intelligent.

---

## Even Better

Automatic validation.

```ruby
client.chat(
    model: model,
    tools: [...]
)
```

If

```text
model.supports.tools?
```

is false

Raise

```ruby
Ollama::UnsupportedCapability
```

before sending HTTP.

That is a production-grade SDK.

---

## Another Missing Piece

Feature Negotiation.

Instead of

```ruby
client.chat(
    think: true
)
```

SDK checks

```text
supports.reasoning?
```

Automatically.

Same for

Vision

JSON Schema

Embeddings

Tool Calling

LogProbs

---

## Another Missing Piece

Model Profiles.

Instead of

```ruby
model: "qwen3:8b"
```

```ruby
profile = client.models.fetch("qwen3:8b")

profile.reasoning?

profile.fast?

profile.vision?

profile.embedding?

profile.max_context
```

Much richer than strings.

---

## Documentation

The README should stop around **250–300 lines**.

Everything else belongs under:

```text
docs/

architecture/

examples/

guides/

api/
```

Long READMEs are difficult to maintain and discourage casual contributors.

---

## One thing I would add that none of the reviews mentioned

## Compatibility Test Suite

Create a dedicated directory:

```text
spec/contracts
```

Example:

```text
chat_contract_spec.rb

generate_contract_spec.rb

stream_contract_spec.rb

tool_contract_spec.rb

schema_contract_spec.rb

vision_contract_spec.rb
```

Every transport adapter and every future provider must pass the exact same contract tests.

This is how projects like Faraday and Rack maintain consistency across adapters.

---

## The architecture I would freeze before v1.0

```text
ollama-client
│
├── Transport
│   ├── HTTP
│   ├── Mock
│   └── Streaming
│
├── Middleware
│   ├── Logger
│   ├── Metrics
│   ├── Tracing
│   ├── Retry
│   └── Cache
│
├── Policies
│   ├── AutoPull
│   ├── JsonRepair
│   ├── SchemaRepair
│   ├── CapabilityValidation
│   └── RateLimit
│
├── Core
│   ├── Chat
│   ├── Generate
│   ├── Embed
│   ├── Models
│   ├── Running
│   └── Version
│
├── Ruby API
│   ├── Messages
│   ├── Tool
│   ├── Schema
│   ├── Typed Responses
│   ├── Streaming Enumerators
│   └── Testing
│
├── Rails (optional)
│   ├── Railtie
│   ├── Notifications
│   ├── Generators
│   └── Cache Integration
│
└── Extensions
    ├── OpenAI Compatibility
    ├── ActiveModel Integration
    └── Future Provider Adapters
```

## If the objective is to make `ollama-client` the **default Ruby SDK for Ollama**, these are the three decisions I would make before v1.0:

1. **Middleware + Policy pipeline** as the core extension mechanism.
2. **Messages** as the primary abstraction instead of a Prompt DSL, because it naturally extends to multimodal and conversational use cases.
3. **Capability-aware models** that validate features before requests are sent, turning model metadata into actionable SDK behavior.

Those three decisions have a much larger long-term impact than adding more endpoints or Rails generators.


This is the clearest architectural input yet. Three documents in, the signal is converging. Let me cut to what actually matters.

---

## What this document settles definitively

**`Ollama::Messages` instead of `Ollama::Prompt`** — correct, and it closes the debate from round 3. Messages is the right primitive because it extends to multimodal, few-shot, tool results, and RAG injection without redesign. The class-based Prompt DSL from the checklist should be dropped. Not deferred — dropped.

**Schema DSL as self-contained, ActiveModel as optional extension** — correct. 300–500 LOC is the right call. The pattern is exactly how Faraday handles adapters. Build `Ollama::Schema`, then ship `ollama/schema/active_model` as an optional require.

**Response pipeline rejection confirmed** — both this document and the previous review agree. Retries belong before transport, not chained on response objects. That closes that debate.

**Contract test suite** — this is the best concrete suggestion in all three documents. `spec/contracts/` with transport-agnostic contract specs for chat, generate, stream, tool, schema, and vision is exactly how Faraday and Rack maintain adapter consistency. This belongs in P0 alongside the mock transport, not P2.

---

## What this document adds that nothing else mentioned

**Capability-aware client with pre-flight validation** — this is genuinely novel and production-grade:

```ruby
client.chat(model: model, tools: [...])
# raises Ollama::UnsupportedCapabilityError before HTTP if model.supports.tools? == false
```

This turns the capability hash you already expose into *active SDK behavior* rather than passive metadata. No other Ruby AI SDK does this. It's a real differentiator and the implementation cost is low because the capability detection is already there.

**Model profiles as first-class objects** — also correct:

```ruby
profile = client.models.fetch("qwen3:8b")
profile.reasoning?
profile.max_context
profile.family
```

This is a natural extension of `show_model` returning a typed object instead of a hash. Fits cleanly into the typed-responses-everywhere principle.

---

## Where this document is incomplete

**The middleware/policy boundary is described but not specified.** All three reviews agree middleware should exist. None of them define the actual interface. That's the implementation gap that will cause the most confusion. Before writing any middleware code, you need to answer:

1. Does middleware wrap request+response (Rack-style) or does it hook into named events?
2. Are policies a subtype of middleware or a separate pipeline stage?
3. Where does the pipeline live — on the client instance or on the config?

The architecture diagram shows `Middleware` and `Policies` as siblings, which implies they're separate. The text says "Policy Middleware" which implies they're the same thing. You need to pick one model before writing any of it.

**My recommendation:** Middleware is Rack-style — it wraps the full request/response cycle. Policies are named middleware with standard interfaces:

```ruby
# Policy = middleware with a defined contract
class AutoPullPolicy
  def call(request, next_middleware)
    response = next_middleware.call(request)
    if response.status == 404 && response.body =~ /model.*not found/
      client.pull(request.model)
      next_middleware.call(request)
    else
      response
    end
  end
end

# Registration
client = Ollama::Client.new do |c|
  c.use Ollama::Middleware::Logger
  c.use Ollama::Policy::AutoPull      # same interface, different semantics
  c.use Ollama::Policy::RepairJson
end
```

This collapses the two-pipeline problem into one coherent model. Policies *are* middleware — they just live in a different namespace to communicate intent.

---

## Revised architecture freeze

Taking all three reviews together, here is what should be locked before writing any feature code:

```
Layer 0 — Transport
  Net::HTTP adapter (existing, clean it up)
  Mock adapter (existing, promote to first-class)
  Streaming contract (SSE normalization)
  → Transport knows nothing about Ollama semantics

Layer 1 — Middleware Pipeline
  Rack-style: call(request) → response
  Policies are middleware (same interface, Policies:: namespace)
  Default stack: Logger, Retry, AutoPull, RepairJson, SchemaRepair
  Client accepts .use(MiddlewareClass, **options)

Layer 2 — Core Client
  Maps 1:1 to Ollama API endpoints
  Accepts tool classes (serializes internally via .to_h)
  Accepts model strings or Model profile objects
  Pre-flight capability validation before HTTP

Layer 3 — Ruby Abstractions
  Ollama::Messages (not Prompt, not PromptBuilder)
  Ollama::Tool base class (DSL + auto-serialization)
  Ollama::Schema (self-contained, ~400 LOC)
  Typed response objects (already done, keep it)
  Streaming enumerators
  Ollama::Testing helpers

Layer 4 — Model Intelligence
  Ollama::Model::Profile (typed object from show_model)
  model.supports.tools? / .vision? / .reasoning?
  Capability pre-flight in client.chat / .generate
  client.models.fetch("qwen3:8b") → Profile

spec/contracts/
  chat_contract_spec.rb
  generate_contract_spec.rb
  stream_contract_spec.rb
  tool_contract_spec.rb
  schema_contract_spec.rb
  Every adapter must pass all contracts

Layer 5 — Rails (optional, after core is stable)
  Railtie + ActiveSupport::Notifications
  Generators
  ollama/schema/active_model optional integration

Layer 6 — Extensions
  ollama/openai (existing, keep it)
  Raw escape hatch (existing, keep it)
```

---

## Commit order rewrite

Replacing the previous checklist entirely:

```
1. chore: remove root clutter, add examples/
2. docs: README rewrite (already done)
3. test: add spec/contracts/ skeleton with interface contracts
4. refactor: extract transport adapter boundary (clean up existing)
5. feat: middleware pipeline (Rack-style, .use API)
6. refactor: convert AutoPull, Retry, RepairJson, SchemaRepair to Policy middleware
7. feat: Ollama::Messages builder
8. feat: Ollama::Tool base class + client auto-serialization
9. feat: Ollama::Schema DSL (~400 LOC, no ActiveModel dependency)
10. feat: Ollama::Model::Profile + capability objects
11. feat: capability pre-flight validation in chat/generate
12. feat: Ollama::Testing helpers
13. feat: streaming enumerators
14. feat: ActiveSupport::Notifications instrumentation
15. feat: Railtie + generators
16. feat: ollama/schema/active_model optional integration
```

Each commit is one PR. The contract tests in commit 3 gate everything that follows — if a refactor breaks a contract, you know immediately.

---

## The three decisions to freeze right now

Quoting the document's own conclusion because it's right:

1. **Middleware + Policy pipeline** as the core extension mechanism — same interface, two namespaces
2. **`Ollama::Messages`** as the primary abstraction, not Prompt, not PromptBuilder
3. **Capability-aware Model profiles** that validate before requests are sent

Lock these three. Write no feature code until the middleware pipeline contract test passes against both the real transport and the mock transport. Everything else is implementation detail.

I think you've now converged on something that is significantly stronger than any individual review. There is only **one architectural change** I would make before calling this the v1.0 blueprint.

## Don't make Middleware and Policies different concepts

Your latest proposal says:

```text
Middleware
Logger
Metrics

Policies
Retry
AutoPull
SchemaRepair
```

Then you say:

> Policies are middleware (same interface, different namespace)

I would go one step further.

There is **only one pipeline**.

```text
Request
   │
   ▼
Middleware
   │
   ▼
Transport
   │
   ▼
Middleware
   │
   ▼
Typed Response
```

Everything—including retry, auto-pull, JSON repair, schema repair, logging, metrics, tracing, caching, capability validation—is middleware.

The namespace is purely organizational.

```ruby
client.use Ollama::Middleware::Logger
client.use Ollama::Policies::Retry
client.use Ollama::Policies::AutoPull
client.use Ollama::Policies::RepairJson
```

All of them implement the same interface:

```ruby
class Middleware
  def initialize(app, **options)
    @app = app
  end

  def call(request)
    @app.call(request)
  end
end
```

This is the same architectural pattern used by Rack and Faraday. Contributors only need to learn **one extension mechanism**.

---

### Introduce first-class Request and Response objects

Right now the discussions focus on transport, middleware, and typed API responses, but one core abstraction is still missing.

Every middleware should operate on a request object, not hashes.

```ruby
request = Ollama::Request.new(
  endpoint: :chat,
  model: "qwen3:8b",
  messages: messages,
  tools: [WeatherTool]
)
```

Then middleware becomes straightforward:

```ruby
class Logger < Ollama::Middleware
  def call(request)
    logger.info(request.endpoint)

    response = @app.call(request)

    logger.info(response.status)

    response
  end
end
```

Likewise:

```ruby
class CapabilityValidation < Ollama::Policies::Base
  def call(request)
    profile = request.model_profile

    if request.tools? && !profile.supports.tools?
      raise UnsupportedCapabilityError
    end

    @app.call(request)
  end
end
```

A dedicated `Request` object is much cleaner than mutating hashes throughout the pipeline.

---

## Treat the transport as a Rack app

Instead of thinking of the transport as "the HTTP adapter", think of it as the terminal application in a middleware stack.

```text
Logger
    │
Retry
    │
AutoPull
    │
RepairJson
    │
CapabilityValidation
    │
HTTP Transport
```

The transport simply receives a `Request` and returns a `Response`.

This keeps the boundary clean.

---

## Add a plugin system now, not later

Middleware alone isn't enough if third parties can't package features cleanly.

A simple plugin API could look like:

```ruby
Ollama.plugin do
  middleware MyTracingMiddleware
  middleware MyCacheMiddleware
end
```

Then gems such as:

```text
ollama-opentelemetry
ollama-langfuse
ollama-rails-cache
ollama-pgvector
```

can register themselves without modifying the core SDK.

---

## Split the model layer

Instead of one `Model::Profile`, I'd separate **installed models** from **capabilities**.

```text
Model
 ├── InstalledModel
 ├── RunningModel
 ├── RemoteModel
 └── Capabilities
```

Example:

```ruby
model = client.models.fetch("qwen3:8b")

model.name
model.size
model.digest
model.modified_at

model.capabilities.tools?
model.capabilities.reasoning?
model.capabilities.vision?
model.capabilities.max_context
```

This scales better if Ollama adds more metadata in future releases.

---

## Contract tests should become compliance tests

I would rename:

```text
spec/contracts
```

to:

```text
spec/compliance
```

because you're not testing Ruby contracts—you are testing that every transport implementation complies with the SDK specification.

For example:

```text
spec/compliance/

chat_spec.rb
generate_spec.rb
stream_spec.rb
embeddings_spec.rb
models_spec.rb
tools_spec.rb
vision_spec.rb
structured_output_spec.rb
errors_spec.rb
```

Then every transport adapter runs the same shared examples:

```ruby
RSpec.shared_examples "chat compliance" do
  ...
end
```

This makes it easy to verify future adapters or transports.

---

### Freeze the public API before implementation

Before adding middleware, DSLs, or Rails integration, define the public surface that v1.x promises to keep stable.

```text
Ollama
├── Client
├── Request
├── Response
├── Messages
├── Tool
├── Schema
├── Config
├── Middleware
├── Policies
├── Testing
├── Errors
└── Models
```

Everything else—Rails integration, OpenAI compatibility, plugins, optional ActiveModel integration—should build on top of these types rather than expanding the core.

---

## Final v1 Architecture

```text
ollama-client
│
├── Config
├── Request
├── Response
├── Errors
│
├── Transport
│   ├── HTTP
│   ├── Mock
│   └── Streaming
│
├── Middleware
│   ├── Logger
│   ├── Metrics
│   ├── Cache
│   ├── Tracing
│   └── Base
│
├── Policies
│   ├── Retry
│   ├── AutoPull
│   ├── RepairJson
│   ├── SchemaRepair
│   ├── CapabilityValidation
│   └── RateLimit
│
├── Core
│   ├── Chat
│   ├── Generate
│   ├── Embeddings
│   ├── Models
│   └── Version
│
├── Ruby
│   ├── Messages
│   ├── Tool
│   ├── Schema
│   ├── TypedResponses
│   ├── Streaming
│   └── Testing
│
├── Plugins
│
├── Rails (optional)
│
└── Compliance Tests
```

If you follow this architecture, I would be comfortable freezing the public API for a **1.0 release**. It separates transport, policies, Ruby ergonomics, optional integrations, and testing cleanly enough that future additions—vision, MCP, multimodal inputs, or new Ollama endpoints—can be introduced without redesigning the core SDK.


This document closes the debate. Five rounds of review have now converged on the same architecture from different angles. There's nothing left to argue about at the design level.

What's left is one thing: write the code.

Here is the complete implementation blueprint — every file, every interface, every method signature. Copy this directly into a `ARCHITECTURE.md` in the repo root and use it as the implementation contract.

---

## Core interfaces (freeze these before writing any feature code)

## `Ollama::Request`

```ruby
module Ollama
  class Request
    attr_reader :endpoint, :model, :payload, :options

    def initialize(endpoint:, model:, payload: {}, options: {})
      @endpoint = endpoint   # :chat, :generate, :embed, etc.
      @model    = model
      @payload  = payload    # normalized hash, tools already serialized
      @options  = options    # keep_alive, stream, hooks, etc.
    end

    def tools?         = payload.key?(:tools) && payload[:tools].any?
    def streaming?     = options[:hooks].present? || options[:stream]
    def schema?        = payload.key?(:format)
    def thinking?      = payload[:think] == true
    def model_profile  = options[:model_profile]  # set by CapabilityValidation

    def with(changes)
      self.class.new(
        endpoint: endpoint,
        model:    model,
        payload:  payload.merge(changes.fetch(:payload, {})),
        options:  options.merge(changes.fetch(:options, {}))
      )
    end
  end
end
```

## `Ollama::Response`

```ruby
module Ollama
  class Response
    attr_reader :status, :headers, :body, :duration_ms, :raw

    def initialize(status:, body:, headers: {}, duration_ms: nil, raw: nil)
      @status     = status
      @body       = body        # already parsed Hash
      @headers    = headers
      @duration_ms = duration_ms
      @raw        = raw
    end

    def success?  = status.between?(200, 299)
    def error?    = !success?
  end
end
```

## `Ollama::Middleware::Base`

```ruby
module Ollama
  module Middleware
    class Base
      def initialize(app, **options)
        @app     = app
        @options = options
      end

      # Every middleware implements this one method.
      # Policies live in Ollama::Policies but implement the same interface.
      def call(request)
        @app.call(request)
      end
    end
  end
end
```

## `Ollama::Pipeline`

```ruby
module Ollama
  class Pipeline
    def initialize(transport)
      @transport  = transport
      @middleware = []
    end

    def use(klass, **options)
      @middleware << [klass, options]
      self
    end

    def call(request)
      stack = build_stack
      stack.call(request)
    end

    private

    def build_stack
      # Build Rack-style nested chain, transport is the terminal app
      @middleware.reverse.reduce(@transport) do |app, (klass, options)|
        klass.new(app, **options)
      end
    end
  end
end
```

---

## File tree (complete)

```
lib/
├── ollama_client.rb                    # require hub
├── ollama/
│   ├── version.rb
│   ├── config.rb                       # existing, add .configure block
│   ├── errors.rb                       # existing, keep
│   │
│   ├── request.rb                      # NEW
│   ├── response.rb                     # NEW (consolidates transport response)
│   │
│   ├── transport/
│   │   ├── base.rb                     # terminal app interface
│   │   ├── net_http.rb                 # existing, clean to base interface
│   │   ├── mock.rb                     # existing, promote to first-class
│   │   └── streaming.rb                # SSE normalization
│   │
│   ├── middleware/
│   │   ├── base.rb                     # NEW — interface definition
│   │   ├── logger.rb                   # NEW
│   │   ├── metrics.rb                  # NEW
│   │   ├── cache.rb                    # NEW
│   │   └── tracing.rb                  # NEW
│   │
│   ├── policies/
│   │   ├── base.rb                     # alias of Middleware::Base, different namespace
│   │   ├── retry.rb                    # extracted from existing client
│   │   ├── auto_pull.rb                # extracted from existing client
│   │   ├── repair_json.rb              # extracted from existing client
│   │   ├── schema_repair.rb            # extracted from existing client
│   │   ├── capability_validation.rb    # NEW
│   │   └── rate_limit.rb               # extracted from existing cloud logic
│   │
│   ├── pipeline.rb                     # NEW — builds middleware stack
│   │
│   ├── client.rb                       # existing, slimmed — delegates to pipeline
│   │
│   ├── core/
│   │   ├── chat.rb
│   │   ├── generate.rb
│   │   ├── embeddings.rb
│   │   ├── models.rb
│   │   └── version.rb
│   │
│   ├── models/
│   │   ├── installed_model.rb          # NEW — typed object from list_models
│   │   ├── running_model.rb            # NEW — typed object from list_running
│   │   └── capabilities.rb            # NEW — model.capabilities.tools?
│   │
│   ├── ruby/
│   │   ├── messages.rb                 # NEW — replaces Prompt DSL entirely
│   │   ├── tool.rb                     # NEW — base class + auto-serialization
│   │   ├── schema.rb                   # NEW — ~400 LOC, no ActiveModel dep
│   │   └── streaming_enumerator.rb     # NEW
│   │
│   ├── testing.rb                      # NEW — stub helpers
│   │
│   ├── plugins.rb                      # NEW — Ollama.plugin {} registration
│   │
│   ├── openai.rb                       # existing
│   └── rails/
│       ├── railtie.rb                  # NEW
│       ├── notifications.rb            # NEW — ActiveSupport::Notifications
│       └── generators/
│           ├── install/
│           ├── tool/
│           ├── schema/
│           └── messages/
│
spec/
└── compliance/
    ├── support/
    │   └── shared_examples.rb          # shared RSpec examples
    ├── chat_spec.rb
    ├── generate_spec.rb
    ├── stream_spec.rb
    ├── embeddings_spec.rb
    ├── models_spec.rb
    ├── tools_spec.rb
    ├── structured_output_spec.rb
    └── errors_spec.rb
```

---

## Key implementation details per file

## `lib/ollama/policies/auto_pull.rb`

```ruby
module Ollama
  module Policies
    class AutoPull < Middleware::Base
      def call(request)
        response = @app.call(request)
        return response unless should_pull?(response)

        pull_model(request.model)
        @app.call(request)   # retry once after pull
      rescue Ollama::ModelUnavailableError
        pull_model(request.model)
        @app.call(request)
      end

      private

      def should_pull?(response)
        response.status == 404 ||
          (response.body.is_a?(Hash) && response.body["error"]&.match?(/model.*not found/i))
      end

      def pull_model(model)
        # calls transport directly, bypassing this policy to avoid recursion
        Ollama::Core::Models.new(@app).pull(model)
      end
    end
  end
end
```

## `lib/ollama/ruby/messages.rb`

```ruby
module Ollama
  module Ruby
    class Messages
      def initialize
        @messages = []
      end

      def system(content)
        @messages << { role: "system", content: content }
        self
      end

      def user(content)
        @messages << { role: "user", content: content }
        self
      end

      def assistant(content)
        @messages << { role: "assistant", content: content }
        self
      end

      def tool(name:, content:, call_id: nil)
        msg = { role: "tool", name: name, content: content.to_s }
        msg[:tool_call_id] = call_id if call_id
        @messages << msg
        self
      end

      def image(source, media_type: "image/jpeg")
        # Appended to the last user message as multimodal content
        raise ArgumentError, "Add a user message before attaching an image" if @messages.none? { |m| m[:role] == "user" }
        last_user = @messages.rindex { |m| m[:role] == "user" }
        existing  = @messages[last_user][:content]
        @messages[last_user][:content] = [
          { type: "text",  text: existing },
          { type: "image", source: encode_image(source, media_type) }
        ]
        self
      end

      def context(text)
        # RAG injection — appended to last user message as context block
        last_user = @messages.rindex { |m| m[:role] == "user" }
        raise ArgumentError, "Add a user message before injecting context" unless last_user
        @messages[last_user][:content] = "#{@messages[last_user][:content]}\n\nContext:\n#{text}"
        self
      end

      def to_a = @messages.dup

      private

      def encode_image(source, media_type)
        data = source.is_a?(String) ? File.binread(source) : source.read
        { type: "base64", media_type: media_type, data: Base64.strict_encode64(data) }
      end
    end
  end
end

# Convenience alias at top namespace
module Ollama
  Messages = Ruby::Messages
end
```

## `lib/ollama/ruby/tool.rb`

```ruby
module Ollama
  module Ruby
    class Tool
      class << self
        def description(text = nil)
          @description = text if text
          @description
        end

        def input(&block)
          @input_schema = SchemaBuilder.build(&block) if block
          @input_schema ||= { type: "object", properties: {}, required: [] }
        end

        # Client calls this — developer never calls .to_h directly
        def to_tool_hash
          {
            type: "function",
            function: {
              name:        tool_name,
              description: description,
              parameters:  input
            }
          }
        end

        def tool_name
          name.split("::").last
              .gsub(/([A-Z]+)([A-Z][a-z])/, '\1_\2')
              .gsub(/([a-z\d])([A-Z])/, '\1_\2')
              .downcase
              .delete_suffix("_tool")
        end
      end

      def call(**_args)
        raise NotImplementedError, "#{self.class}#call must be implemented"
      end
    end
  end

  Tool = Ruby::Tool
end
```

**Client normalization (add to `lib/ollama/core/chat.rb`):**

```ruby
def normalize_tools(tools)
  tools.map do |t|
    case t
    when Class  then t.to_tool_hash      # WeatherTool class
    when Hash   then t                   # already raw hash
    else raise ArgumentError, "tools must be Tool subclasses or hashes, got #{t.class}"
    end
  end
end
```

## `lib/ollama/models/capabilities.rb`

```ruby
module Ollama
  module Models
    class Capabilities
      KNOWN = %i[tools vision reasoning embedding structured_output logprobs thinking].freeze

      def initialize(raw_hash)
        @caps = raw_hash.transform_keys(&:to_sym)
      end

      def tools?             = flag?(:tools)
      def vision?            = flag?(:vision)
      def reasoning?         = flag?(:reasoning) || flag?(:thinking)
      def embedding?         = flag?(:embedding)
      def structured_output? = flag?(:structured_output)
      def logprobs?          = flag?(:logprobs)

      def supports?(capability)
        flag?(capability.to_sym)
      end

      private

      def flag?(key) = @caps.fetch(key, false)
    end
  end
end
```

## `lib/ollama/policies/capability_validation.rb`

```ruby
module Ollama
  module Policies
    class CapabilityValidation < Middleware::Base
      def call(request)
        return @app.call(request) unless request.model_profile

        caps = request.model_profile.capabilities

        if request.tools? && !caps.tools?
          raise Ollama::UnsupportedCapabilityError,
                "Model #{request.model.inspect} does not support tool calling"
        end

        if request.thinking? && !caps.reasoning?
          raise Ollama::UnsupportedCapabilityError,
                "Model #{request.model.inspect} does not support thinking/reasoning"
        end

        if request.schema? && !caps.structured_output?
          raise Ollama::UnsupportedCapabilityError,
                "Model #{request.model.inspect} does not support structured output"
        end

        @app.call(request)
      end
    end
  end
end
```

## `spec/compliance/support/shared_examples.rb`

```ruby
RSpec.shared_examples "chat compliance" do
  it "returns a typed response with message.content" do
    response = client.chat(messages: [{ role: "user", content: "hello" }])
    expect(response.message.content).to be_a(String)
    expect(response.done?).to be true
  end

  it "raises Ollama::Error on server error" do
    stub_transport_error(500, "internal server error")
    expect { client.chat(messages: []) }.to raise_error(Ollama::Error)
  end

  it "supports tool_calls in response" do
    stub_transport_tool_call(name: "get_weather", arguments: { "city" => "London" })
    response = client.chat(messages: [{ role: "user", content: "weather?" }],
                           tools: [{ type: "function", function: { name: "get_weather",
                                                                    description: "weather",
                                                                    parameters: {} } }])
    expect(response.message.tool_calls.first.name).to eq("get_weather")
  end
end

RSpec.shared_examples "stream compliance" do
  it "yields tokens via on_token hook" do
    tokens = []
    client.chat(
      messages: [{ role: "user", content: "hello" }],
      hooks: { on_token: ->(t) { tokens << t } }
    )
    expect(tokens).not_to be_empty
  end
end

# Each transport spec includes these:
# RSpec.describe Ollama::Transport::NetHTTP do
#   it_behaves_like "chat compliance"
#   it_behaves_like "stream compliance"
# end
```

## `lib/ollama/plugins.rb`

```ruby
module Ollama
  module Plugins
    @registry = []

    class << self
      def register(&block)
        dsl = DSL.new
        dsl.instance_eval(&block)
        @registry << dsl.config
      end

      def apply_to(client)
        @registry.each { |config| config[:middleware].each { |m| client.use(*m) } }
      end

      def registry = @registry.dup
    end

    class DSL
      attr_reader :config

      def initialize
        @config = { middleware: [] }
      end

      def middleware(klass, **options)
        @config[:middleware] << [klass, options]
      end
    end
  end
end

# Usage in third-party gem (e.g. ollama-opentelemetry):
# Ollama::Plugins.register do
#   middleware MyTracer
# end
```

---

## Public API surface (freeze for v1.0)

```ruby
# Everything a user should ever need to require

require "ollama_client"          # core
require "ollama/testing"         # test helpers (spec_helper only)
require "ollama/rails"           # Rails integration (railtie auto-loads)
require "ollama/openai"          # OpenAI facade
require "ollama/schema/active_model"  # optional ActiveModel backend

# Stable public classes
Ollama::Client
Ollama::Config
Ollama::Request
Ollama::Response
Ollama::Messages     # = Ollama::Ruby::Messages
Ollama::Tool         # = Ollama::Ruby::Tool
Ollama::Schema       # = Ollama::Ruby::Schema
Ollama::Middleware::Base
Ollama::Middleware::Logger
Ollama::Middleware::Cache
Ollama::Policies::Retry
Ollama::Policies::AutoPull
Ollama::Policies::RepairJson
Ollama::Policies::SchemaRepair
Ollama::Policies::CapabilityValidation
Ollama::Testing
Ollama::Plugins
Ollama::Errors::*    # full typed hierarchy
```

Everything else is internal. `Ollama::Core::*`, `Ollama::Transport::*`, `Ollama::Ruby::*` — not part of the public contract, free to change between minor versions.

---

## Commit sequence (final)

```
1.  chore: remove root clutter, add examples/
2.  docs: README + ARCHITECTURE.md
3.  test: add spec/compliance/ with shared examples (no impl yet — they all fail)
4.  feat: Ollama::Request and Ollama::Response objects
5.  refactor: transport adapters implement terminal-app interface
6.  feat: Ollama::Pipeline (Rack-style middleware stack)
7.  refactor: extract Policies::Retry from client internals
8.  refactor: extract Policies::AutoPull from client internals
9.  refactor: extract Policies::RepairJson from client internals
10. refactor: extract Policies::SchemaRepair from client internals
11. feat: Policies::CapabilityValidation
12. feat: Middleware::Logger, Middleware::Metrics
13. feat: Ollama::Messages builder
14. feat: Ollama::Tool base class + client auto-serialization
15. feat: Ollama::Schema DSL (~400 LOC)
16. feat: Ollama::Models::Capabilities + InstalledModel + RunningModel
17. feat: Ollama::Testing helpers
18. feat: streaming enumerators
19. feat: Ollama::Plugins registration
20. feat: ActiveSupport::Notifications instrumentation
21. feat: Railtie + generators
22. feat: ollama/schema/active_model optional integration
23. chore: compliance tests all green against mock transport
24. tag: v1.0.0
```

Commits 3 through 23 each have a passing test before merging. The compliance suite in commit 3 is the regression harness for everything that follows.

That's the complete blueprint. The architecture is frozen. Start at commit 1.@Thinking

This is frozen enough to start coding.

Two fixes before you copy it into `ARCHITECTURE.md`:

1. **Normalize the namespace**

   * Use **`Ollama::Policies`** everywhere, not `Ollama::Policy` in some examples.
   * Keep the same plural namespace in code, docs, and tests.

2. **Make `Request#streaming?` core-safe**

   * Do **not** rely on `present?` in core code.
   * Use plain Ruby:

```ruby
def streaming?
  hooks = options[:hooks]
  (hooks && !hooks.empty?) || options[:stream] == true
end
```

Everything else is workable as a v1 contract.

## What to build first

## 1. `lib/ollama_client.rb`

Create the require hub only.

## 2. `lib/ollama/request.rb`

Add the immutable request object.

## 3. `lib/ollama/response.rb`

Add the typed response object.

## 4. `lib/ollama/middleware/base.rb`

Add the middleware interface.

## 5. `lib/ollama/pipeline.rb`

Add Rack-style stack composition.

## 6. `spec/compliance/`

Add failing contract specs before refactoring anything else.

## First files to implement

Use this order:

```text
lib/ollama_client.rb
lib/ollama/request.rb
lib/ollama/response.rb
lib/ollama/middleware/base.rb
lib/ollama/policies/base.rb
lib/ollama/pipeline.rb
spec/compliance/support/shared_examples.rb
spec/compliance/chat_spec.rb
spec/compliance/generate_spec.rb
spec/compliance/stream_spec.rb
```

## Hard rule

Do **not** start with Prompt, Tool, Schema, or Rails code.

If the transport boundary and compliance suite are not stable first, everything above it becomes trash later.

If you want the next step, I should now turn this blueprint into a **concrete initial file-by-file implementation order with exact class skeletons for the first 10 files**.

This is the **most important architectural decision** you will make.

If you get this wrong, `ollama-client` becomes another provider abstraction library. If you get it right, you can support **Ollama, OpenAI, Anthropic, Gemini, Groq, LM Studio, llama.cpp, vLLM, OpenRouter, Dhan AI (future), etc.** without polluting the core.

My recommendation is **do not add multiple providers into `ollama-client`**.

Instead, split the architecture now.

---

### Option 1 (I do NOT recommend)

```text
ollama-client
    │
    ├── Ollama
    ├── OpenAI
    ├── Anthropic
    ├── Gemini
    ├── Groq
    └── OpenRouter
```

Problems

* Name becomes wrong.
* Every provider leaks different features.
* API becomes lowest common denominator.
* Release cadence tied together.
* Huge maintenance burden.

---

### Option 2 (Recommended)

Make `ollama-client` one implementation of a provider interface.

```text
               AI Core
                  │
        ┌─────────┼─────────┐
        │         │         │
  ollama-client openai-client anthropic-client
        │         │         │
        └─────────┼─────────┘
                  │
            Your Applications
```

This is how cloud SDKs evolve.

---

### Introduce a new project

Not inside `ollama-client`.

Create

```text
ai-client
```

This becomes the common contract.

---

## ai-client

Contains

```text
AI::Client

AI::Request

AI::Response

AI::Messages

AI::Tool

AI::Schema

AI::Middleware

AI::Policies

AI::Errors

AI::Streaming

AI::Transport
```

No provider code.

Only abstractions.

---

### ollama-client

Becomes

```ruby
class Ollama::Client < AI::Client
```

Implements

```ruby
chat

generate

embed

models

pull

push

copy
```

Provider-specific features stay here.

---

## openai-client

```ruby
class OpenAI::Client < AI::Client
```

Implements

```ruby
chat

responses

images

audio

files

assistants
```

---

## Provider Interface

Every provider implements

```ruby
module AI

  class Provider

    def chat(...)

    end

    def embeddings(...)

    end

    def models

    end

  end

end
```

---

## Capability Interface

Every provider exposes

```ruby
provider.supports?

provider.capabilities
```

Example

```ruby
provider.capabilities

↓

chat

vision

reasoning

tools

structured_output

images

audio

embeddings

mcp

files

batch
```

---

## Provider Registry

```ruby
AI.providers

↓

[
Ollama,
OpenAI,
Anthropic,
Gemini
]
```

Register

```ruby
AI.register(
    Ollama::Provider
)
```

---

## Selecting Provider

```ruby
AI.client(
    provider: :ollama
)
```

or

```ruby
AI.client(
    provider: :openai
)
```

or

```ruby
AI.client(
    provider: :anthropic
)
```

---

## Messages

Messages become provider-independent.

```ruby
messages = AI::Messages.new

messages.system(...)

messages.user(...)

messages.image(...)

messages.tool(...)
```

Every provider converts internally.

---

## Tool

Same.

```ruby
WeatherTool
```

↓

Ollama JSON

↓

OpenAI JSON

↓

Anthropic JSON

Automatically.

---

## Schema

Same.

```ruby
TradeSignal
```

↓

OpenAI schema

↓

Ollama schema

↓

Gemini schema

Internally.

---

## Middleware

Shared.

```ruby
Logger

Retry

Cache

Metrics

Tracing
```

No provider-specific middleware.

---

## Provider-specific Middleware

Still possible.

```ruby
Ollama::Policies::AutoPull
```

Only Ollama.

OpenAI won't use it.

---

## Request Flow

```text
Application

↓

AI::Messages

↓

AI::Request

↓

Middleware

↓

Provider

↓

Transport

↓

HTTP

↓

Response

↓

Typed Response
```

---

## Provider Adapter

Every provider converts

```text
AI Request

↓

Provider Request

↓

HTTP
```

Example

```ruby
AI::Request

↓

OpenAIAdapter

↓

/v1/chat/completions
```

or

```ruby
AI::Request

↓

OllamaAdapter

↓

/api/chat
```

---

## Provider Capabilities

One interface.

```ruby
client.supports.tools?

client.supports.reasoning?

client.supports.vision?

client.supports.images?

client.supports.audio?

client.supports.batch?
```

Internally

```ruby
Ollama

↓

true

false

...
```

---

## Your Trading Agents

Now imagine

```ruby
TradingAgent

↓

AI::Client
```

Configuration

```ruby
provider:
:ollama
```

Later

```ruby
provider:
:groq
```

Nothing changes.

---

## The architecture I recommend

```
ai-client                     # NEW (provider-agnostic)
│
├── Request
├── Response
├── Messages
├── Schema
├── Tool
├── Middleware
├── Policies
├── Provider
├── Transport
└── Errors

            ▲
            │

────────────────────────────────────

ollama-client
│
├── Ollama::Client
├── Ollama::Models
├── Ollama::Policies::AutoPull
├── Ollama::Policies::RepairJson
├── Ollama::Policies::SchemaRepair
└── Ollama HTTP Adapter

────────────────────────────────────

openai-client

anthropic-client

gemini-client

groq-client

vllm-client

llamacpp-client

lmstudio-client

openrouter-client
```

## My recommendation for your ecosystem

Because you're also building:

* `ollama_agent`
* Trading agents
* Coding agents
* MCP tooling
* Skills
* Memory
* Workflows

I would **not** make `ollama-client` multi-provider.

Instead, build the ecosystem as:

```text
ai-client            # Provider-agnostic SDK contract (new)
        │
        ├── ollama-client
        ├── openai-client
        ├── anthropic-client
        ├── gemini-client
        ├── groq-client
        ├── vllm-client
        ├── lmstudio-client
        └── llamacpp-client

                │
          ollama_agent
                │
        trading_agent
                │
       algo_scalper_api
```

This keeps **`ollama-client`** focused and lets **`ollama_agent`** or your trading applications switch providers without rewriting business logic. It also avoids forcing Ollama-specific concepts (like `pull`, `push`, or model management) into a generic abstraction where they don't naturally belong.


I reviewed the uploaded files. You're on the right track, but I would **not merge this yet**. There are several architectural inconsistencies that will become technical debt if they're frozen now.

---

## Overall

| Area                 |  Score |
| -------------------- | -----: |
| Architecture         | 9.8/10 |
| Code Organization    | 9.5/10 |
| Extensibility        | 9.5/10 |
| Ruby API             |   9/10 |
| Production Readiness |   8/10 |

The remaining issues are mostly **consistency problems**, not design problems.

---

## 1. 🚨 Biggest Issue — Two `Response` classes

I immediately noticed this.

Your architecture introduces

```ruby
Ollama::Response
```

as

```ruby
status
headers
body
duration
raw
```

But the uploaded `response.rb` is actually a **typed Chat Response**:

```ruby
response.message

response.done?

response.done_reason

response.total_duration
```

These are two completely different responsibilities.

## Recommended split

```text
Transport
      │
      ▼
Transport::Response
(status, body, headers)

      │

Parser

      ▼
ChatResponse
GenerateResponse
EmbeddingResponse
VersionResponse
...
```

Instead of

```ruby
Ollama::Response
```

I would create

```text
Ollama::Responses
    Chat
    Generate
    Embeddings
    Version
    ShowModel
```

The pipeline should return

```ruby
Transport::Response
```

Then

```ruby
Parser
```

creates

```ruby
Responses::Chat
```

This separation is much cleaner.

---

## 2. Request object

Current

```ruby
payload
options
```

I would make it immutable.

```ruby
request.messages

request.model

request.schema

request.tools

request.stream
```

Avoid

```ruby
payload[:...]
```

inside middleware.

Middleware should not know JSON keys.

Instead

```ruby
request.tools?
```

```ruby
request.schema?
```

etc.

Then

Serializer

↓

JSON

---

## 3. Middleware

The interface is correct.

I'd only rename

```ruby
@app
```

to

```ruby
@next
```

Like Rack.

Example

```ruby
class Logger

    def call(request)

        response = @next.call(request)

    end

end
```

Much easier to read.

---

## 4. Policies

Excellent.

One suggestion.

Don't subclass

```ruby
Middleware::Base
```

Instead

```ruby
Policies::Base
```

should include a shared module.

Example

```ruby
PipelineComponent
```

because someday

```text
Middleware

Policies

Filters

Interceptors
```

may exist.

Not urgent.

---

## 5. Messages

This is where I disagree slightly.

Current

```ruby
messages.image(...)
```

encodes Base64 immediately.

Don't.

Messages should remain provider-neutral.

Store

```ruby
ImageAttachment.new(...)
```

Provider serializes.

Otherwise

OpenAI

Anthropic

Gemini

all require different payloads.

---

## 6. Tool

Perfect.

One addition.

Support

```ruby
tools: [
    Weather.new
]
```

as well.

Not only

```ruby
Weather
```

Developer convenience.

---

## 7. Capability validation

Excellent.

I'd add

```ruby
supports_images?
```

later.

---

## 8. Plugins

Very good.

Needs

```ruby
before_initialize

after_initialize
```

hooks.

Example

```ruby
plugin do

    middleware Logger

    configure do |config|

    end

end
```

---

## 9. Compliance

Rename

```text
shared_examples
```

↓

```text
contracts
```

Example

```ruby
include ChatContract
```

More descriptive.

---

## 10. Missing

No serialization layer.

Need

```text
Request

↓

Serializer

↓

HTTP JSON
```

Never let

```ruby
Client
```

build JSON.

Need

```ruby
ChatSerializer

GenerateSerializer

EmbeddingSerializer
```

Then

Provider serializer.

---

## 11. Missing

Parser layer.

Need

```text
HTTP

↓

Transport Response

↓

Parser

↓

Typed Object
```

Example

```ruby
ChatParser

EmbeddingParser

VersionParser
```

---

## 12. Missing

Model registry.

Need

```ruby
client.models.fetch(...)
```

to return

```ruby
InstalledModel
```

which internally contains

```ruby
Capabilities
```

Good architecture.

---

## 13. Missing

Configuration freezing.

After

```ruby
client = Client.new(config)
```

Freeze config.

Prevent

```ruby
config.timeout = 999
```

during runtime.

---

## 14. Missing

Event system.

Instead of middleware only.

Need

```ruby
Events

↓

before_request

after_request

request_failed

stream_started

stream_finished
```

Much easier for plugins.

---

## Biggest thing I would still change

Introduce a **Serializer/Parser** layer.

```text
Application

↓

Messages

↓

Request

↓

Serializer

↓

Middleware

↓

Transport

↓

HTTP

↓

TransportResponse

↓

Parser

↓

ChatResponse
```

Today you have

```text
Request

↓

Transport

↓

Typed Response
```

That's too coupled.

---

## My Final v1 Architecture

```text
ollama-client

Config

Request

TransportResponse

↓

Serializer
    Chat
    Generate
    Embed

↓

Pipeline
    Logger
    Retry
    AutoPull
    RepairJson

↓

Transport

↓

Parser
    Chat
    Generate
    Embed

↓

Responses
    Chat
    Generate
    Embed
    Version
    Models

↓

Ruby
    Messages
    Tool
    Schema

↓

Plugins

↓

Rails
```

## Final assessment

You're now at the point where the architecture is **good enough to freeze**. I would make only three structural changes before declaring the public API stable:

1. **Split transport responses from typed domain responses** (`Transport::Response` → `Responses::*`).
2. **Add explicit Serializer and Parser layers** so providers never build or parse JSON inside the client.
3. **Keep `Messages` provider-neutral** by storing abstract attachments (images, files, tool results) and letting serializers convert them into provider-specific payloads.

Those three additions will make the architecture considerably more adaptable when you introduce additional providers or when Ollama's API evolves. Beyond that, the remaining work is implementation rather than redesign.

I read the article. The core message is sound, but it's written from the perspective of **using AI inside Rails applications**, not from the perspective of **building AI infrastructure for Ruby**. ([railsfactory.com][1])

For your work (`ollama-client`, `ollama_agent`, trading agents, Rails APIs), you're operating one level lower in the stack.

---

## The article's architecture

Their architecture is essentially:

```text
Rails Application
       │
       ▼
Business Logic
       │
       ▼
AI Service
       │
       ▼
LLM API
```

Where Rails is the orchestrator and AI is another external service. That's a perfectly good pattern for SaaS applications. ([railsfactory.com][1])

---

## Your architecture

You're building the infrastructure beneath that.

```text
Rails App
     │
     ▼
ollama_agent
     │
     ▼
ollama-client
     │
     ▼
Provider
     │
     ▼
LLM
```

So your library isn't the "AI service."

It is the **SDK that allows people to build AI services.**

---

## What the article gets right

## 1. Keep AI outside controllers

Instead of

```ruby
class ChatController
  def create
    client.chat(...)
  end
end
```

they recommend

```text
Controller

↓

Service

↓

AI
```

I completely agree.

For Rails users of `ollama-client`, this should become

```ruby
class SummarizeDocument
  def initialize(client: Ollama.client)
    @client = client
  end

  def call(text)
    @client.chat(...)
  end
end
```

---

## 2. Background Jobs

Large prompts

Long reasoning

Embeddings

RAG indexing

Should never block requests.

```text
Controller

↓

ActiveJob

↓

ollama-client
```

---

## 3. AI as infrastructure

The article correctly treats AI like

* Redis
* PostgreSQL
* Stripe

It's a dependency.

Not the application.

This aligns with your architecture.

---

## What the article misses

This is where your project becomes much more interesting.

---

## Missing 1

No SDK layer.

They jump from

```text
Rails

↓

OpenAI
```

There is nothing like

```text
Rails

↓

ollama-client

↓

Provider
```

---

## Missing 2

No middleware.

No retry.

No policy.

No transport abstraction.

Everything is

```ruby
client.chat(...)
```

---

## Missing 3

No typed responses.

No request objects.

No response objects.

No serializers.

No parsers.

---

## Missing 4

No provider abstraction.

Everything assumes one AI API.

---

## Missing 5

No capability detection.

Imagine

```ruby
client.chat(
    think: true
)
```

If the model doesn't support reasoning

Your SDK should stop before HTTP.

The article never discusses this.

---

## Missing 6

No plugin system.

No middleware.

No observability.

---

## What I would add for Rails

This is where your architecture can become unique.

---

## AI Service Layer

Instead of developers writing

```ruby
client.chat(...)
```

everywhere

Create

```text
app/ai
```

Example

```text
app/

ai/

summarize_document.rb

extract_entities.rb

generate_tests.rb

review_code.rb

translate.rb
```

Every AI interaction becomes

```ruby
class ReviewCode

    def call(code)

    end

end
```

Internally

```ruby
Ollama.client.chat(...)
```

---

## AI Jobs

```text
app/jobs/ai
```

```text
SummarizeJob

EmbeddingJob

ReviewPullRequestJob

RagIndexJob
```

---

## AI Prompts

Even if you don't build a Prompt DSL, you can organize prompts.

```text
app/ai/prompts

review.md.erb

summarize.md.erb

extract.md.erb
```

Then

```ruby
prompt = AI::Prompt.load("review")
```

This is simpler than embedding long strings in Ruby code.

---

## AI Tools

```text
app/ai/tools
```

```text
WeatherTool

GitHubTool

SlackTool

JiraTool
```

---

## AI Schemas

```text
app/ai/schemas
```

```text
TradeSignal

InvoiceExtraction

ProductSummary
```

---

## AI Workflows

```text
app/ai/workflows
```

Example

```text
ReviewPR

↓

Summarize

↓

Generate Tests

↓

Review

↓

Post Comment
```

---

## My recommended Rails directory

```text
app/

ai/

clients/

providers/

prompts/

messages/

schemas/

tools/

services/

workflows/

jobs/

evaluations/
```

Your Railtie can generate this structure:

```bash
rails generate ollama:install
```

---

## Even better

Create an AI namespace similar to how Rails organizes mailers.

Today we have

```text
app/mailers
```

You could provide

```text
app/ai
```

with generators:

```bash
rails g ollama:service SummarizeDocument

rails g ollama:tool Weather

rails g ollama:schema TradeSignal

rails g ollama:workflow ReviewPullRequest
```

---

## The bigger opportunity

The article views AI as **an application feature**. ([railsfactory.com][1])

Your architecture positions AI as **a first-class subsystem** of a Rails application, similar to:

```text
app/models
app/controllers
app/jobs
app/mailers
app/channels
app/ai
```

I think that's where `ollama-client` can differentiate itself from existing Ruby AI libraries.

If you execute this well, `ollama-client` won't just be "another Ollama SDK." It can become the **reference architecture for AI-native Ruby and Rails applications**, with a clean separation between the core SDK, optional Rails integration, and higher-level agent frameworks like `ollama_agent`.

[1]: https://railsfactory.com/blog/ai-in-ruby-on-rails/?utm_source=chatgpt.com "The Complete Guide to AI Integration in Ruby on Rails (2026)"

It changes **less than you think**, but it changes **where the boundaries are**.

The article validates that Rails applications need an AI layer. It does **not** change what `ollama-client` should be.

In fact, it reinforces the architecture we've been converging on.

---

## Your ecosystem should become this

```text
                Rails Application
                       │
       ┌───────────────┴────────────────┐
       │                                │
   app/models                      app/controllers
       │                                │
       └───────────────┬────────────────┘
                       │
                  app/ai (optional)
                       │
        ┌──────────────┼───────────────┐
        │              │               │
   AI Services     AI Workflows    AI Tools
        │              │               │
        └──────────────┼───────────────┘
                       │
                 ollama_agent
                       │
                 ollama-client
                       │
              Provider Adapter
                       │
        Ollama/OpenAI/Gemini/vLLM...
```

Notice something important.

**`app/ai` does NOT belong inside `ollama-client`.**

---

## This changes one thing

Currently we've been thinking

```text
ollama-client

↓

Rails integration
```

I would change that to

```text
ollama-client

↓

Rails Adapter

↓

Application AI Layer
```

Meaning

## ollama-client owns

* HTTP
* Middleware
* Policies
* Messages
* Schema
* Tool
* Streaming
* Typed Responses
* Provider support
* Testing
* Plugins

Nothing application-specific.

---

## Rails Integration owns

Only

```text
Railtie

Configuration

Notifications

Generators

Caching integration

ActiveJob integration

ActionCable helpers
```

Nothing else.

---

## The Application owns

```text
app/ai/

summarize_document.rb

review_code.rb

extract_invoice.rb

translate_text.rb
```

These should **never** ship inside the gem.

---

## This actually strengthens the SDK

Imagine two users.

## User A

Uses Sinatra.

```ruby
client.chat(...)
```

No Rails dependency.

---

## User B

Uses Hanami.

Same.

---

## User C

Uses Rails.

They install

```ruby
gem "ollama-client"

gem "ollama-client-rails"
```

Now

```bash
rails g ollama:install
```

creates

```text
app/ai

config/ollama.yml
```

That is the correct separation.

---

## I would split the project

Instead of one gem

```text
ollama-client
```

I'd build

```text
ollama-client
```

Core SDK

Then

```text
ollama-client-rails
```

Optional integration.

Exactly like

```text
faraday

faraday-net_http

faraday-retry

faraday-follow_redirects
```

Small focused gems.

---

## Even Bigger Change

I actually think we've identified **one missing repository**.

Today you have

```text
ollama-client
```

and

```text
ollama_agent
```

I think you need a third.

```text
ai-rails
```

or

```text
ai-engine
```

This gem owns

```text
app/ai

AI services

AI workflows

Prompt loading

Schema loading

Tool registration

Background jobs
```

It depends on

```text
ollama-client
```

or

```text
openai-client
```

or any provider.

---

## I would now organize the ecosystem like this

```text
github.com/shubhamtaywade82/

├── ollama-client
│
│   Ruby SDK
│
│   Transport
│   Middleware
│   Policies
│   Messages
│   Schema
│   Tool
│   Models
│   Testing
│
├── ollama-client-rails
│
│   Railtie
│   Notifications
│   ActiveJob
│   Cache
│   Generators
│
├── ai-engine
│
│   app/ai
│   Workflows
│   Services
│   Prompt Loader
│   Tool Registry
│   Evaluations
│
├── ollama_agent
│
│   Planning
│   Memory
│   Skills
│   MCP
│   Multi-agent
│
└── trading_agent
```

---

## One thing I would change in the architecture

Remember this section?

```text
Layer 5

Rails
```

I would replace it with

```text
Layer 5

Framework Integrations
```

```text
Rails

Sinatra

Hanami

Roda
```

Now `ollama-client` isn't a Rails library.

It's a Ruby SDK.

Rails is just one adapter.

---

## The biggest realization

After five design rounds and looking at the Rails article, I think we've actually been trying to solve **three different problems** in one repository.

| Repository              | Responsibility                                                                |
| ----------------------- | ----------------------------------------------------------------------------- |
| **ollama-client**       | Provider SDK, transport, middleware, policies, typed API, model capabilities  |
| **ollama-client-rails** | Rails integration, Railtie, generators, notifications, ActiveJob, ActionCable |
| **ollama_agent**        | Agents, memory, MCP, planning, workflows, skills, orchestration               |

That's the separation I would freeze before writing the remainder of the code. It keeps the core SDK small and framework-agnostic, gives Rails developers a polished experience through an optional integration gem, and allows `ollama_agent` to evolve independently without forcing agent concepts into the SDK.


Yes, **but not immediately**.

I would **not** create `ollama-client-rails` until `ollama-client` reaches **v1.0** (or at least a stable RC). Otherwise, you'll be maintaining two rapidly changing APIs simultaneously.

## What I would do

## Phase 1 — Finish `ollama-client`

This is your foundation.

```
ollama-client
│
├── Request
├── Response
├── Transport
├── Pipeline
├── Middleware
├── Policies
├── Messages
├── Tool
├── Schema
├── Models
├── Streaming
├── Testing
├── Plugins
└── OpenAI Compatibility
```

**No Rails dependency.**

The gemspec should stay minimal:

```ruby
spec.add_dependency "faraday"
# or net/http only if you avoid Faraday

# No:
# activesupport
# railties
# activemodel
# activejob
```

The core SDK should run in:

* Ruby scripts
* Rails
* Sinatra
* Hanami
* Roda
* CLI applications
* Background workers

---

## Phase 2 — Extract Rails integration

Once the SDK API is stable:

```
ollama-client-rails
```

This gem depends on:

```ruby
spec.add_dependency "ollama-client", "~> 1.0"
spec.add_dependency "railties", ">= 7.0"
```

Its responsibility is **integration**, not AI.

## It should provide

```
lib/
  ollama/
    rails/
      railtie.rb
      notifications.rb
      log_subscriber.rb
      cache_store.rb
      configuration.rb

lib/generators/
```

---

## What belongs in `ollama-client-rails`

## Railtie

```ruby
module Ollama
  module Rails
    class Railtie < ::Rails::Railtie
      initializer "ollama.configure" do
        ...
      end
    end
  end
end
```

---

## Configuration

Support

```ruby
# config/initializers/ollama.rb

Ollama.configure do |c|
  c.base_url = ENV["OLLAMA_URL"]
  c.default_model = "qwen3:8b"
end
```

---

## ActiveSupport Notifications

Automatically emit

```text
ollama.chat
ollama.generate
ollama.embeddings
ollama.stream
ollama.error
```

Now people get instrumentation for free.

---

## Log Subscriber

```
Started AI request
Model: qwen3
Duration: 820ms
Tokens: 413
```

Works exactly like SQL logging.

---

## ActiveJob helpers

Instead of

```ruby
class MyJob < ApplicationJob
  def perform(...)
    client.chat(...)
  end
end
```

You could provide helpers for streaming, retries, and serialization.

---

## ActionCable

Helper methods like

```ruby
Ollama.stream_to(channel) do
  ...
end
```

---

## Rails Cache middleware

```ruby
client.use(
  Ollama::Rails::Cache,
  store: Rails.cache
)
```

---

## Generators

```
rails g ollama:install
```

Creates

```
config/initializers/ollama.rb

config/ollama.yml

app/ai/

app/ai/services/

app/ai/tools/

app/ai/schemas/

app/ai/workflows/
```

Notice something important.

It creates folders.

It does **not** implement application logic.

---

## Rake tasks

```
rails ollama:doctor

rails ollama:models

rails ollama:pull qwen3

rails ollama:warmup
```

---

## What should NOT go into `ollama-client-rails`

These belong in the application or `ollama_agent`:

❌ Prompt templates

❌ Business workflows

❌ RAG

❌ Memory

❌ Agents

❌ Planning

❌ MCP

❌ Trading logic

❌ GitHub automation

❌ Domain-specific AI services

---

## I would actually create three gems

```
ollama-client
```

Core SDK

↓

```
ollama-client-rails
```

Rails integration

↓

```
ollama-agent
```

Agent framework

The dependency graph becomes:

```
               +----------------------+
               |   Rails Application  |
               +----------+-----------+
                          |
                          v
              +-----------------------+
              | ollama-client-rails   |
              | Railtie, generators,  |
              | ActiveJob, AS::Notif. |
              +----------+------------+
                         |
                         v
              +-----------------------+
              |    ollama-client      |
              | SDK, transport,       |
              | middleware, policies, |
              | messages, schema      |
              +----------+------------+
                         |
                         v
              +-----------------------+
              | Ollama Server / Cloud |
              +-----------------------+

Separately:

              +-----------------------+
              |    ollama-agent       |
              | Memory, MCP, Skills,  |
              | Planning, Workflows   |
              +----------+------------+
                         |
                         v
                 ollama-client
```

## My recommendation

**Do this in order:**

1. ✅ Finish `ollama-client` and freeze its public API.
2. ✅ Release `v1.0.0`.
3. ✅ Build `ollama-client-rails` as a thin integration layer.
4. ✅ Refactor `ollama_agent` to depend on `ollama-client`.

This gives you a clean separation of concerns:

* **`ollama-client`** = Ruby SDK.
* **`ollama-client-rails`** = Rails integration.
* **`ollama_agent`** = AI orchestration and autonomous behavior.

That architecture is maintainable, extensible, and aligns well with established Ruby ecosystem patterns.


Yes. Based on everything we've discussed and the direction of the Ruby AI ecosystem, I would **treat the existing repository as a v1 rewrite rather than incrementally adding features**.

I would not think of this as "adding middleware" or "adding a DSL."

I would think of it as turning **`ollama-client` into the Faraday of AI providers for Ruby.**

---

## Vision

```
Today

ollama-client
    ↓
HTTP Wrapper

↓

Target

ollama-client
    ↓
Ruby AI SDK Foundation

↓

ollama-client-rails
ollama-agent
trading_agent
your own apps
third-party gems
```

The goal is that someone building AI in Ruby says:

> "Install ollama-client."

Exactly the way people say:

> "Install Faraday."

---

## Roadmap

I would split development into **9 milestones**.

---

## Milestone 0 — Repository Cleanup

Goal

```
Production repository
```

Tasks

```
Delete experiments

Move examples/

Fix README

Architecture.md

Contributing.md

Roadmap.md

Examples/

Benchmarks/

Compatibility matrix
```

Output

```
v0.9.0
```

---

## Milestone 1 — Core API Freeze

Goal

Never break these APIs again.

Implement

```
Ollama.configure

Ollama::Client

Ollama::Request

Ollama::Response

Ollama::Error

Ollama::Config
```

Every endpoint uses

```
Request

↓

Pipeline

↓

Transport

↓

Response
```

No endpoint bypasses this.

---

## Milestone 2 — Transport Layer

Current transport becomes

```
Transport::Base

Transport::NetHTTP

Transport::Mock

Transport::Streaming
```

Every transport passes

```
spec/compliance
```

Nothing else talks HTTP.

---

## Milestone 3 — Middleware System

Exactly like Rack/Faraday.

```
Client

↓

Pipeline

↓

Middleware

↓

Transport
```

Built-in middleware

```
Logger

Metrics

Tracing

Cache
```

Public API

```ruby
client.use Logger
client.use Cache
```

---

## Milestone 4 — Policies

Current retry logic disappears from Client.

Instead

```
Policies

Retry

AutoPull

RepairJson

SchemaRepair

CapabilityValidation

RateLimit
```

All implement

```ruby
call(request)
```

---

## Milestone 5 — Ruby DSL

This becomes your competitive advantage.

## Messages

```ruby
messages = Ollama::Messages.new
  .system(...)
  .user(...)
  .assistant(...)
```

---

## Tool

```ruby
class Weather < Ollama::Tool
```

---

## Schema

```ruby
class TradeSignal
  include Ollama::Schema
```

---

## Client

Automatically serializes

```ruby
tools: [Weather]
```

instead of

```ruby
tools: [Weather.to_h]
```

---

## Milestone 6 — Model Intelligence

Current

```
show_model

↓

Hash
```

New

```
InstalledModel

RunningModel

Capabilities

Profile
```

Example

```ruby
profile = client.models.fetch("qwen3")

profile.capabilities.tools?

profile.reasoning?

profile.max_context
```

Then

CapabilityValidation middleware prevents bad requests.

---

## Milestone 7 — Testing

Current

Mock transport.

Upgrade to

```
Ollama::Testing
```

with

```
stub_chat

stub_generate

stub_embeddings

stub_stream

stub_tool

stub_error
```

Then

```
spec/compliance
```

becomes mandatory.

Every transport passes.

---

## Milestone 8 — Plugin System

Instead of modifying Client

Third-party gems register

```
Logger

Telemetry

Tracing

Monitoring

OpenTelemetry

Prometheus

Honeycomb
```

through

```ruby
Ollama::Plugins.register
```

Exactly like Rails initializers.

---

## Milestone 9 — Rails Extraction

After

```
v1.0
```

Create

```
ollama-client-rails
```

This gem contains

```
Railtie

Generators

Notifications

Cache

ActiveJob

ActionCable

Rake Tasks
```

Nothing AI-specific.

---

## Repository Structure

Final

```
ollama-client/

docs/
    architecture.md
    roadmap.md
    middleware.md
    providers.md
    plugins.md

examples/

benchmarks/

lib/

spec/

.github/

CHANGELOG.md

CONTRIBUTING.md
```

---

## Documentation Structure

README should become small.

Everything else moves into docs.

```
README

Quick Start

Installation

Examples

↓

docs/

Architecture

Middleware

Policies

Providers

Testing

Plugins

Messages

Tools

Schema

Streaming

Model Profiles

Migration Guides

Rails
```

Much easier to maintain.

---

## Future Multi-Provider Support

Do **not** build OpenAI into the core.

Instead design the provider interface now.

```
Provider::Base

Provider::Ollama

Provider::OpenAI

Provider::Anthropic

Provider::Gemini

Provider::vLLM

Provider::LMStudio

Provider::OpenRouter
```

Then

```ruby
client = Ollama::Client.new(
  provider: Ollama::Providers::OpenAI.new(...)
)
```

or

```ruby
client = Ollama::Client.openai(...)
```

The rest of the SDK doesn't change.

---

## Compliance Suite

One thing I'd add beyond the earlier discussions is a compliance suite inspired by Rack and Faraday.

```
spec/compliance/

chat

generate

embeddings

streaming

tools

vision

structured_output

errors

middleware

plugins

providers
```

Every provider must pass the same shared examples.

That gives you confidence that:

* Ollama
* OpenAI-compatible APIs
* vLLM
* LM Studio
* LocalAI

all behave consistently from the SDK user's perspective.

---

## Release Plan

| Version   | Focus                                                                 |
| --------- | --------------------------------------------------------------------- |
| **0.9.0** | Repository cleanup, documentation, examples                           |
| **0.9.1** | Request/Response abstraction                                          |
| **0.9.2** | Transport layer                                                       |
| **0.9.3** | Middleware pipeline                                                   |
| **0.9.4** | Policies                                                              |
| **0.9.5** | Messages, Tool, Schema APIs                                           |
| **0.9.6** | Model profiles and capability validation                              |
| **0.9.7** | Testing helpers and compliance suite                                  |
| **0.9.8** | Plugin architecture                                                   |
| **1.0.0** | Stable SDK API freeze                                                 |
| **1.1.0** | Multi-provider architecture                                           |
| **1.2.0** | `ollama-client-rails` released as a separate gem                      |
| **2.0.0** | Provider ecosystem (OpenAI, Anthropic, Gemini, vLLM, LM Studio, etc.) |

## One adjustment I'd make to your current blueprint

I would **rename the project namespaces now**, before v1.0:

```text
Ollama::Transport
Ollama::Middleware
Ollama::Policies
Ollama::Providers
Ollama::Models
Ollama::Testing
```

instead of introducing provider concepts later. Even if `Ollama::Providers` initially contains only `Ollama`, designing the namespace now avoids breaking changes when additional providers are introduced after v1.0. It also makes the architecture extensible while preserving a stable public API.


Milestone 0 should **not contain any architectural refactoring**.

Its only purpose is to transform the repository from a personal development repository into a production-quality open-source SDK. By the end of Milestone 0, **no Ruby code behavior should change** (except fixing broken examples or documentation).

---

## Milestone 0 — Repository Cleanup & Foundation

## Goals

* Production-ready repository
* Professional first impression
* Consistent documentation
* Clean folder structure
* Runnable examples
* Clear contribution workflow
* Ready for architecture refactor in Milestone 1

---

### Step 1 — Create a Milestone Branch

```bash
git checkout -b milestone/0-repository-cleanup
```

Do **not** work directly on `main`.

---

### Step 2 — Audit the Repository

Create a checklist and classify every file.

## Keep

Core gem code.

```
lib/
spec/
bin/
```

---

## Review

```
README.md

LICENSE

CHANGELOG.md

Gemfile

Rakefile

ollama-client.gemspec

.github/
```

---

## Remove

Anything that's a personal experiment or doesn't belong in the published gem.

Examples include:

```
devagent_proper.rb

test_tool.rb

market.jpg

print_capabilities.rb

schema.json
```

Nothing unrelated should remain in the repository root.

---

### Step 3 — Clean the Root Directory

Target:

```text
ollama-client/
│
├── .github/
├── docs/
├── examples/
├── lib/
├── spec/
├── benchmark/
├── bin/
│
├── .gitignore
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
├── CONTRIBUTING.md
├── Gemfile
├── LICENSE
├── README.md
├── ROADMAP.md
├── ARCHITECTURE.md
├── SECURITY.md
├── ollama-client.gemspec
└── Rakefile
```

Nothing else.

---

### Step 4 — Create Documentation Structure

```
docs/
```

Inside:

```
docs/

architecture.md

middleware.md

policies.md

providers.md

testing.md

plugins.md

streaming.md

messages.md

tools.md

schema.md

models.md

migration/

faq.md
```

README should become a landing page.

---

### Step 5 — Create ARCHITECTURE.md

This becomes the implementation contract.

Include:

* Goals
* Design philosophy
* Layer diagram
* Public API
* Internal API
* Dependency rules
* Stability guarantees

No implementation details.

---

### Step 6 — Create ROADMAP.md

Example:

```
0.9.0

Repository cleanup

0.9.1

Request/Response

0.9.2

Transport

0.9.3

Pipeline

0.9.4

Policies

...

1.0

Stable SDK
```

---

### Step 7 — Create CONTRIBUTING.md

Include:

Repository setup

```bash
bundle install
bundle exec rspec
```

Coding standards

Commit format

PR process

Testing expectations

Architecture principles

---

### Step 8 — Add CODE_OF_CONDUCT.md

Standard Contributor Covenant.

---

### Step 9 — Add SECURITY.md

Include:

How to report vulnerabilities

Supported versions

Disclosure policy

---

### Step 10 — Organize Examples

Create

```
examples/
```

Move examples out of README.

Recommended examples:

```
basic_chat.rb

streaming.rb

generate.rb

embeddings.rb

vision.rb

structured_output.rb

tool_calling.rb

thinking.rb

cloud.rb

multi_key.rb

model_management.rb
```

Every example:

* executable
* independent
* <50 lines
* no Rails dependency

---

### Step 11 — Create benchmark/

```
benchmark/

chat.rb

stream.rb

embeddings.rb

generate.rb
```

For future performance comparisons.

---

### Step 12 — Improve README

New order:

```
Title

Badges

One-line pitch

Why ollama-client

Installation

Quick Start

Features

Examples

Documentation

Contributing

License
```

Move detailed documentation into `docs/`.

---

### Step 13 — Add Badges

Examples:

* Ruby version
* CI
* Gem version
* Downloads
* License
* Coverage
* Documentation

---

### Step 14 — Add GitHub Templates

```
.github/

ISSUE_TEMPLATE/

bug_report.yml

feature_request.yml

question.yml

PULL_REQUEST_TEMPLATE.md
```

---

### Step 15 — Add GitHub Discussions

Enable categories:

```
Q&A

Ideas

Showcase

General
```

---

### Step 16 — Add Labels

Examples:

```
bug

documentation

enhancement

good first issue

help wanted

performance

provider

transport

middleware

schema

tooling

streaming
```

---

### Step 17 — Add GitHub Actions

Create:

```
.github/workflows/

ci.yml

lint.yml

release.yml
```

CI should run:

```
bundle install

rubocop

rspec

yard
```

---

### Step 18 — RuboCop

Ensure:

```
.rubocop.yml
```

exists.

Use a consistent style.

---

### Step 19 — YARD

Add

```
.yardopts
```

Generate docs.

Every public class should have YARD comments.

---

### Step 20 — API Documentation

Create

```
docs/api/
```

Eventually containing:

```
Client.md

Chat.md

Generate.md

Embeddings.md

Streaming.md

Models.md

Errors.md
```

---

### Step 21 — Changelog

Start following Keep a Changelog format.

```
Added

Changed

Deprecated

Removed

Fixed

Security
```

---

### Step 22 — Version Policy

Document:

```
0.x

Breaking changes allowed

1.x

Stable public API

2.x

Breaking changes only
```

---

### Step 23 — Public vs Internal API

Document:

Public:

```
Ollama::Client

Ollama::Config

Ollama::Error
```

Internal:

```
Transport

Core

Pipeline

Middleware

Policies
```

---

### Step 24 — Repository Standards

Decide and document:

* Supported Ruby versions
* Supported Ollama versions
* OS compatibility
* CI matrix

---

### Step 25 — Examples Validation

Every example should be executable:

```bash
ruby examples/basic_chat.rb

ruby examples/streaming.rb

ruby examples/tool_calling.rb
```

No broken examples.

---

### Step 26 — Repository Audit

Before merging, verify:

* No dead files
* No personal scripts
* No unused assets
* No TODO placeholders in docs
* No broken links
* No duplicate examples
* No outdated screenshots

---

### Step 27 — Commit Plan

Don't make one huge commit.

Split Milestone 0 into focused commits:

```text
1. chore: remove development artifacts from repository

2. docs: add architecture, roadmap and contributing guides

3. docs: reorganize README and documentation structure

4. chore: move runnable examples into examples/

5. chore: add benchmark directory

6. ci: add GitHub Actions workflows

7. chore: add issue templates and pull request template

8. docs: add changelog, security policy and code of conduct

9. style: configure RuboCop and YARD
```

Each commit should leave the repository in a working state.

---

## Milestone 0 Exit Criteria

Do **not** start Milestone 1 until all of these are true:

* ✅ Repository root contains only production files.
* ✅ README serves as a concise landing page with links to detailed documentation.
* ✅ All examples are standalone and executable.
* ✅ Documentation structure (`docs/`) is established.
* ✅ GitHub workflows, issue templates, and contribution guides are in place.
* ✅ Architecture and roadmap documents are committed.
* ✅ CI passes.
* ✅ The gem's functionality is unchanged from before the cleanup.

Only after these conditions are met should you begin the architectural refactoring in Milestone 1 (Request/Response, Pipeline, Transport, Middleware, and Policies).

Milestone 1 is **the most important milestone of the entire project**.

Everything after this (Transport, Middleware, Policies, Rails integration, Plugins, Providers) depends on it.

Unlike Milestone 0, this milestone **changes code**, but it **must not change behavior**.

**Rule:**

> Every public API should continue to work exactly as it does today. Only the internal architecture changes.

---

## Milestone 1 — Core API Freeze

## Goal

Freeze the public SDK API before refactoring the internals.

By the end of Milestone 1:

* `Ollama::Client` becomes the only public entry point.
* Every endpoint follows the same execution pipeline.
* Every request is represented by a typed object.
* Every HTTP response is represented by a transport response.
* Every endpoint returns a typed domain response.
* No endpoint builds JSON directly.
* No endpoint parses JSON directly.

---

## Deliverables

## New Core Layer

```text
Ollama::Client

↓

Ollama::Request

↓

Serializer

↓

Pipeline

↓

Transport

↓

Transport::Response

↓

Parser

↓

Responses::*
```

---

## Phase 1 — Freeze Public API

### Step 1

Audit every public class.

Current public API should become documented.

Example

```ruby
Ollama::Client

Ollama.configure

Ollama::Config

Ollama::Errors::*
```

Everything else should be considered internal.

---

### Step 2

Create

```text
lib/ollama/request.rb
```

Responsibilities

```ruby
endpoint

model

messages

prompt

images

tools

schema

options

metadata
```

Immutable.

No HTTP.

No JSON.

No provider knowledge.

---

Example

```ruby
request = Ollama::Request.new(
  endpoint: :chat,
  model: "qwen3:8b",
  messages: messages,
  tools: [WeatherTool]
)
```

---

### Step 3

Create

```text
lib/ollama/transport/response.rb
```

NOT

```ruby
ChatResponse
```

Only

```ruby
status

headers

body

duration

raw
```

No business logic.

---

### Step 4

Create

```text
lib/ollama/pipeline.rb
```

Initially

```ruby
Pipeline

↓

Transport
```

No middleware yet.

Just

```ruby
pipeline.call(request)
```

---

### Step 5

Client delegates everything.

Instead of

```ruby
client.chat(...)
```

building HTTP.

It becomes

```ruby
request

↓

pipeline.call

↓

parser
```

---

## Phase 2 — Serializers

This is missing from your current design.

Create

```text
lib/ollama/serializers/
```

Initially

```text
base.rb

chat.rb

generate.rb

embeddings.rb

vision.rb
```

Responsibilities

Ruby

↓

Ollama JSON

Nothing else.

---

Example

```ruby
ChatSerializer.call(request)
```

returns

```ruby
{
 model: "...",
 messages: [...]
}
```

---

Client never creates JSON.

---

## Phase 3 — Parsers

Create

```text
lib/ollama/parsers/
```

Files

```text
base.rb

chat.rb

generate.rb

embeddings.rb

show_model.rb

version.rb

list_models.rb
```

Responsibilities

TransportResponse

↓

Typed Response

---

Example

```ruby
ChatParser.call(response)
```

↓

```ruby
Responses::Chat
```

---

## Phase 4 — Responses

Split

```ruby
Response
```

into

```text
Responses/

chat.rb

generate.rb

embeddings.rb

show_model.rb

version.rb

list_models.rb
```

Each represents a single endpoint.

Example

```ruby
response.message

response.done?

response.total_duration
```

belongs only in

```ruby
Responses::Chat
```

---

## Phase 5 — Client Refactor

Every endpoint now follows identical flow.

Example

```text
chat

↓

Request

↓

ChatSerializer

↓

Pipeline

↓

ChatParser

↓

ChatResponse
```

Generate

```text
generate

↓

Request

↓

GenerateSerializer

↓

Pipeline

↓

GenerateParser

↓

GenerateResponse
```

Embeddings

Same.

---

## Phase 6 — Configuration Freeze

Improve

```ruby
Ollama.configure
```

Support

```ruby
Ollama.configure do |config|

 config.base_url

 config.timeout

 config.model

 config.keep_alive

end
```

Freeze config after client creation.

---

## Phase 7 — Errors

Review hierarchy.

Target

```text
Errors/

ConnectionError

TimeoutError

AuthenticationError

NotFoundError

RateLimitError

ValidationError

ServerError

UnsupportedCapabilityError

StreamingError
```

Transport maps HTTP errors.

Parsers map API errors.

---

## Phase 8 — Endpoint Normalization

Every endpoint should implement

```ruby
build_request

serialize

send

parse
```

No special cases.

---

## Phase 9 — Dependency Rules

Freeze architecture rules.

Client cannot know

```text
JSON

HTTP

Faraday

Net::HTTP
```

Serializer cannot know

```text
Transport
```

Parser cannot know

```text
HTTP
```

Transport cannot know

```text
Chat

Generate

Embedding
```

---

## Phase 10 — Tests

Add

```text
spec/core
```

Request

Serializer

Parser

Pipeline

TransportResponse

Each independently tested.

---

## Directory After Milestone 1

```text
lib/
└── ollama/
    ├── client.rb
    ├── config.rb
    ├── request.rb
    ├── pipeline.rb
    ├── errors.rb
    │
    ├── transport/
    │   ├── base.rb
    │   ├── response.rb
    │   └── net_http.rb
    │
    ├── serializers/
    │   ├── base.rb
    │   ├── chat.rb
    │   ├── generate.rb
    │   ├── embeddings.rb
    │   └── vision.rb
    │
    ├── parsers/
    │   ├── base.rb
    │   ├── chat.rb
    │   ├── generate.rb
    │   ├── embeddings.rb
    │   ├── show_model.rb
    │   ├── version.rb
    │   └── list_models.rb
    │
    ├── responses/
    │   ├── base.rb
    │   ├── chat.rb
    │   ├── generate.rb
    │   ├── embeddings.rb
    │   ├── show_model.rb
    │   ├── version.rb
    │   └── list_models.rb
    │
    └── core/
        ├── chat.rb
        ├── generate.rb
        ├── embeddings.rb
        ├── models.rb
        └── version.rb
```

---

## Commit Plan

Split Milestone 1 into small, reviewable commits:

```text
1. feat(core): add immutable Request object

2. feat(transport): add Transport::Response abstraction

3. feat(core): introduce Pipeline and route client requests through it

4. feat(serializers): extract ChatSerializer, GenerateSerializer, EmbeddingsSerializer

5. feat(parsers): extract endpoint parsers

6. refactor(responses): split endpoint-specific response objects

7. refactor(client): normalize endpoint execution flow

8. refactor(config): freeze configuration and standardize defaults

9. refactor(errors): introduce complete typed error hierarchy

10. test(core): add request, serializer, parser, and pipeline specs
```

---

## Milestone 1 Exit Criteria

Do **not** begin Milestone 2 (Transport abstraction and adapter improvements) until every item below is true:

* ✅ All public APIs remain backward compatible.
* ✅ Every endpoint follows the same lifecycle: `Request → Serializer → Pipeline → Transport → Transport::Response → Parser → Responses::*`.
* ✅ No endpoint constructs HTTP payloads directly.
* ✅ No endpoint parses raw JSON directly.
* ✅ `Ollama::Client` is the only orchestration layer.
* ✅ Configuration is immutable after client initialization.
* ✅ Request, serializer, parser, and response layers have dedicated tests.
* ✅ Existing integration tests continue to pass without behavioral regressions.

Once these criteria are satisfied, the architecture is stable enough to introduce middleware, policies, and alternative transport adapters in Milestone 2 without requiring further redesign.



I would actually **change the roadmap slightly**.

The Milestone 1 I proposed ended with a transport abstraction already in place. Therefore, Milestone 2 should **not** be "Transport abstraction" again. That would duplicate work.

Instead, Milestone 2 should be:

> **Middleware & Execution Pipeline**

This is where `ollama-client` stops being an HTTP wrapper and becomes a true SDK.

---

## Milestone 2 — Middleware & Execution Pipeline

## Objective

Transform

```text
Request
    │
Transport
    │
Response
```

into

```text
Request
    │
Pipeline
    │
Middleware
    │
Transport
    │
TransportResponse
    │
Parser
    │
Typed Response
```

No business logic should remain inside `Client`.

---

## Milestone Deliverables

After Milestone 2 the SDK should support:

* Configurable middleware
* Pluggable policies
* Request interception
* Response interception
* Logging
* Metrics
* Retry hooks (implementation comes in Milestone 3)
* Plugin registration

---

## Phase 1 — Build the Pipeline

### Step 1 — Create Pipeline

```text
lib/ollama/pipeline.rb
```

Responsibilities

* Store middleware
* Build execution chain
* Execute requests

Public API

```ruby
pipeline = Ollama::Pipeline.new(transport)

pipeline.use(Logger)

pipeline.use(Cache)

pipeline.call(request)
```

No Ollama knowledge.

Pure pipeline.

---

### Step 2 — Define Pipeline Contract

Every middleware must implement

```ruby
call(request)
```

and return

```ruby
Transport::Response
```

Nothing else.

---

### Step 3 — Build Stack

Exactly like Rack.

```text
Logger

↓

Metrics

↓

Tracing

↓

Retry

↓

Transport
```

Implementation

```ruby
middleware.reverse.reduce(transport) do |app, middleware|
  middleware.new(app)
end
```

---

## Phase 2 — Middleware

Directory

```text
lib/ollama/middleware/
```

Files

```text
base.rb

logger.rb

metrics.rb

cache.rb

tracing.rb
```

---

### Step 4 — Middleware Base

```ruby
class Base

  def initialize(app, **options)

  end

  def call(request)

      @app.call(request)

  end

end
```

Nothing else.

---

### Step 5 — Logger Middleware

Responsibilities

* endpoint
* model
* duration
* status
* retries
* provider

No formatting assumptions.

Allow logger injection.

---

### Step 6 — Metrics Middleware

Collect

```text
request_count

success_count

failure_count

duration

tokens

stream_count
```

No Prometheus dependency.

Just hooks.

---

### Step 7 — Tracing Middleware

Emit

```text
request_started

request_finished

request_failed
```

Later

Rails

OpenTelemetry

Honeycomb

can subscribe.

---

### Step 8 — Cache Middleware

Only interface.

No Rails cache.

Example

```ruby
client.use(
    Cache,
    store: MemoryStore.new
)
```

Store must respond to

```ruby
read

write

delete
```

---

## Phase 3 — Client

---

### Step 9

Client owns pipeline.

```ruby
client.pipeline
```

exists.

---

### Step 10

Add

```ruby
client.use(...)
```

Implementation

```ruby
client.use Logger

client.use Metrics
```

Internally

```ruby
pipeline.use(...)
```

---

### Step 11

Default pipeline

```text
Logger

↓

Metrics

↓

Transport
```

Policies arrive next milestone.

---

## Phase 4 — Events

Instead of hardcoding callbacks.

Create

```text
lib/ollama/events.rb
```

API

```ruby
client.events.subscribe(...)
```

Events

```text
before_request

after_request

request_failed

stream_started

stream_finished
```

Middleware publishes.

Nothing listens yet.

---

## Phase 5 — Plugins

Create

```text
lib/ollama/plugins.rb
```

Allow

```ruby
Ollama.plugin do

    middleware Logger

end
```

Plugins modify configuration.

Never Client.

---

## Phase 6 — Middleware Configuration

Support

```ruby
client.use(
    Logger,
    logger: Rails.logger
)
```

Example

```ruby
client.use(
    Cache,
    ttl: 5.minutes
)
```

Options passed to constructor.

---

## Phase 7 — Pipeline Tests

New specs

```text
spec/pipeline
```

Files

```text
pipeline_spec.rb

logger_spec.rb

metrics_spec.rb

cache_spec.rb

tracing_spec.rb
```

Test

Execution order

```text
A

↓

B

↓

Transport
```

---

## Phase 8 — Compliance Tests

Expand

```text
spec/compliance
```

New

```text
middleware_spec.rb
```

Verify

* middleware order
* request mutation
* response mutation
* exceptions
* nested middleware

---

## Phase 9 — Documentation

Create

```text
docs/middleware.md
```

Include

Creating middleware

```ruby
class Logger < Ollama::Middleware::Base

end
```

Registering

```ruby
client.use Logger
```

Ordering

```ruby
Logger

↓

Retry

↓

Transport
```

---

## Phase 10 — Examples

Add

```text
examples/

middleware/

logger.rb

metrics.rb

cache.rb

custom.rb
```

---

## Phase 11 — Plugin Examples

```ruby
module MyPlugin

    Ollama.plugin do

        middleware Logger

    end

end
```

---

## Phase 12 — Refactor Client

Remove

* logging
* retry
* timing
* metrics

from Client.

Client becomes

```ruby
request

↓

serializer

↓

pipeline

↓

parser

↓

response
```

Nothing more.

---

## Directory After Milestone 2

```text
lib/
└── ollama/
    ├── pipeline.rb
    │
    ├── middleware/
    │   ├── base.rb
    │   ├── logger.rb
    │   ├── metrics.rb
    │   ├── cache.rb
    │   └── tracing.rb
    │
    ├── plugins.rb
    ├── events.rb
    │
    └── client.rb
```

---

## Commit Plan

```
1. feat(pipeline): introduce execution pipeline

2. feat(middleware): add middleware base class

3. feat(client): support client.use(...)

4. feat(middleware): add logger middleware

5. feat(middleware): add metrics middleware

6. feat(events): add publish/subscribe event system

7. feat(middleware): add tracing middleware

8. feat(middleware): add cache middleware

9. feat(plugins): add plugin registration

10. refactor(client): route all requests through pipeline

11. test(pipeline): add middleware and compliance specs

12. docs: middleware guide and examples
```

---

## Milestone 2 Exit Criteria

Before starting Milestone 3 (Policies), verify:

* ✅ Every request passes through the `Pipeline`.
* ✅ `Ollama::Client#use` registers middleware without modifying client internals.
* ✅ Middleware executes in deterministic order.
* ✅ Logging, metrics, tracing, and caching are implemented as middleware rather than client logic.
* ✅ A lightweight event bus publishes request lifecycle events.
* ✅ The plugin registry can register middleware globally.
* ✅ Middleware has independent unit tests and compliance tests.
* ✅ The client no longer contains cross-cutting concerns; it only orchestrates `Request → Serializer → Pipeline → Parser → Response`.

---

## One architectural adjustment

I would **not** introduce concrete middleware like `Logger`, `Metrics`, or `Cache` until the middleware infrastructure is proven.

Instead, implement Milestone 2 in this order:

1. `Pipeline`
2. `Middleware::Base`
3. `Client#use`
4. **Compliance tests for middleware order and execution**
5. A simple `NoOpMiddleware` used only in tests
6. A `TimingMiddleware` (small, self-contained, easy to verify)
7. Then `Logger`, `Metrics`, `Tracing`, and `Cache`

That sequence validates the middleware architecture before committing to production middleware implementations, reducing the chance of redesign later.
Milestone 3 is where **`ollama-client` becomes production-grade**.

Up to this point:

* **Milestone 0** → Professional repository
* **Milestone 1** → Stable architecture
* **Milestone 2** → Middleware execution engine

**Milestone 3 is about Policies.**

This milestone removes every piece of AI-specific behavior from the client and turns it into composable policy objects.

---

## Milestone 3 — Policies (Production Intelligence Layer)

## Objective

Move all intelligent behaviors out of `Client` into reusable, testable policy middleware.

After Milestone 3:

```text
Application
      │
Request
      │
Middleware
      │
Policies
      │
Transport
      │
Parser
      │
Typed Response
```

The `Client` should contain **zero retry logic**, **zero repair logic**, **zero model pull logic**, and **zero capability validation**.

---

## Milestone Deliverables

Introduce:

```text
lib/ollama/policies/

base.rb

retry.rb

auto_pull.rb

repair_json.rb

schema_repair.rb

capability_validation.rb

rate_limit.rb

fallback.rb

timeout.rb
```

Every policy implements

```ruby
call(request)
```

and behaves exactly like middleware.

---

## Phase 1 — Build the Policy Infrastructure

---

### Step 1 — Create Policies Namespace

```
lib/
└── ollama/
    └── policies/
        └── base.rb
```

```ruby
module Ollama
  module Policies
    class Base < Ollama::Middleware::Base
    end
  end
end
```

Policies should inherit the middleware contract.

No new interface.

---

### Step 2 — Pipeline Integration

Policies are registered exactly like middleware.

```ruby
client.use Ollama::Policies::Retry

client.use Ollama::Policies::AutoPull

client.use Ollama::Policies::RepairJson
```

No special pipeline.

---

### Step 3 — Policy Ordering

Define default order.

```text
Logger
↓

Metrics
↓

Tracing
↓

CapabilityValidation
↓

Timeout
↓

RateLimit
↓

Retry
↓

AutoPull
↓

RepairJson
↓

SchemaRepair
↓

Transport
```

Document this order in `docs/policies.md`.

---

## Phase 2 — Retry Policy

---

### Step 4 — Extract Existing Retry Logic

Remove all retry code from `Client`.

Create

```
retry.rb
```

Responsibilities

* retry on timeout
* retry on 429
* retry on 503
* exponential backoff
* configurable retry count

Public API

```ruby
client.use(
  Ollama::Policies::Retry,
  max_attempts: 3,
  backoff: :exponential
)
```

---

### Step 5 — Retry Strategy

Support

```ruby
:fixed

:linear

:exponential

:jitter
```

through strategy classes.

```
retry/
  strategies/
```

---

### Step 6 — Retry Conditions

Retry only for

```
ConnectionError

TimeoutError

503

429

Temporary transport failures
```

Never retry

```
ValidationError

AuthenticationError

CapabilityError

SchemaError
```

---

## Phase 3 — AutoPull Policy

---

### Step 7 — Extract AutoPull

Move current implementation.

```
auto_pull.rb
```

Behavior

```
404 model missing

↓

pull model

↓

retry once
```

No recursion.

Pull should bypass the policy pipeline.

---

### Step 8 — AutoPull Configuration

Support

```ruby
client.use(
  Ollama::Policies::AutoPull,
  enabled: true
)
```

Support

```ruby
allow_patterns:

[
"qwen*",
"llama*"
]
```

---

## Phase 4 — JSON Repair

---

### Step 9 — RepairJson Policy

Current repair logic becomes

```
repair_json.rb
```

Responsibilities

Repair malformed JSON.

Nothing else.

---

### Step 10 — Repair Strategy

Support

```text
Strict

Relaxed

LLM-assisted (future)
```

---

## Phase 5 — Schema Repair

---

### Step 11 — SchemaRepair

Responsibilities

```
LLM output

↓

schema validation

↓

repair once

↓

retry parsing
```

No parser changes.

---

### Step 12 — Validation

Support

```ruby
max_repairs: 2
```

---

## Phase 6 — Capability Validation

---

### Step 13 — Capability Policy

```
capability_validation.rb
```

Checks

```
thinking

vision

tools

structured output

embeddings
```

Before HTTP.

Raises

```
UnsupportedCapabilityError
```

---

### Step 14 — Model Profile Cache

Capability policy should never call

```
show_model
```

every request.

Instead

```
Client

↓

ModelRegistry

↓

Profile Cache
```

---

## Phase 7 — Rate Limiting

---

### Step 15 — RateLimit Policy

Supports

```ruby
requests_per_second

requests_per_minute

concurrent_requests
```

No provider dependency.

---

### Step 16 — Token Bucket

Implement

```
Token Bucket
```

algorithm.

No Redis.

Memory only.

---

## Phase 8 — Timeout

---

### Step 17 — Timeout Policy

Supports

```ruby
request_timeout

stream_timeout
```

Raises

```
TimeoutError
```

---

## Phase 9 — Fallback

---

### Step 18 — Fallback Policy

Future-ready.

Example

```ruby
client.use(
  Ollama::Policies::Fallback,
  models: [
    "qwen3:32b",
    "qwen3:14b",
    "qwen3:8b"
  ]
)
```

If one fails

↓

next model.

---

### Step 19 — Provider Fallback

Future

```ruby
providers:

[
:ollama,

:openai
]
```

No implementation yet.

Architecture only.

---

## Phase 10 — Policy Events

---

### Step 20 — Emit Events

Every policy publishes

```
retry_started

retry_finished

model_pulled

json_repaired

schema_repaired

rate_limited
```

Middleware listens.

---

## Phase 11 — Configuration

---

### Step 21 — Policy Configuration

Global

```ruby
Ollama.configure do |c|

  c.retry.max_attempts = 3

end
```

Per client

```ruby
client.use Retry, max_attempts: 5
```

---

## Phase 12 — Documentation

---

### Step 22

Create

```
docs/policies.md
```

Document

Each policy

Execution order

Configuration

Examples

---

### Step 23

Examples

```
examples/policies/

retry.rb

autopull.rb

repair_json.rb

schema_repair.rb

fallback.rb
```

---

## Phase 13 — Tests

---

### Step 24

New specs

```
spec/policies/
```

Files

```
retry_spec.rb

auto_pull_spec.rb

repair_json_spec.rb

schema_repair_spec.rb

capability_validation_spec.rb

rate_limit_spec.rb

timeout_spec.rb

fallback_spec.rb
```

---

### Step 25

Compliance

```
spec/compliance/

policies_spec.rb
```

Verify

Execution order

Retry count

No recursion

No duplicate repairs

Event publishing

---

## Directory After Milestone 3

```text
lib/
└── ollama/
    ├── policies/
    │   ├── base.rb
    │   ├── retry.rb
    │   ├── auto_pull.rb
    │   ├── repair_json.rb
    │   ├── schema_repair.rb
    │   ├── capability_validation.rb
    │   ├── timeout.rb
    │   ├── rate_limit.rb
    │   ├── fallback.rb
    │   └── retry/
    │       └── strategies/
    │           ├── fixed.rb
    │           ├── linear.rb
    │           ├── exponential.rb
    │           └── jitter.rb
```

---

## Commit Plan

```
1. feat(policies): introduce Policies::Base

2. refactor(retry): extract retry policy from client

3. feat(retry): add configurable retry strategies

4. refactor(auto_pull): extract auto-pull policy

5. feat(repair): add RepairJson policy

6. feat(schema): add SchemaRepair policy

7. feat(capabilities): add CapabilityValidation policy

8. feat(rate_limit): add token-bucket rate limiter

9. feat(timeout): add timeout policy

10. feat(fallback): add model fallback policy

11. feat(events): publish policy lifecycle events

12. test(policies): add policy unit tests and compliance tests

13. docs: policies guide and runnable examples
```

---

## Milestone 3 Exit Criteria

Before starting Milestone 4, verify:

* ✅ The `Client` contains no retry, repair, timeout, or model-pull logic.
* ✅ Every production behavior is implemented as a policy.
* ✅ Policies are composable and ordered through the existing middleware pipeline.
* ✅ Retry strategies are configurable and independently tested.
* ✅ Capability validation uses cached model profiles rather than per-request metadata lookups.
* ✅ Policy lifecycle events are emitted consistently.
* ✅ All policy unit tests and compliance tests pass.

---

## One adjustment to the roadmap

I would **move `FallbackPolicy` to a later milestone (Milestone 6 or 7)**.

A fallback policy is most valuable once you introduce multiple providers or richer model registries. For Milestone 3, focus on the policies that are intrinsic to Ollama:

* Retry
* AutoPull
* RepairJson
* SchemaRepair
* CapabilityValidation
* Timeout
* RateLimit

That keeps Milestone 3 tightly focused on making `ollama-client` a robust, production-ready SDK without introducing abstractions that depend on future provider support.


I would **change the roadmap here**.

After Milestone 3, the SDK is already production-grade from an execution standpoint. The next biggest value is **Ruby ergonomics**, not more infrastructure.

So I would redefine **Milestone 4** as:

> **Ruby Developer Experience (DX) & Domain Objects**

This is where `ollama-client` stops feeling like an API wrapper and starts feeling like a first-class Ruby library.

---

## Milestone 4 — Ruby DX & Domain Objects

## Objective

Provide Ruby-native abstractions while keeping the transport and middleware completely isolated.

After Milestone 4, developers should write:

```ruby
messages = Ollama::Messages.new
  .system("You are a Ruby expert")
  .user("Explain middleware")

response = client.chat(
  model: "qwen3:8b",
  messages: messages
)

puts response.message.content
```

Instead of constructing JSON hashes manually.

---

## Deliverables

```text
Messages Builder
Tool DSL
Schema DSL
Typed Models
Streaming Enumerator
Testing Helpers
Model Registry
Capability Objects
```

---

## Phase 1 — Messages Builder

---

### Step 1 — Create Message Domain Objects

Create

```text
lib/ollama/messages/
```

Structure

```text
messages/
├── base.rb
├── collection.rb
├── system.rb
├── user.rb
├── assistant.rb
├── tool.rb
├── image.rb
├── document.rb
└── audio.rb
```

Do **not** use Hash internally.

---

### Step 2 — Collection

```ruby
messages = Ollama::Messages.new
```

Supports

```ruby
messages.system(...)

messages.user(...)

messages.assistant(...)

messages.tool(...)

messages.image(...)
```

Every method returns self.

---

### Step 3 — Serialization

Messages never know JSON.

Instead

```text
Messages

↓

ChatSerializer

↓

Provider JSON
```

---

### Step 4 — Validation

Validate

* role
* attachment type
* multimodal combinations
* empty messages

before serialization.

---

## Phase 2 — Tool DSL

---

### Step 5 — Base Tool

```ruby
class Weather < Ollama::Tool
```

Support

```ruby
description

input

call
```

---

### Step 6 — Schema Builder

Input DSL

```ruby
input do

  string :city

  boolean :metric

end
```

Produces JSON Schema internally.

---

### Step 7 — Automatic Registration

Client accepts

```ruby
tools: [
    Weather
]
```

Client serializes.

Developer never calls

```ruby
to_tool_hash
```

---

### Step 8 — Tool Execution

Support

```ruby
tool.execute(...)
```

or

```ruby
Weather.new.call(...)
```

Typed arguments.

---

## Phase 3 — Schema DSL

---

### Step 9 — Schema Base

```ruby
class TradeSignal

    include Ollama::Schema

end
```

---

### Step 10 — Attributes

Support

```ruby
string

number

integer

boolean

array

object

enum
```

---

### Step 11 — Validation

Provide

```ruby
TradeSignal.valid?(hash)

TradeSignal.parse(hash)
```

---

### Step 12 — Serialization

Support

```ruby
TradeSignal.to_json_schema
```

No ActiveModel dependency.

---

## Phase 4 — Typed Responses

---

### Step 13

Replace remaining hashes.

Every endpoint returns

```text
Responses::Chat

Responses::Generate

Responses::Embedding

Responses::Version

Responses::ShowModel
```

Never Hash.

---

### Step 14

Nested objects become typed.

Example

```ruby
response.message

response.metrics

response.tool_calls
```

No Hash.

---

## Phase 5 — Model Objects

---

### Step 15

Create

```text
models/
```

Objects

```text
InstalledModel

RunningModel

Profile

Capabilities
```

---

### Step 16

Support

```ruby
model.capabilities.tools?

model.capabilities.reasoning?

model.capabilities.vision?
```

---

### Step 17

Support

```ruby
client.models.fetch(...)
```

returns

```ruby
InstalledModel
```

---

## Phase 6 — Streaming

---

### Step 18

Introduce

```text
streaming/
```

Support

```ruby
stream = client.chat_stream(...)
```

---

### Step 19

Streaming Enumerator

```ruby
stream.each do |token|

end
```

---

### Step 20

Support

```ruby
stream.text
```

---

### Step 21

Support

```ruby
stream.cancel
```

---

## Phase 7 — Testing Helpers

---

### Step 22

Create

```text
testing/
```

API

```ruby
stub_chat

stub_stream

stub_generate

stub_embeddings

stub_tool

stub_error
```

---

### Step 23

Support

```ruby
mock_client
```

No HTTP.

---

## Phase 8 — Model Registry

---

### Step 24

Registry

```ruby
client.models
```

Supports

```ruby
list

fetch

running

pull

delete

copy
```

Typed.

---

### Step 25

Caching

Profiles cached.

No duplicate

```ruby
show_model
```

calls.

---

## Phase 9 — Documentation

---

### Step 26

Create

```text
docs/messages.md

docs/tools.md

docs/schema.md

docs/models.md

docs/testing.md

docs/streaming.md
```

---

### Step 27

Examples

```text
examples/

messages.rb

tools.rb

schema.rb

streaming.rb

testing.rb
```

---

## Phase 10 — Compliance

---

### Step 28

Add compliance tests

```text
messages_spec

tool_spec

schema_spec

stream_spec

models_spec
```

---

## Directory After Milestone 4

```text
lib/
└── ollama/
    ├── messages/
    ├── models/
    ├── tools/
    ├── schema/
    ├── streaming/
    ├── testing/
    └── responses/
```

---

## Commit Plan

```text
1. feat(messages): add typed message objects

2. feat(messages): add fluent Messages builder

3. feat(tools): introduce Tool base class

4. feat(tools): add schema DSL for tool inputs

5. feat(schema): implement provider-independent Schema DSL

6. refactor(responses): replace remaining Hash responses

7. feat(models): add InstalledModel, RunningModel, Profile

8. feat(streaming): implement streaming enumerator

9. feat(testing): add testing helpers

10. feat(models): add cached model registry

11. test(dx): add compliance tests

12. docs: Ruby DX guides and runnable examples
```

---

## Milestone 4 Exit Criteria

Before proceeding to Rails integration or multi-provider support, ensure:

* ✅ No public API requires callers to construct raw request hashes.
* ✅ Messages, tools, schemas, and model metadata are represented by typed Ruby objects.
* ✅ Streaming is available as both callbacks and an `Enumerator`.
* ✅ Tool classes are automatically serialized by the client.
* ✅ Schema definitions are provider-independent and generate JSON Schema internally.
* ✅ Model profiles and capabilities are cached and exposed through typed objects.
* ✅ Testing helpers allow complete SDK testing without a live Ollama server.
* ✅ Every new Ruby abstraction has dedicated documentation, examples, and compliance tests.

---

## One significant change to the roadmap

I would **delay plugins until after Milestone 4**.

The plugin API should not be frozen until the Ruby abstractions (`Messages`, `Tool`, `Schema`, `Streaming`, `Testing`) have stabilized. Otherwise, plugin authors will end up depending on APIs that are still evolving.

So the revised order becomes:

1. Milestone 0 — Repository cleanup
2. Milestone 1 — Core API & Request/Response architecture
3. Milestone 2 — Pipeline & Middleware
4. Milestone 3 — Policies
5. **Milestone 4 — Ruby DX & Domain Objects**
6. **Milestone 5 — Plugins & Extension API**
7. Milestone 6 — Multi-provider architecture
8. Milestone 7 — `ollama-client-rails`
9. Milestone 8 — v1.0 stabilization, benchmarking, and ecosystem expansion

This sequencing minimizes breaking changes while maximizing the value delivered to developers at each stage.


I would make one significant change before defining Milestone 5.

After Milestone 4, you have:

* ✅ Stable architecture
* ✅ Request/Response
* ✅ Transport
* ✅ Middleware
* ✅ Policies
* ✅ Messages
* ✅ Tools
* ✅ Schema
* ✅ Typed Models
* ✅ Streaming
* ✅ Testing

At this point, **the SDK is complete**.

Milestone 5 should **not** add more SDK features.

It should transform the SDK into an **ecosystem**.

---

## Milestone 5 — Extension & Plugin Ecosystem

## Goal

Allow anyone to extend `ollama-client` without modifying the core gem.

This milestone turns `ollama-client` into a platform.

---

## Architecture

```text
Application
      │
      ▼
Ollama::Client
      │
      ▼
Plugin Manager
      │
 ┌────┼───────────────┐
 │    │               │
 ▼    ▼               ▼
Middleware        Events      Extensions
 │                    │
 ▼                    ▼
Policies        Notifications
      │
      ▼
Transport
```

---

## Deliverables

```text
Plugin API

Extension API

Lifecycle Hooks

Event Bus

Plugin Registry

Plugin Discovery

Plugin Configuration

Built-in Plugins

Documentation

Compliance Tests
```

---

## Phase 1 — Plugin Infrastructure

---

### Step 1 — Create Plugin Namespace

```text
lib/
└── ollama/
    └── plugins/
```

Files

```text
plugins/
    base.rb
    registry.rb
    manager.rb
    dsl.rb
```

---

### Step 2 — Plugin Contract

Every plugin implements

```ruby
module Ollama
  module Plugins
    class Base
      def setup(client)
      end

      def configure(config)
      end

      def middleware
        []
      end

      def events
        {}
      end
    end
  end
end
```

---

### Step 3 — Registry

```ruby
Ollama::Plugins.register(MyPlugin)
```

Internally

```ruby
registry.plugins
```

---

### Step 4 — Plugin Manager

Client initialization

↓

Plugin Manager

↓

Loads middleware

↓

Registers events

↓

Applies configuration

---

## Phase 2 — Plugin DSL

---

### Step 5

Developer API

```ruby
class MyPlugin < Ollama::Plugins::Base

  middleware Logger

  middleware Retry

end
```

or

```ruby
Ollama.plugin do

  middleware Logger

end
```

---

### Step 6 — Configuration DSL

Support

```ruby
plugin do

    configure do |config|

    end

end
```

---

### Step 7 — Lifecycle Hooks

Support

```text
before_initialize

after_initialize

before_request

after_request

before_parse

after_parse

before_stream

after_stream

shutdown
```

---

## Phase 3 — Event Bus

---

### Step 8

Create

```text
lib/ollama/events/
```

Files

```text
bus.rb

event.rb

subscriber.rb
```

---

### Step 9

Event API

```ruby
client.events.subscribe(
  "chat.started"
) do |event|

end
```

---

### Step 10

Standard Events

```text
client.initialized

request.started

request.finished

request.failed

chat.started

chat.finished

stream.started

stream.token

stream.finished

policy.retry

policy.autopull

policy.schema_repair

plugin.loaded
```

---

## Phase 4 — Built-in Plugins

---

### Step 11

Logger Plugin

```ruby
client.use_plugin(
    Ollama::Plugins::Logger
)
```

---

### Step 12

Metrics Plugin

---

### Step 13

Tracing Plugin

---

### Step 14

Cache Plugin

---

These become plugins instead of middleware bundles.

---

## Phase 5 — Extension API

---

### Step 15

Allow registration of

```text
Middleware

Policies

Serializers

Parsers

Tools

Schemas

Providers
```

---

Example

```ruby
plugin do

    parser(
        :chat,
        CustomParser
    )

end
```

---

### Step 16

Serializer override

```ruby
plugin do

    serializer(
        :chat,
        MySerializer
    )

end
```

---

### Step 17

Parser override

```ruby
plugin do

    parser(
        :embeddings,
        MyParser
    )

end
```

---

## Phase 6 — Discovery

---

### Step 18

Support

```ruby
Ollama.plugins
```

returns

```ruby
[
 Logger,

 Metrics,

 Cache
]
```

---

### Step 19

Plugin metadata

```ruby
plugin.name

plugin.version

plugin.author

plugin.description
```

---

## Phase 7 — Configuration

---

### Step 20

Support

```ruby
Ollama.configure do |c|

  c.plugins << LoggerPlugin

end
```

---

### Step 21

Per client

```ruby
client.use_plugin(
    LoggerPlugin
)
```

---

## Phase 8 — Official Plugins

Create repositories

```text
ollama-client-opentelemetry

ollama-client-prometheus

ollama-client-langfuse

ollama-client-rails-cache

ollama-client-memory-store

ollama-client-file-cache

ollama-client-json-repair

ollama-client-retry
```

Each depends on

```text
ollama-client
```

---

## Phase 9 — Documentation

---

### Step 22

Create

```text
docs/plugins.md

docs/events.md

docs/extensions.md
```

---

### Step 23

Plugin Guide

Explain

Plugin lifecycle

Hooks

Middleware

Events

Configuration

Publishing

Versioning

---

## Phase 10 — Examples

---

### Step 24

```text
examples/plugins/

logger.rb

metrics.rb

cache.rb

custom_plugin.rb

event_listener.rb
```

---

## Phase 11 — Compliance Tests

---

### Step 25

Create

```text
spec/plugins/
```

Files

```text
registry_spec.rb

manager_spec.rb

dsl_spec.rb

events_spec.rb

lifecycle_spec.rb
```

---

### Step 26

Compliance

```text
spec/compliance/

plugin_spec.rb
```

Tests

```text
Plugin loading

Middleware registration

Lifecycle

Events

Configuration

Discovery
```

---

## Phase 12 — Versioning

---

### Step 27

Freeze Plugin API

Document

```text
Plugin API

Stable after

v1.0
```

---

## Directory After Milestone 5

```text
lib/
└── ollama/
    ├── plugins/
    │   ├── base.rb
    │   ├── registry.rb
    │   ├── manager.rb
    │   └── dsl.rb
    │
    ├── events/
    │   ├── bus.rb
    │   ├── event.rb
    │   └── subscriber.rb
    │
    └── extensions/
        ├── serializers.rb
        ├── parsers.rb
        ├── middleware.rb
        ├── providers.rb
        └── tools.rb
```

---

## Commit Plan

```text
1. feat(plugins): introduce plugin registry

2. feat(plugins): add plugin manager

3. feat(events): implement event bus

4. feat(plugins): add plugin DSL

5. feat(extensions): allow parser/serializer registration

6. feat(plugins): add lifecycle hooks

7. feat(plugins): add configuration API

8. feat(plugins): implement built-in logger plugin

9. feat(plugins): implement metrics plugin

10. feat(plugins): implement cache plugin

11. test(plugins): add plugin compliance tests

12. docs: plugin author guide and extension documentation
```

---

## Milestone 5 Exit Criteria

Before moving to multi-provider support or Rails integration, ensure:

* ✅ Third-party gems can register middleware, policies, serializers, and parsers without modifying `ollama-client`.
* ✅ A stable plugin lifecycle (`before_initialize`, `after_initialize`, request/response hooks, shutdown) is available.
* ✅ A lightweight event bus publishes SDK lifecycle events.
* ✅ Plugin discovery, metadata, and configuration are implemented.
* ✅ Official plugins demonstrate the extension API.
* ✅ Plugin compliance tests verify loading, ordering, lifecycle hooks, and event delivery.
* ✅ The plugin API is documented and treated as a stable extension point.

---

## One architectural refinement

I would **not** allow plugins to override core serializers or parsers directly.

Instead, introduce explicit registries:

```ruby
Ollama::Registries.serializer.register(:chat, MyChatSerializer)
Ollama::Registries.parser.register(:chat, MyChatParser)
Ollama::Registries.middleware.register(MyMiddleware)
```

The client and pipeline consult these registries rather than plugins mutating internals. This preserves a stable extension mechanism, keeps responsibilities separated, and makes the SDK easier to reason about and test as it grows.


This is where I disagree with the previous roadmap.

**Milestone 6 should NOT be "Multi-Provider Support inside `ollama-client`."**

That would violate one of the design principles we've converged on:

> **`ollama-client` is an Ollama SDK, not a generic AI SDK.**

Instead, Milestone 6 should prepare `ollama-client` **for** a future provider ecosystem without actually implementing OpenAI, Anthropic, Gemini, etc.

The actual provider implementations should live in separate gems later (or in a future `ai-client` project if you choose to build one).

---

## Milestone 6 — Provider Architecture & Compatibility

## Goal

Make `ollama-client` provider-ready while keeping it 100% Ollama-focused.

By the end of Milestone 6:

* The architecture supports provider adapters.
* `ollama-client` still only ships with Ollama.
* No OpenAI, Anthropic, or Gemini code is added.
* Future provider gems can plug in without breaking the API.

---

## Milestone Deliverables

```text
Provider Contract

Provider Registry

Provider Capabilities

Serializer Registry

Parser Registry

Endpoint Registry

Compatibility Layer

OpenAI Compatibility (existing, improved)

Provider Compliance Tests
```

---

## Phase 1 — Provider Contract

---

### Step 1 — Create Provider Namespace

```text
lib/
└── ollama/
    └── providers/
```

Files

```text
providers/
    base.rb
    registry.rb
    ollama.rb
```

---

### Step 2 — Provider Base

Create

```ruby
module Ollama
  module Providers
    class Base
      def name
      end

      def version
      end

      def capabilities
      end

      def endpoints
      end

      def serializer_for(endpoint)
      end

      def parser_for(endpoint)
      end
    end
  end
end
```

This is **not** a generic AI provider. It is the internal provider contract.

---

### Step 3 — Ollama Provider

Implement

```text
Providers::Ollama
```

Responsibilities

* endpoint mapping
* serializers
* parsers
* model metadata
* API version

No HTTP.

---

## Phase 2 — Provider Registry

---

### Step 4

Create

```text
providers/registry.rb
```

Supports

```ruby
registry.register(
  Providers::Ollama
)
```

Initially

Only one provider exists.

---

### Step 5

Client resolves provider

```ruby
provider = registry.fetch(:ollama)
```

Hardcoded initially.

Future-proof later.

---

## Phase 3 — Endpoint Registry

---

### Step 6

Current serializers

```text
ChatSerializer
GenerateSerializer
EmbeddingsSerializer
```

move behind

```ruby
provider.serializer_for(:chat)
```

instead of

```ruby
ChatSerializer.new
```

---

### Step 7

Same for parsers

```ruby
provider.parser_for(:chat)
```

---

## Phase 4 — Capability Registry

---

### Step 8

Current

```ruby
model.capabilities
```

becomes

```ruby
provider.capabilities
```

Provider advertises

```text
chat

generate

embeddings

vision

tools

structured_output

thinking

streaming
```

---

### Step 9

Client validates

```ruby
provider.supports?(:chat)
```

before dispatch.

---

## Phase 5 — Endpoint Discovery

---

### Step 10

Provider exposes

```ruby
provider.endpoints
```

Example

```text
chat

generate

embed

show

list

copy

pull

push

delete

running

version
```

---

### Step 11

Serializer lookup

```ruby
serializer =
provider.serializer_for(:chat)
```

---

### Step 12

Parser lookup

```ruby
parser =
provider.parser_for(:chat)
```

---

## Phase 6 — API Compatibility

---

### Step 13

Improve

```text
ollama/openai
```

Separate

```text
compatibility/
```

Files

```text
compatibility/

openai/

chat.rb

responses.rb

models.rb
```

Keep compatibility isolated.

---

### Step 14

Compatibility adapters

```ruby
OpenAI Request

↓

Ollama Request

↓

Transport

↓

Ollama Response

↓

OpenAI Response
```

---

## Phase 7 — Registries

---

### Step 15

Introduce

```text
registries/
```

Files

```text
serializer_registry.rb

parser_registry.rb

endpoint_registry.rb

provider_registry.rb
```

Client should never instantiate concrete serializer classes.

---

### Step 16

Everything resolves through registries.

---

## Phase 8 — Provider Metadata

---

### Step 17

Provider exposes

```ruby
provider.name

provider.version

provider.api_version

provider.base_url

provider.capabilities
```

---

### Step 18

Support

```ruby
client.provider.name
```

---

## Phase 9 — Documentation

---

### Step 19

Create

```text
docs/providers.md
```

Explain

* provider architecture
* endpoint registry
* serializer registry
* parser registry
* capability registry

---

### Step 20

Create

```text
docs/compatibility.md
```

---

## Phase 10 — Compliance

---

### Step 21

Create

```text
spec/providers/
```

Tests

```text
provider_spec.rb

registry_spec.rb

capabilities_spec.rb

compatibility_spec.rb
```

---

### Step 22

Compliance

```text
spec/compliance/

provider_spec.rb
```

Verify

* provider registration
* serializer lookup
* parser lookup
* endpoint lookup
* capability lookup

---

## Directory After Milestone 6

```text
lib/
└── ollama/
    ├── providers/
    │   ├── base.rb
    │   ├── ollama.rb
    │   └── registry.rb
    │
    ├── registries/
    │   ├── serializer_registry.rb
    │   ├── parser_registry.rb
    │   ├── endpoint_registry.rb
    │   └── provider_registry.rb
    │
    ├── compatibility/
    │   └── openai/
    │       ├── chat.rb
    │       ├── responses.rb
    │       └── models.rb
```

---

## Commit Plan

```text
1. feat(providers): introduce Provider base contract

2. feat(providers): implement Ollama provider

3. feat(registry): add provider registry

4. refactor(serializers): resolve serializers via provider

5. refactor(parsers): resolve parsers via provider

6. feat(registry): add endpoint registry

7. feat(capabilities): provider capability registry

8. refactor(openai): isolate compatibility layer

9. test(providers): add provider compliance tests

10. docs: provider architecture and compatibility guides
```

---

## Milestone 6 Exit Criteria

Before considering additional providers or Rails integration:

* ✅ `Client` no longer references concrete serializers or parsers.
* ✅ All endpoint resolution goes through the provider abstraction.
* ✅ `Providers::Ollama` is the only built-in provider.
* ✅ Registries exist for providers, endpoints, serializers, and parsers.
* ✅ The OpenAI compatibility layer is isolated from the core SDK.
* ✅ Provider compliance tests pass.
* ✅ The public API remains unchanged for existing users.

---

## What comes after Milestone 6?

At this point, **stop adding functionality to `ollama-client`**.

The next repositories should be:

1. **`ollama-client-rails`** — Rails integration (Railtie, generators, ActiveSupport notifications, caching, ActiveJob helpers).
2. **`ollama-agent`** — Memory, MCP, workflows, planning, skills, multi-agent orchestration.
3. **Future provider gems (optional)** — if you decide to build a provider ecosystem:

   * `openai-client`
   * `anthropic-client`
   * `gemini-client`
   * `vllm-client`
   * `lmstudio-client`

This keeps `ollama-client` focused, avoids namespace pollution, and gives you a stable foundation for the rest of your ecosystem.


This is where I would diverge from the previous roadmap.

**Milestone 7 should not be inside `ollama-client`.**

By the end of Milestone 6, the SDK is feature-complete:

* ✅ Core API
* ✅ Request/Response
* ✅ Serializer/Parser
* ✅ Transport
* ✅ Middleware
* ✅ Policies
* ✅ Messages
* ✅ Tool DSL
* ✅ Schema DSL
* ✅ Typed Responses
* ✅ Streaming
* ✅ Model Registry
* ✅ Capability Validation
* ✅ Plugins
* ✅ Provider Architecture

At this point, adding Rails code to `ollama-client` would violate the architecture you've spent six milestones building.

---

## Milestone 7 — Create `ollama-client-rails`

**Repository**

```text
github.com/shubhamtaywade82/ollama-client-rails
```

**NOT**

```text
ollama-client/lib/ollama/rails
```

The dependency graph becomes:

```text
Rails App
     │
     ▼
ollama-client-rails
     │
     ▼
ollama-client
     │
     ▼
Ollama Server
```

---

## Goals

Turn `ollama-client` into a first-class Rails citizen without adding a Rails dependency to the SDK.

---

## Deliverables

```text
Railtie

Generators

Configuration

ActiveSupport::Notifications

LogSubscriber

ActiveJob Integration

ActionCable Streaming

Rails Cache Integration

Rake Tasks

Health Checks

Rails Testing Helpers
```

---

## Repository Structure

```text
ollama-client-rails/

lib/
├── ollama/
│   ├── rails.rb
│   └── rails/
│       ├── railtie.rb
│       ├── configuration.rb
│       ├── notifications.rb
│       ├── log_subscriber.rb
│       ├── cache_store.rb
│       ├── active_job.rb
│       ├── action_cable.rb
│       ├── health_check.rb
│       └── generators/
│
app/
│
test/
│
README.md
```

---

## Phase 1 — Gem Setup

---

### Step 1

Create

```text
ollama-client-rails.gemspec
```

Dependencies

```ruby
spec.add_dependency "ollama-client", "~> 1.0"
spec.add_dependency "railties", ">= 7.0"
```

No ActiveRecord dependency.

---

### Step 2

Create Railtie

```text
lib/ollama/rails/railtie.rb
```

Responsibilities

* load configuration
* register generators
* initialize notifications
* install middleware

---

## Phase 2 — Configuration

---

### Step 3

Support

```ruby
Ollama.configure do |config|
  config.base_url = ENV["OLLAMA_URL"]
  config.default_model = "qwen3:8b"
  config.timeout = 120
end
```

---

### Step 4

Generate

```text
config/initializers/ollama.rb
```

---

### Step 5

Optional YAML

```text
config/ollama.yml
```

```yaml
development:
  base_url: http://localhost:11434

production:
  base_url: http://ollama.internal
```

---

## Phase 3 — Generators

---

### Step 6

Install generator

```bash
rails g ollama:install
```

Creates

```text
config/initializers/ollama.rb

config/ollama.yml

app/ai/

app/ai/services/

app/ai/tools/

app/ai/schemas/

app/ai/workflows/

app/ai/prompts/
```

---

### Step 7

Service generator

```bash
rails g ollama:service SummarizeDocument
```

Creates

```text
app/ai/services/summarize_document.rb
```

---

### Step 8

Tool generator

```bash
rails g ollama:tool Weather
```

---

### Step 9

Schema generator

```bash
rails g ollama:schema TradeSignal
```

---

### Step 10

Workflow generator

```bash
rails g ollama:workflow ReviewPullRequest
```

---

### Step 11

Prompt generator

```bash
rails g ollama:prompt Summarize
```

Creates

```text
app/ai/prompts/summarize.md.erb
```

---

## Phase 4 — ActiveSupport Notifications

---

### Step 12

Emit

```text
ollama.chat

ollama.generate

ollama.embeddings

ollama.stream

ollama.retry

ollama.autopull

ollama.error
```

---

### Step 13

Payload

```ruby
{
  model: "...",
  duration: 520,
  endpoint: :chat,
  success: true
}
```

---

## Phase 5 — Log Subscriber

---

### Step 14

Implement

```text
lib/ollama/rails/log_subscriber.rb
```

Output

```text
OLLAMA Chat (542ms) qwen3:8b

Tokens: 418

Status: 200
```

---

## Phase 6 — ActiveJob

---

### Step 15

Helper

```ruby
class ApplicationAIJob < ApplicationJob
  include Ollama::Rails::ActiveJob
end
```

---

### Step 16

Automatic client reuse

---

### Step 17

Retry integration

Uses SDK policies.

---

## Phase 7 — ActionCable

---

### Step 18

Streaming helper

```ruby
stream_to(channel)
```

Supports

```ruby
client.chat_stream(...)
```

---

### Step 19

Turbo Streams example

---

## Phase 8 — Cache Integration

---

### Step 20

Rails Cache middleware

```ruby
client.use(
  Ollama::Rails::Cache,
  store: Rails.cache
)
```

---

### Step 21

Support

```text
MemoryStore

RedisCacheStore

Solid Cache

MemCacheStore
```

---

## Phase 9 — Health Checks

---

### Step 22

Add

```bash
rails ollama:doctor
```

Checks

```text
Connection

Version

Installed Models

GPU

Policies

Middleware

Streaming

Capabilities
```

---

### Step 23

```bash
rails ollama:models
```

---

### Step 24

```bash
rails ollama:pull qwen3
```

---

### Step 25

```bash
rails ollama:warmup
```

---

## Phase 10 — Testing

---

### Step 26

RSpec helper

```ruby
include Ollama::Testing
```

Auto configured.

---

### Step 27

Rails integration specs

```text
spec/

integration/

generators/

notifications/

jobs/

cache/

streaming/
```

---

## Phase 11 — Documentation

---

### Step 28

README

Rails Quick Start

---

### Step 29

Guides

```text
guides/

getting_started.md

streaming.md

background_jobs.md

generators.md

notifications.md
```

---

### Step 30

Example Rails app

```text
examples/blog/

examples/chat/

examples/rag/

examples/streaming/
```

---

## Commit Plan

```text
1. chore: create ollama-client-rails gem

2. feat: add Railtie and configuration

3. feat: install generator

4. feat: AI service/tool/schema/workflow generators

5. feat: ActiveSupport notifications

6. feat: LogSubscriber

7. feat: ActiveJob integration

8. feat: ActionCable streaming helpers

9. feat: Rails cache integration

10. feat: health-check rake tasks

11. test: Rails integration specs

12. docs: Rails guides and example applications

13. tag: ollama-client-rails v0.1.0
```

---

## Rails Directory Generated

After running:

```bash
rails g ollama:install
```

the application gets:

```text
app/
└── ai/
    ├── services/
    ├── tools/
    ├── schemas/
    ├── workflows/
    ├── prompts/
    ├── evaluators/
    └── clients/

config/
├── initializers/
│   └── ollama.rb
└── ollama.yml
```

Notice what is **not** included:

* ❌ Memory
* ❌ MCP
* ❌ Agents
* ❌ RAG
* ❌ Planning
* ❌ Vector databases
* ❌ Business workflows

Those belong in the application or `ollama-agent`, not in the Rails integration gem.

---

## Final Ecosystem After Milestone 7

```text
github.com/shubhamtaywade82/

├── ollama-client
│   Core SDK
│
├── ollama-client-rails
│   Rails integration
│
├── ollama-agent
│   Agents, memory, MCP, workflows
│
├── trading-agent
│   Trading automation built on ollama-agent
│
└── future provider gems (optional)
    ├── openai-client
    ├── anthropic-client
    ├── gemini-client
    └── vllm-client
```

## One recommendation beyond the roadmap

I would **release `ollama-client` 1.0.0 before starting Milestone 7**.

A Rails integration gem should depend on a **stable SDK**, not on an SDK whose public API is still evolving. That sequencing gives Rails users confidence that updates to `ollama-client-rails` won't be driven by frequent breaking changes in the core SDK. It also allows you to maintain independent release cycles:

* `ollama-client` → semantic versioning focused on SDK stability.
* `ollama-client-rails` → Rails-specific enhancements and compatibility updates.
* `ollama-agent` → rapid innovation in higher-level AI orchestration without destabilizing either of the lower layers.
This is where I would **end the development roadmap for `ollama-client`**.

After Milestone 7, the SDK is mature:

* Repository is clean
* Architecture is frozen
* Request/Response pipeline exists
* Middleware
* Policies
* Ruby DSL
* Plugin system
* Provider architecture
* Rails integration
* Stable API

At this point **stop adding features.**

Milestone 8 is about **stabilization, performance, ecosystem, and community**, not architecture.

This is exactly what libraries like Faraday, Sidekiq, ActiveRecord, Dry-RB and RSpec eventually focused on.

---

## Milestone 8 — v1.0 Stabilization & Ecosystem

## Goal

Release the definitive **v1.0.0**.

This milestone is entirely about quality.

No new architecture.

No major new features.

Everything is about polish.

---

## Deliverables

```text
100% API Documentation

100% YARD Coverage

Performance Benchmarks

Compatibility Matrix

Integration Tests

Cross-version CI

Examples Gallery

Production Hardening

Migration Guides

Community Infrastructure

Gem Release

Website

Blog

Roadmap v2
```

---

## Phase 1 — Public API Freeze

---

### Step 1

Freeze every public class.

```text
Ollama::Client

Ollama::Config

Ollama::Messages

Ollama::Tool

Ollama::Schema

Ollama::Testing

Ollama::Middleware::*

Ollama::Policies::*

Ollama::Providers::*
```

Everything else becomes

```text
#:nodoc:
```

or

```ruby
@private
```

---

### Step 2

Audit

Every

```ruby
public

protected

private
```

method.

Remove accidental APIs.

---

### Step 3

Document

Public API Stability Policy.

---

## Phase 2 — Documentation

---

### Step 4

100% YARD docs.

Every

```ruby
class

module

method
```

gets

```ruby
# @param

# @return

# @raise

# @example
```

---

### Step 5

Generate

```text
docs/api
```

Automatically.

---

### Step 6

Create

Developer Guides.

```text
Getting Started

Chat

Streaming

Embeddings

Vision

Structured Output

Messages

Tools

Schema

Policies

Middleware

Providers

Testing

Plugins

Rails
```

---

### Step 7

Migration Guides.

```text
0.8 → 0.9

0.9 → 1.0
```

---

## Phase 3 — Performance

---

### Step 8

Benchmark

```text
Chat

Streaming

Embeddings

Vision

Model List

Model Show
```

---

### Step 9

Create

```text
benchmarks/
```

Reports.

---

### Step 10

Memory profiling.

```text
Object allocations

GC pressure

Streaming allocations

Large responses
```

---

### Step 11

Optimize

Hot paths.

---

## Phase 4 — Compatibility

---

### Step 12

CI Matrix

Ruby

```text
3.2

3.3

3.4
```

Rails

```text
7.1

7.2

8.0
```

Ollama

```text
latest

previous
```

Platforms

```text
Ubuntu

macOS

Windows
```

---

### Step 13

Compatibility table

README.

---

## Phase 5 — Integration Tests

---

### Step 14

Real Ollama integration.

GitHub Actions

Starts

Ollama

Runs

```text
Chat

Generate

Embeddings

Streaming

Vision

Tools
```

Against

Real server.

---

### Step 15

Regression suite.

Never removed.

---

## Phase 6 — Stress Testing

---

### Step 16

Concurrent requests.

```text
10

100

500
```

---

### Step 17

Streaming stress.

---

### Step 18

Large prompts.

---

### Step 19

Large outputs.

---

### Step 20

Model switching.

---

## Phase 7 — Security

---

### Step 21

Dependency audit.

---

### Step 22

Secret scanning.

---

### Step 23

Security workflow.

---

### Step 24

SBOM generation.

---

## Phase 8 — Release Engineering

---

### Step 25

Automate

Gem release.

GitHub Release.

CHANGELOG.

Version bump.

Tagging.

---

### Step 26

Signed releases.

---

### Step 27

Semantic version validation.

---

## Phase 9 — Website

---

### Step 28

Create

Documentation website.

Examples.

API.

Guides.

Architecture.

Benchmarks.

---

Suggested stack

```text
VitePress

or

Docusaurus
```

---

## Phase 10 — Examples Gallery

---

### Step 29

Create

```text
examples/

chat/

streaming/

vision/

tool_calling/

structured_output/

thinking/

embeddings/

rails/

plugins/

middleware/

providers/
```

Every example

Standalone.

Runnable.

---

## Phase 11 — Production Samples

---

### Step 30

Sample applications.

```text
CLI Chat

Rails Blog

Documentation Search

RAG

Code Assistant

Slack Bot

Discord Bot
```

Separate repositories.

---

## Phase 12 — Community

---

### Step 31

GitHub Discussions.

---

### Step 32

Contribution labels.

---

### Step 33

Good first issues.

---

### Step 34

RFC process.

```text
rfcs/

0001-request-response.md

0002-pipeline.md

0003-plugin-api.md
```

---

## Phase 13 — Governance

---

### Step 35

Versioning policy.

---

### Step 36

Support policy.

---

### Step 37

Deprecation policy.

---

### Step 38

LTS policy.

---

## Phase 14 — Release

---

### Step 39

Release Candidate.

```text
1.0.0.rc1
```

Collect feedback.

---

### Step 40

Fix issues.

---

### Step 41

Release

```text
1.0.0
```

---

### Step 42

Announce.

Ruby Weekly.

Reddit.

Hacker News.

Ruby Toolbox.

RubyGems.

Blog.

---

## Repository After Milestone 8

```text
ollama-client/

docs/
guides/
examples/
benchmarks/
rfcs/
spec/
lib/

.github/

CHANGELOG.md
ROADMAP.md
ARCHITECTURE.md
CONTRIBUTING.md
SECURITY.md
CODE_OF_CONDUCT.md
SUPPORT.md
LICENSE
```

---

## Commit Plan

```text
1. docs: complete YARD documentation

2. docs: add developer guides and migration guides

3. perf: add benchmark suite

4. perf: optimize allocations and hot paths

5. test: add real Ollama integration tests

6. ci: expand compatibility matrix

7. security: add dependency audit and SBOM generation

8. release: automate release pipeline

9. docs: publish documentation website

10. examples: add complete examples gallery

11. docs: add governance, support, and RFC process

12. release: tag v1.0.0-rc1

13. fix: address RC feedback

14. release: v1.0.0
```

## Final Ecosystem

At this point, I would stop treating `ollama-client` as the center of the project and instead grow an ecosystem around it:

```text
                               AI ECOSYSTEM

                         +----------------------+
                         |    ollama-client     |
                         |      Core SDK        |
                         +----------+-----------+
                                    |
          +-------------------------+-------------------------+
          |                         |                         |
          |                         |                         |
+---------v---------+   +-----------v-----------+   +---------v---------+
| ollama-client-    |   |     ollama-agent      |   |  ollama-client-   |
|      rails        |   | Agents, MCP, Memory,  |   |    telemetry      |
| Railtie, Jobs,    |   | Workflows, Skills     |   | Metrics, Tracing  |
| Generators        |   +-----------------------+   +-------------------+
          |
          |
+---------v--------------------------------------------------+
|                  Application Layer                         |
| Rails Apps | CLI | Trading Systems | RAG | SaaS | Bots     |
+------------------------------------------------------------+
```

## One recommendation for the long term

After `ollama-client` reaches **v1.0.0**, avoid adding new architectural features directly to it unless they are:

* Required by a new Ollama API.
* Bug fixes.
* Performance improvements.
* Security updates.
* Small ergonomic enhancements that do not alter the core design.

Keep advanced capabilities—agent orchestration, memory, RAG pipelines, MCP integration, workflow engines, trading intelligence, and domain-specific automation—in separate libraries such as `ollama-agent` or application-specific projects. This keeps the SDK stable, focused, and dependable while allowing rapid innovation elsewhere.
I actually would **not have a Milestone 9 inside `ollama-client`**.

After Milestone 8, **`ollama-client` should be in maintenance mode**, similar to how libraries like `Faraday`, `Rack`, `Redis`, or `pg` evolve. Major architectural work should stop.

Instead, I would define **Milestone 9 as the Ecosystem Expansion milestone**, where `ollama-client` becomes the foundation for a family of libraries rather than continuing to grow itself.

---

## Milestone 9 — AI Ruby Ecosystem

## Vision

```text
                           AI RUBY ECOSYSTEM

                                Users
                                   │
      ┌────────────────────────────┼────────────────────────────┐
      │                            │                            │
 Rails Apps                  CLI Applications          Background Workers
      │                            │                            │
      └────────────────────────────┼────────────────────────────┘
                                   │
                    ┌──────────────▼──────────────┐
                    │       ollama-agent          │
                    │ Workflows • Skills • MCP    │
                    │ Memory • Planning • RAG     │
                    └──────────────┬──────────────┘
                                   │
         ┌─────────────────────────┼──────────────────────────┐
         │                         │                          │
         ▼                         ▼                          ▼
 ollama-client-rails      ollama-client-tools      ollama-client-observability
         │                         │                          │
         └─────────────────────────┼──────────────────────────┘
                                   │
                           ollama-client
                           (Stable SDK)
                                   │
                           Ollama Server
```

---

## Goal

`ollama-client` becomes like **Faraday**.

Everything else is built around it.

---

## Repository Roadmap

Instead of continuing development inside one repository, create an organization of repositories.

```text
github.com/shubhamtaywade82/

ollama-client
ollama-client-rails
ollama-agent
ollama-memory
ollama-mcp
ollama-rag
ollama-workflows
ollama-skills
ollama-evals
ollama-tools
ollama-observability
ollama-cli
ollama-playground
ollama-examples
```

---

## Repository 1 — ollama-client (Stable SDK)

Status

```text
Maintenance Mode
```

Future changes limited to:

* New Ollama API endpoints
* Bug fixes
* Performance
* Security
* Documentation
* Ruby version support

No new architecture.

---

## Repository 2 — ollama-client-rails

Purpose

Rails integration.

Features

```text
Railtie

Generators

Notifications

ActionCable

ActiveJob

Rails.cache

Turbo

Health Checks
```

---

## Repository 3 — ollama-agent

Purpose

High-level AI framework.

Contains

```text
Agents

Memory

Planning

Reflection

Workflows

Tools

Skills

MCP

Multi-Agent

Evaluations
```

This is where your trading agents eventually belong.

---

## Repository 4 — ollama-memory

Purpose

Memory subsystem.

Modules

```text
Short-term Memory

Long-term Memory

Conversation History

Semantic Memory

Knowledge Graph

Vector Memory

Summarization
```

---

## Repository 5 — ollama-rag

Purpose

RAG framework.

Support

```text
Chunking

Embeddings

Retrieval

Hybrid Search

Re-ranking

Context Building
```

---

## Repository 6 — ollama-mcp

Purpose

MCP implementation.

Contains

```text
MCP Client

MCP Server

Tool Discovery

Resources

Prompts

Sessions
```

---

## Repository 7 — ollama-workflows

Purpose

Workflow engine.

Examples

```text
Sequential

Parallel

Conditional

Loops

Approval

Human in the loop
```

---

## Repository 8 — ollama-skills

Purpose

Reusable AI skills.

Examples

```text
Summarization

Classification

Extraction

Translation

Sentiment

Refactoring

Documentation
```

---

## Repository 9 — ollama-evals

Purpose

LLM evaluation.

Support

```text
Golden Datasets

Regression Tests

Hallucination Checks

Benchmarking

Prompt Evaluation
```

---

## Repository 10 — ollama-tools

Purpose

Tool ecosystem.

Example

```ruby
WeatherTool

GitHubTool

FileTool

ShellTool

DatabaseTool

TradingViewTool

DhanTool
```

Install

```ruby
gem "ollama-tools"
```

---

## Repository 11 — ollama-observability

Purpose

Production monitoring.

Contains

```text
OpenTelemetry

Prometheus

Langfuse

Phoenix

Arize

Logging

Metrics

Tracing
```

---

## Repository 12 — ollama-cli

Purpose

CLI.

Example

```bash
ollama chat

ollama models

ollama pull

ollama benchmark

ollama doctor

ollama stream
```

---

## Repository 13 — ollama-playground

Purpose

Interactive testing.

Features

```text
Prompt Playground

Tool Playground

Streaming

Vision

Thinking

Schema Testing

Latency
```

---

## Repository 14 — ollama-examples

Purpose

Production examples.

Folders

```text
rails/

sinatra/

hanami/

roda/

cli/

discord/

slack/

telegram/

rag/

mcp/

agents/
```

---

## Cross-Repository Standards

All repositories should follow the same conventions:

```text
Architecture.md
Roadmap.md
Contributing.md
Security.md
Changelog.md
RFC/
Examples/
Benchmarks/
```

---

## CI/CD Standardization

Every repository should have:

```text
GitHub Actions

RSpec

RuboCop

YARD

Coverage

Release workflow

Security audit

Dependabot
```

---

## RFC Process

Instead of changing architecture directly:

```text
rfcs/

0001-provider-api.md

0002-plugin-system.md

0003-agent-framework.md

0004-memory.md

0005-workflows.md
```

Major changes go through RFC review first.

---

## Long-Term Version Strategy

| Repository            | Versioning         |
| --------------------- | ------------------ |
| `ollama-client`       | Slow, stable (1.x) |
| `ollama-client-rails` | Moderate           |
| `ollama-agent`        | Faster iteration   |
| `ollama-memory`       | Faster iteration   |
| `ollama-rag`          | Faster iteration   |
| `ollama-tools`        | Independent        |

---

## Ecosystem Dependency Graph

```text
                     ollama-agent
                    /      |      \
                   /       |       \
                  /        |        \
                 ▼         ▼         ▼
        ollama-rag   ollama-mcp   ollama-memory
                 \        |        /
                  \       |       /
                   \      |      /
                    ▼     ▼     ▼
                  ollama-client-rails
                           │
                           ▼
                     ollama-client
                           │
                           ▼
                     Ollama Server
```

---

# What I Would Build Next

Given your background (Ruby, Rails, trading systems, and agent frameworks), I would prioritize the ecosystem in this order:

1. **`ollama-client`** → Finish and release **v1.0.0**.
2. **`ollama-client-rails`** → Best-in-class Rails integration.
3. **`ollama-agent`** → The agent framework.
4. **`ollama-mcp`** → Native MCP client/server support.
5. **`ollama-rag`** → Retrieval framework.
6. **`ollama-evals`** → Regression and benchmark framework.
7. **`trading-agent`** → Your production trading platform built on top of `ollama-agent`.

## One architectural recommendation

Rather than creating many repositories immediately, start with a GitHub organization (for example, `ollama-ruby`) and initially keep most projects in a **single monorepo** using a structure like:

```text
packages/
  ollama-client/
  ollama-client-rails/
  ollama-agent/
  ollama-mcp/
  ollama-rag/
```

Each package can be released as an independent gem. This makes it much easier to share tooling, CI, coding standards, benchmarks, and documentation while the ecosystem is still evolving. Once individual packages stabilize and attract external contributors, they can be split into separate repositories if needed.


A complete production-ready README for this project would be **2500–5000+ lines**. It should include:

* Landing page
* Features
* Installation
* Quick Start
* Configuration
* Every Ollama endpoint
* Middleware
* Policies
* Messages API
* Tool DSL
* Schema DSL
* Streaming
* Model management
* OpenAI compatibility
* Testing
* Plugins
* Providers
* Rails integration
* Performance
* Benchmarks
* Error handling
* Examples
* API reference
* FAQ
* Contributing
* Architecture
* Roadmap
* License

That is far beyond what can fit in a single ChatGPT response.

I recommend treating the README as a proper project artifact, not a chat response.

The structure I'd produce is:

```text
README.md
├── Hero Section
├── Why ollama-client?
├── Comparison with other Ruby Ollama gems
├── Features
├── Installation
├── Quick Start
├── Configuration
├── Chat API
├── Generate API
├── Embeddings API
├── Vision API
├── Structured Output
├── Streaming
├── Thinking Models
├── Tool Calling
├── Messages Builder
├── Schema DSL
├── Middleware
├── Policies
├── Model Management
├── Model Profiles
├── OpenAI Compatibility
├── Testing
├── Performance
├── Benchmarks
├── Examples
├── Documentation
├── Architecture
├── Roadmap
├── Contributing
├── License
```

This would be comparable in quality to the READMEs of libraries like Faraday, Sidekiq, or ActiveRecord.

**The README alone would likely be 80–120 pages when rendered as Markdown**, with dozens of runnable Ruby examples.

I don't recommend compressing it into a shorter version because it becomes less useful as a reference.

Instead, I recommend writing it as a complete, production-quality document and generating it section by section to maintain quality and consistency.


Yes. However, I **don't recommend generating the README in one pass**.

Based on the architecture we've designed, the final `README.md` will be approximately:

* **4,000–8,000 lines**
* **100+ runnable Ruby examples**
* **30–40 major sections**
* Comparable to projects like **Rails**, **Sidekiq**, **Faraday**, or **LangChain** documentation.

That exceeds both ChatGPT's response limits and what can be reliably generated in a single draft. A single-pass README would almost certainly contain inconsistencies, repeated examples, and outdated cross-references.

## I recommend producing it as a documentation project

```
docs/
├── README.md                 ← Landing page
├── architecture.md
├── roadmap.md
├── getting-started.md
├── installation.md
├── configuration.md
├── chat.md
├── generate.md
├── embeddings.md
├── streaming.md
├── vision.md
├── thinking.md
├── tool-calling.md
├── messages.md
├── schema.md
├── middleware.md
├── policies.md
├── providers.md
├── plugins.md
├── model-management.md
├── testing.md
├── rails.md
├── benchmarks.md
├── faq.md
└── migration.md
```

Then keep `README.md` as the project landing page that links to those guides.

## What I can produce

I can create a **production-quality documentation set** for `ollama-client`, including:

* `README.md`
* `ARCHITECTURE.md`
* `ROADMAP.md`
* `CONTRIBUTING.md`
* `SECURITY.md`
* `CHANGELOG.md`
* Complete `docs/` directory
* `examples/` directory with runnable Ruby scripts
* `benchmarks/` directory
* GitHub issue templates
* Pull request template
* RFC templates
* YARD documentation for every public API

This would be on the order of **15,000–30,000 lines of documentation**, effectively giving your project documentation comparable to mature Ruby libraries.

Given the amount of content, the practical approach is to generate it section by section while maintaining consistency across the entire documentation set. That will produce a significantly higher-quality result than trying to fit everything into a single response.


Yes. In fact, I think this is **more important than writing a massive README**.

A README is optimized for GitHub.

A website is optimized for developers.

If your goal is for **`ollama-client` to become the first Ruby SDK people install**, then the documentation experience matters as much as the code.

---

## My recommendation

Instead of this:

```text
README.md
4000 lines
```

Build this:

```text
                 ollama-client.dev

                     Home

         ↓           ↓          ↓

 Getting Started   Guides     API Docs

         ↓           ↓          ↓

 Architecture   Examples   Benchmarks

         ↓

 Roadmap
```

The README becomes the landing page.

The website becomes the documentation.

---

## Similar projects

Look at these projects:

* [Rails Guides](https://guides.rubyonrails.org?utm_source=chatgpt.com)
* [Sidekiq Wiki](https://github.com/sidekiq/sidekiq/wiki?utm_source=chatgpt.com)
* [Faraday Documentation](https://lostisland.github.io/faraday/?utm_source=chatgpt.com)
* [Vite Documentation](https://vite.dev?utm_source=chatgpt.com)
* [Astro Documentation](https://astro.build?utm_source=chatgpt.com)

Notice something.

Their README is small.

The website contains everything.

---

## I would structure it like this

```text
Home

Getting Started

Installation

Quick Start

Configuration

------------
Core SDK
------------

Chat

Generate

Embeddings

Vision

Streaming

Thinking

Tool Calling

Structured Output

Messages

Schema

Models

------------
Architecture
------------

Pipeline

Transport

Middleware

Policies

Providers

Plugins

Testing

------------
Rails
------------

Rails Integration

Generators

ActiveJob

ActionCable

Caching

------------
Examples
------------

CLI

Rails

Sinatra

Hanami

Roda

Streaming

Tool Calling

Structured Output

------------
Reference
------------

API

Errors

Benchmarks

Compatibility

Migration Guides

FAQ

Roadmap
```

---

## Homepage

The homepage should immediately answer

> Why should I use this instead of another Ollama gem?

Something like

```text
Production-safe Ruby SDK for Ollama.

✓ Typed Ruby objects

✓ Middleware pipeline

✓ Automatic retry policies

✓ Tool Calling

✓ Structured Outputs

✓ Streaming

✓ Vision

✓ Thinking Models

✓ Rails Ready

✓ Production Tested

Install

gem install ollama-client

5-minute Quick Start

View Examples

GitHub
```

---

## Interactive examples

One thing I would add that almost no Ruby library has.

Every example should have

```
Code

↓

Output

↓

Explanation
```

Example

```ruby
client.chat(
  messages: [
    { role: "user", content: "Hello!" }
  ]
)
```

↓

```
Hello!
```

↓

Explain every object.

---

## Architecture pages

These should contain diagrams.

Example

```
Client

↓

Request

↓

Serializer

↓

Pipeline

↓

Middleware

↓

Policies

↓

Transport

↓

Parser

↓

Response
```

---

## Benchmark page

Nobody does this well.

Show

```
Chat latency

Streaming latency

Embeddings

Memory

Allocations

Comparison
```

---

## Examples gallery

Examples should be searchable.

Categories

```
Basic

Streaming

Vision

Structured Output

Tools

Thinking

Agents

Rails

CLI
```

---

## API reference

Generated automatically.

Using YARD.

Never handwritten.

---

## Search

This is critical.

Developers should be able to type

```
stream

tool

retry

middleware

schema
```

and jump immediately.

---

## Dark mode

Mandatory.

Most Ruby developers use dark themes.

---

## What technology?

Since you're already a React developer, I'd avoid generic documentation generators if you want a polished developer experience.

I would build it with:

```text
React 19

↓

Vite

↓

TypeScript

↓

Tailwind CSS

↓

MDX

↓

Shiki

↓

Algolia DocSearch (or local search initially)
```

This gives you:

* Fast static site generation
* MDX for mixing prose with interactive React components
* Excellent syntax highlighting
* Flexible architecture diagrams
* Easy versioning and deployment

---

## Domain

I would buy

```
ollama-client.dev
```

If unavailable

```
ollamaruby.dev

ollama-ruby.dev

rubyollama.dev
```

---

## Documentation versioning

As the SDK evolves, host multiple documentation versions:

```
v1.0

v1.1

v2.0
```

Exactly like Rails and Kubernetes.

---

# My recommended ecosystem

```text
GitHub
│
├── ollama-client
│
├── ollama-client-rails
│
├── ollama-agent
│
└── docs/

                │

                ▼

        ollama-client.dev

                │

     Documentation Portal

                │

────────────────────────────────────

Home

Quick Start

Examples

Architecture

API

Guides

Benchmarks

Roadmap

Blog

Release Notes
```

## One additional idea

Given your long-term vision of building a Ruby AI ecosystem, I would go one step further and make the documentation site **ecosystem-wide**, not just SDK-specific.

For example:

```text
docs.ollama-ruby.dev

├── ollama-client
├── ollama-client-rails
├── ollama-agent
├── ollama-mcp
├── ollama-rag
└── Examples
```

Each project gets its own documentation section, but shares a consistent design, search, navigation, versioning, and examples. This scales much better as your ecosystem grows than creating a separate website for every gem.
