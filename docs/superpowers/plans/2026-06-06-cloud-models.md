# Cloud Model Accessibility Checker Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create a standalone example script (`examples/cloud_models.rb`) that lists Ollama Cloud models and probes each for accessibility, printing results as JSON.

**Architecture:** A self-contained Ruby script using `ollama-client` for cloud API access and `concurrent-ruby` for bounded concurrent probing (10 threads). Each model gets a tiny chat request; HTTP responses are classified into accessibility statuses.

**Tech Stack:** Ruby 3.0+, ollama-client (local gem), concurrent-ruby (dev dependency)

---

## File Structure

| File | Action | Purpose |
|---|---|---|
| `Gemfile` | Modify | Add `concurrent-ruby` dev dependency |
| `examples/cloud_models.rb` | Create | Standalone script that lists + probes cloud models |

---

### Task 1: Add concurrent-ruby to Gemfile

**Files:**
- Modify: `Gemfile`

- [ ] **Step 1: Add concurrent-ruby dev dependency**

```ruby
# In Gemfile, after the rubocop gems:
gem "concurrent-ruby", "~> 1.2"
```

Add it below the existing dev dependencies so the file looks like:

```ruby
# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in ollama-client.gemspec
gemspec

gem "irb"
gem "rake", "~> 13.0"

gem "rspec", "~> 3.0"

gem "rubocop", "~> 1.21"
gem "rubocop-rake"
gem "rubocop-rspec"

# Testing utilities
gem "simplecov", "~> 0.22", require: false
gem "timecop", "~> 0.9"
gem "webmock", "~> 3.18"

# For cloud model probing example
gem "concurrent-ruby", "~> 1.2"
```

- [ ] **Step 2: Run bundle install**

```bash
cd /home/nemesis/project/ai-workspace/ollama-client/ollama-client && bundle install
```

Expected: Bundle installs `concurrent-ruby` successfully.

- [ ] **Step 3: Commit**

```bash
git add Gemfile
git commit -m "chore: add concurrent-ruby dev dependency for cloud model probing example"
```

---

### Task 2: Create the cloud model accessibility script

**Files:**
- Create: `examples/cloud_models.rb`

- [ ] **Step 1: Write the script**

```ruby
#!/usr/bin/env ruby
# frozen_string_literal: true

# Lists all models available on Ollama Cloud and probes each one to determine
# whether the current authenticated account can run inference against it.
#
# Usage:
#   export OLLAMA_API_KEY="your-ollama-cloud-api-key"
#   bundle exec ruby examples/cloud_models.rb
#
# Output:
#   JSON array printed to stdout, e.g.
#   [
#     { "name": "gpt-oss:20b", "accessible": true, "reason": null },
#     { "name": "deepseek-v4-pro", "accessible": false, "reason": "plan_restricted" }
#   ]

require "bundler/setup"
require "ollama_client"
require "json"

begin
  require "concurrent"
rescue LoadError
  $stderr.puts "Error: concurrent-ruby is required. Install it with:"
  $stderr.puts "  bundle install"
  exit 1
end

API_KEY = ENV["OLLAMA_API_KEY"]
unless API_KEY && !API_KEY.strip.empty?
  $stderr.puts "Error: OLLAMA_API_KEY environment variable is required."
  $stderr.puts "Set it to your Ollama Cloud API key and try again."
  exit 1
end

# Configure client for Ollama Cloud
config = Ollama::Config.new
config.base_url = "https://ollama.com"
config.api_key = API_KEY
config.timeout = 30
config.retries = 0 # No retries on probe — we want the real HTTP status immediately

client = Ollama::Client.new(config: config)

# ---------------------------------------------------------------------------
# 1. List cloud models
# ---------------------------------------------------------------------------
begin
  catalog = client.raw.get("/api/tags")
rescue Ollama::Error => e
  $stderr.puts "Error: failed to list cloud models: #{e.message}"
  exit 1
end

models = catalog["models"] || []
model_names = models.map { |m| m["name"] }.compact

if model_names.empty?
  $stderr.puts "No cloud models found."
  puts JSON.pretty_generate([])
  exit 0
end

$stderr.puts "Probing #{model_names.length} cloud model(s) with 10 concurrent threads..."

# ---------------------------------------------------------------------------
# 2. Concurrent accessibility probe
# ---------------------------------------------------------------------------
results = Concurrent::Array.new
pool = Concurrent::FixedThreadPool.new(10)

model_names.each do |name|
  pool.post do
    # Small jitter to avoid thundering-herd rate limits
    sleep(rand * 0.2)

    result =
      begin
        client.chat(
          model: name,
          messages: [{ role: "user", content: "ping" }],
          options: { num_predict: 1 }
        )
        { name: name, accessible: true, reason: nil }
      rescue Ollama::UnauthorizedError => e
        { name: name, accessible: false, reason: "unauthorized" }
      rescue Ollama::ModelUnavailableError => e
        { name: name, accessible: false, reason: "unavailable" }
      rescue Ollama::NotFoundError => e
        { name: name, accessible: false, reason: "not_found" }
      rescue Ollama::HTTPError => e
        reason = case e.status_code
                 when 402 then "usage_limit"
                 when 403 then "plan_restricted"
                 when 429 then "rate_limited"
                 else "http_error"
                 end
        { name: name, accessible: false, reason: reason }
      rescue => e
        { name: name, accessible: false, reason: "error: #{e.class}: #{e.message}" }
      end

    results << result
  end
end

pool.shutdown
pool.wait_for_termination

# ---------------------------------------------------------------------------
# 3. Output sorted JSON
# ---------------------------------------------------------------------------
sorted = results.sort_by { |r| r[:name] }
puts JSON.pretty_generate(sorted)
```

