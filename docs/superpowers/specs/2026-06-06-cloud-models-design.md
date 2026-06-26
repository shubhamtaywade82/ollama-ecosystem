# Design: Cloud Model Accessibility Checker

## Goal
Create a standalone Ruby script (`examples/cloud_models.rb`) that lists all models available on Ollama Cloud and probes each one to determine whether the current authenticated account can run inference against it. Results are printed as JSON to stdout.

## Context
Ollama Cloud exposes `GET https://ollama.com/api/tags` for listing cloud models, but does not expose a `free` or `plan` field per model. The only reliable way to know if a model is accessible to the current account is to attempt a tiny inference and observe the HTTP response.

## Approach
Self-contained example script using `ollama-client` + `concurrent-ruby`.

## Architecture

### 1. Configuration
- Read `OLLAMA_API_KEY` from the environment.
- Configure `OllamaClient` to point at `https://ollama.com` and inject the bearer token.
- Exit with usage message to stderr if the env var is missing.

### 2. List Cloud Models
- Use `client.raw.get("/api/tags")` to fetch the catalog.
- Extract model names from the `"models"` array.
- Exit with error if the list request fails.

### 3. Concurrent Probe
- Create a `Concurrent::FixedThreadPool(10)`.
- For each model name, post a chat request with:
  - `model: name`
  - `messages: [{ role: "user", content: "ping" }]`
  - `stream: false`
  - `options: { num_predict: 1 }` (minimize cost/latency)
- A random 0–200 ms delay before each probe reduces thundering-herd rate limits.
- Collect results into a thread-safe `Concurrent::Array`.

### 4. Accessibility Classification
- `true` — chat request returns HTTP 200.
- `false` + reason — rescue typed errors:
  - `Ollama::UnauthorizedError` / HTTP 401 → `reason: "unauthorized"`
  - `Ollama::ModelUnavailableError` / HTTP 503 → `reason: "unavailable"`
  - `Ollama::HTTPError` with 402 → `reason: "usage_limit"`
  - `Ollama::HTTPError` with 403 → `reason: "plan_restricted"`
  - `Ollama::HTTPError` with 429 → `reason: "rate_limited"`
  - Any other error → `reason: "error"` (include message)

### 5. Output
Print a JSON array to stdout:
```json
[
  { "name": "gpt-oss:20b", "accessible": true, "reason": null },
  { "name": "deepseek-v4-pro", "accessible": false, "reason": "plan_restricted" }
]
```

## Error Handling
- Missing `OLLAMA_API_KEY`: stderr message + exit 1.
- Cloud model list failure: raise/print error + exit 1.
- Individual probe failures: captured per-model, never crash the whole run.

## Testing
- Run manually against Ollama Cloud with a valid API key.
- Verify output is valid JSON and contains expected keys.
- No unit tests required (example script).

## Dependencies
- `ollama-client` (already part of the project)
- `concurrent-ruby` (add to Gemfile or note as required gem)