- [ ] **Step 2: Run syntax check**

```bash
cd /home/nemesis/project/ai-workspace/ollama-client/ollama-client && ruby -c examples/cloud_models.rb
```

Expected: `Syntax OK`

- [ ] **Step 3: Verify script handles missing env var**

```bash
cd /home/nemesis/project/ai-workspace/ollama-client/ollama-client && bundle exec ruby examples/cloud_models.rb
```

Expected: stderr prints:
```
Error: OLLAMA_API_KEY environment variable is required.
Set it to your Ollama Cloud API key and try again.
```
And exit code is 1.

- [ ] **Step 4: Commit**

```bash
git add examples/cloud_models.rb
git commit -m "feat: add cloud model accessibility probing example"
```

---

## Self-Review

**Spec coverage check:**
- Standalone script? ✅ Task 2 creates `examples/cloud_models.rb`
- JSON to stdout? ✅ Step 1 script uses `JSON.pretty_generate(sorted)`
- `OLLAMA_API_KEY` env var auth? ✅ Script reads env var and configures `config.api_key`
- 10 threads via concurrent-ruby? ✅ `Concurrent::FixedThreadPool.new(10)`
- List cloud models via raw.get? ✅ `client.raw.get("/api/tags")`
- Probe via tiny chat request? ✅ `client.chat(..., options: { num_predict: 1 })`
- Classify errors with reasons? ✅ Rescue chain maps to `unauthorized`, `unavailable`, `not_found`, `usage_limit`, `plan_restricted`, `rate_limited`, `http_error`
- Random delay for rate limit safety? ✅ `sleep(rand * 0.2)`
- Thread-safe result collection? ✅ `Concurrent::Array`
- Missing dependency handled? ✅ `rescue LoadError` with instructions

**Placeholder scan:**
- No TBD, TODO, or vague steps. Every step has exact file paths, exact code, and exact commands.

**Type consistency:**
- `client.raw.get` returns a Hash (parsed JSON) — consistent with RawAdapter.
- `client.chat` raises `Ollama::UnauthorizedError`, `ModelUnavailableError`, `NotFoundError`, `HTTPError` — consistent with existing error taxonomy.
- Output keys are `name`, `accessible`, `reason` — consistent with spec.

No issues found.
