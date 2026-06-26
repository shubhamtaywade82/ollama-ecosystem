This is the definitive blueprint for transforming `ollama-client` from a wrapper into the foundational AI infrastructure for the Ruby ecosystem.

To execute this without introducing crippling technical debt or breaking existing users prematurely, we will treat this as a **Systematic Rewrite** targeting a `1.0.0` release.

Here is the thorough, step-by-step implementation plan.

---

### The Execution Strategy: How to Rewrite Safely

Do not refactor in place on the `main` branch.
1. Create a `v1-rewrite` branch.
2. Write the **Compliance Suite** first. The compliance suite defines the contract that the new architecture must fulfill.
3. Build the new architecture in isolated namespaces (`Ollama::Transport`, `Ollama::Pipeline`, `Ollama::Messages`).
4. Once the new architecture passes the compliance suite, deprecate the old `0.x` API and merge to `main` as `1.0.0.beta1`.

---

### Phase 1: The Core Contract (Weeks 1-2)
*Goal: Establish the immutable boundaries between the application, the SDK, and the network.*

#### 1. The Configuration Object
Move away from passing hashes to `Client.new`. Create an immutable configuration object.
```ruby
module Ollama
  class Configuration
    attr_reader :url, :default_model, :timeout, :open_timeout

    def initialize(options = {})
      @url = options.fetch(:url, "http://localhost:11434")
      # ... freeze all attributes to prevent runtime mutation
      freeze
    end
  end
end
```

#### 2. The Request & Transport Response Boundary
The Client should never build JSON. The Transport should never parse AI semantics.
*   **`Ollama::Request`**: An immutable object holding Ruby domain concepts (`endpoint`, `model`, `messages`, `tools`, `schema`, `stream`).
*   **`Ollama::Transport::Response`**: A raw HTTP object (`status`, `headers`, `body`, `raw_io`).

#### 3. The Serializer / Parser Layer (The Missing Link)
This is the most critical architectural addition. It bridges Ruby objects and Provider JSON.
```ruby
# 1. App creates Ruby Request
request = Ollama::Request.new(endpoint: :chat, messages: msgs, tools: [WeatherTool])

# 2. Serializer converts to Provider-specific Hash
payload = Ollama::Serializers::Chat.new(request).to_h

# 3. Transport sends Hash over HTTP
transport_response = client.transport.post("/api/chat", payload)

# 4. Parser converts HTTP Response to Typed Domain Response
response = Ollama::Parsers::Chat.new(transport_response).parse
```

---

### Phase 2: The Pipeline (Weeks 3-4)
*Goal: Implement the "Faraday Moment". Everything becomes composable middleware.*

#### 1. The Rack-like Pipeline
Implement a pipeline where the Transport is simply the terminal middleware.
```ruby
module Ollama
  class Pipeline
    def initialize(handlers)
      @handlers = handlers
    end

    def call(request)
      # Build the chain from the inside out
      chain = @handlers.reverse.reduce(@transport) do |next_handler, handler|
        handler.new(next_handler)
      end
      chain.call(request)
    end
  end
end
```

#### 2. Middleware vs. Policies
They share the exact same interface, but serve different semantic purposes.
*   **Middleware**: Observability, caching, tracing (`Logger`, `Metrics`, `OpenTelemetry`).
*   **Policies**: Request/Response mutation and enforcement (`Retry`, `AutoPull`, `RepairJson`, `CapabilityValidation`).

```ruby
# Example: Capability Validation Policy
module Ollama
  module Policies
    class CapabilityValidation < Middleware::Base
      def call(request)
        if request.tools? && !request.model_profile.supports.tools?
          raise Errors::UnsupportedCapability, "Model #{request.model} lacks tool support."
        end
        @app.call(request) # Pass to next handler
      end
    end
  end
end
```

---

### Phase 3: Ruby Ergonomics & Intelligence (Weeks 5-6)
*Goal: Make the SDK feel like native Ruby, not a JSON API.*

#### 1. The Messages Builder
Keep it provider-neutral. Store abstract attachments.
```ruby
messages = Ollama::Messages.new
messages.system("You are a senior Ruby engineer.")
messages.user("Review this code:", attachment: Ollama::Attachments::Code.new(file))
messages.image("What is in this screenshot?", file: "ui.png")
```

#### 2. Tool & Schema DSLs
Use class-level definitions that expose `.schema` and `.name` for the Serializers to consume.
```ruby
class WeatherTool < Ollama::Tool
  description "Get current weather"
  input { string :city; string :unit }

  def call(city:, unit:)
    # Implementation
  end
end
```

#### 3. Model Intelligence (Profiles)
Stop treating models as strings. Fetch and cache their capabilities.
```ruby
profile = client.models.fetch("qwen3:8b")
profile.capabilities.tools?      # => true
profile.capabilities.vision?     # => false
profile.context_length           # => 32768
```

---

### Phase 4: Quality, Testing & Compliance (Weeks 7-8)
*Goal: Guarantee reliability and make testing effortless for users.*

#### 1. The Compliance Suite
Create `spec/compliance/`. These are shared RSpec examples that *every* transport and *every* future provider must pass.
*   `chat_compliance_spec.rb`
*   `streaming_compliance_spec.rb`
*   `tool_calling_compliance_spec.rb`

#### 2. First-Class Testing Helpers
Provide a mock transport and stubbing helpers so users don't need a running Ollama server in CI.
```ruby
RSpec.describe Summarizer do
  include Ollama::Testing

  it "summarizes text" do
    stub_chat(content: "This is a summary.")
    expect(Summarizer.call(text)).to eq("This is a summary.")
  end
end
```

#### 3. Documentation Split
Shrink the `README.md` to <300 lines (Quickstart, Installation, Core Examples). Move deep architectural docs, middleware guides, and provider specs into a `/docs` directory or a GitHub Pages site.

---

### Phase 5: The Ecosystem Expansion (Post v1.0)
*Goal: Expand the footprint without polluting the core SDK.*

Once `ollama-client` v1.0 is stable, the ecosystem expands outward in three distinct directions.

#### 1. Framework Integration: `ollama-client-rails`
Extract all Rails-specific code into a separate gem.
*   **Responsibilities**: Railtie, `config/initializers/ollama.rb`, `ActiveSupport::Notifications` (e.g., `ollama.chat`), ActiveJob streaming helpers, ActionCable broadcasting, and generators (`rails g ollama:install`).
*   **Rule**: It contains *zero* AI logic. It only wires the core SDK into Rails lifecycle events.

#### 2. Orchestration: `ollama-agent`
Build the autonomous layer on top of the SDK.
*   **Responsibilities**: Memory (Vector/Graph), Planning (ReAct, Chain of Thought), MCP (Model Context Protocol) server/client, Tool execution loops, Multi-agent routing.
*   **Rule**: It depends on `ollama-client` but treats it as a black-box transport.

#### 3. Multi-Provider Abstraction (The v2.0 Goal)
Because you built the **Serializer/Parser** and **Provider** boundaries in Phase 1, adding OpenAI or Anthropic doesn't require a rewrite.
*   Create `Ollama::Providers::Base`.
*   Implement `Ollama::Providers::OpenAI` (with its own Serializers/Parsers).
*   The `Pipeline`, `Middleware`, `Messages`, and `Tools` remain exactly the same. The application code doesn't change when switching providers.

---

### The Final Dependency Graph

This is the architecture you are building toward. It is clean, scalable, and mirrors the most successful Ruby infrastructure (like the Faraday/AWS SDK ecosystems).

```text
┌─────────────────────────────────────────────────────────┐
│                  YOUR APPLICATION                       │
│  (Rails App, Trading Bot, CLI, Background Workers)      │
└──────────────┬──────────────────────────┬───────────────┘
               │                          │
               ▼                          ▼
┌──────────────────────────┐  ┌───────────────────────────┐
│  app/ai (Your Code)      │  │    ollama-agent           │
│  - Services              │  │  (Memory, Planning, MCP)  │
│  - Workflows             │  │                           │
└──────────────┬───────────┘  └─────────────┬─────────────┘
               │                            │
               ▼                            ▼
┌─────────────────────────────────────────────────────────┐
│               ollama-client-rails (Optional)            │
│   (Railtie, Generators, AS::Notifications, Caching)     │
└──────────────────────────┬──────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────┐
│                  ollama-client (Core SDK)               │
│                                                         │
│  [Messages] -> [Request] -> [Serializer]                │
│                             │                           │
│  [Pipeline] <---------------┤                           │
│   ├─ Middleware (Logger)    │                           │
│   ├─ Policies (Retry)       ▼                           │
│   └─ Transport ──────> [HTTP / SSE]                     │
│                             │                           │
│  [Response] <--------- [Parser]                         │
└──────────────────────────┬──────────────────────────────┘
                           │
           ┌───────────────┼───────────────┐
           ▼               ▼               ▼
    [Ollama Provider] [OpenAI Provider] [vLLM Provider]
```

### Your Immediate Next Steps (This Weekend)

1.  **Create the `v1-rewrite` branch.**
2.  **Clean the root directory.** Move `devagent_proper.rb`, `market.jpg`, etc., into `examples/` or `docs/`.
3.  **Define the namespaces.** Create empty modules for `Ollama::Transport`, `Ollama::Pipeline`, `Ollama::Serializers`, `Ollama::Parsers`, and `Ollama::Responses`.
4.  **Write `spec/compliance/chat_spec.rb`.** Define exactly what a successful chat request and response looks like in the new architecture.
5.  **Implement the `Request` -> `Serializer` -> `MockTransport` -> `Parser` -> `Response` loop** just to prove the pipeline works end-to-end without touching the network.

You are no longer building an API wrapper. You are building the Rack/Faraday of AI for Ruby. Execute the pipeline boundary first, and everything else will naturally fall into place.

# From Ollama Wrapper to Ruby AI Foundation: An Architectural Blueprint for Middleware, Multi-Provider Extensibility, and Ecosystem Growth

## Architectural Foundations: Establishing Immutable Contracts and a Composable Pipeline

The strategic transformation of `ollama-client` from a basic API wrapper into a foundational Ruby AI SDK hinges on a deliberate and disciplined architectural overhaul . The analysis of existing projects and developer expectations reveals that success depends not on adding more endpoints, but on establishing a robust, layered foundation that prioritizes predictability, resilience, and extensibility [[85](https://www.mobomo.com/2012/03/faraday-one-http-client-to-rule-them-all), [203](https://honeyryderchuck.gitlab.io/2023/10/15/state-of-ruby-http-clients-use-httpx.html)]. This foundation is built upon three pillars: immutable request-response contracts, a clear separation of concerns via explicit serializer/parser layers, and a unifying middleware pipeline that serves as the primary engine for all composable extensions. These principles must be established before any significant feature development occurs, forming the bedrock upon which the entire SDK will be built.

A fundamental shift required is the move away from using mutable hashes to represent requests and responses. Instead, the architecture must embrace immutable objects to manage state and data flow through the system . The introduction of a dedicated `Ollama::Request` object provides a clear, self-contained contract for what is being sent to the server [[40](https://softwareengineering.stackexchange.com/questions/278318/should-http-request-response-objects-be-immutable), [84](https://medium.com/rubyinside/building-a-creative-fun-api-client-in-ruby-a-builder-pattern-variation-f50613abd4c3)]. This object would encapsulate all necessary parameters—such as the endpoint, model, messages, tools, and streaming flags—in an immutable structure. Similarly, a `Transport::Response` object should represent the raw HTTP response from the server, containing status codes, headers, and body, while a separate set of typed domain response objects (`Responses::Chat`, `Responses::Generate`, etc.) would parse this data into Ruby-native structures . This approach, inspired by Value Objects [[158](https://martinfowler.com/bliki/ValueObject.html)], makes application behavior more tractable and reduces the risk of unintended side effects within the middleware pipeline [[156](https://www.reddit.com/r/programming/comments/2ld05q/proper_objects_should_be_immutable_dont_you_think/)]. By making these objects immutable, the system enforces referential transparency, where operations produce predictable results without altering underlying state, a key principle for building reliable systems [[158](https://martinfowler.com/bliki/ValueObject.html)].

To bridge the gap between these Ruby-native domain objects and the JSON payloads exchanged with LLM APIs, an explicit serialization and parsing boundary is non-negotiable . The current architecture, where the client might directly construct JSON, creates tight coupling and fragility [[3](https://stackoverflow.com/questions/53140696/design-pattern-to-use-results-of-different-apis)]. The proposed solution introduces two new layers: a `Serializer` and a `Parser`. The process begins when the middleware pipeline passes an `Ollama::Request` object to the transport layer. A `Serializer` component, corresponding to the request's endpoint (e.g., `Ollama::Serializers::Chat`), is responsible for converting the rich `Request` object into a flat hash suitable for JSON encoding [[292](https://hexdocs.pm/instructor_lite/custom-ollama-adapter.html)]. This responsibility is cleanly separated from the client and middleware, ensuring they remain agnostic to the specifics of the provider's API payload format. Conversely, after the transport receives a raw `Transport::Response`, a `Parser` component (e.g., `Ollama::Parsers::Chat`) takes over, transforming the raw JSON into a typed domain response object [[295](https://ai-sdk.dev/v4/docs/ai-sdk-core/testing)]. This separation of concerns is a proven pattern for creating maintainable and adaptable systems, as it allows changes to be made in one layer without affecting the others [[229](https://sourcegraph.com/docs/technical-changelog), [294](https://github.com/modelcontextprotocol/ruby-sdk/blob/main/conformance/README.md)]. It also facilitates the eventual addition of multiple providers, each with its own unique serialization requirements, without modifying the core logic of the SDK [[160](https://github.com/Jakedismo/codegraph-rust/blob/main/CHANGELOG.md)].

The heart of the new architecture is the middleware pipeline, a concept heavily inspired by Rack and Faraday [[13](https://github.com/igrigorik/em-http-request), [14](https://stackoverflow.com/questions/2256569/what-is-rack-middleware)]. This pipeline serves as the single, composable mechanism for extending the SDK's functionality. Every request flows through this stack, allowing various components to hook into the request/response lifecycle. All extension points, whether for logging, retry logic, caching, or schema validation, share the same fundamental interface: a class with a `call(request)` method that takes a request object and returns a response object [[24](https://www.rubydoc.info/gems/faraday/Faraday/Middleware)]. This common interface simplifies the extension model immensely; contributors only need to learn one pattern to add new features. The pipeline is constructed by composing these middleware handlers, with the final handler being the transport adapter itself [[269](https://github.com/particle-iot/ruby-faraday-middleware/blob/master/lib/faraday_middleware/response/chunked.rb)]. This design is powerful because it enables complex behaviors to be built from small, independent, and testable units of logic. For instance, a `Retry` policy can check the response and decide whether to re-execute the request, while a `Logger` middleware can log the details of the request and response without needing to know about retries or caching [[11](https://platform.claude.com/docs/en/cli-sdks-libraries/middleware)]. While some may initially propose differentiating between "Middleware" and "Policies" based on their function, the most robust design treats them as a single, unified concept organized by namespace for clarity . Observability-focused extensions like `Logger` and `Metrics` would reside in `Ollama::Middleware`, while logic that modifies the request or response, such as `Retry`, `AutoPull`, and `SchemaRepair`, would be in `Ollama::Policies`. They all implement the same `call` contract, but their semantic purpose is distinguished by their module location [[86](https://mattbrictson.com/blog/advanced-http-techniques-in-ruby)].

This capability-aware architecture represents a significant leap in maturity for an AI SDK. Instead of treating models as simple strings, the SDK should fetch and cache detailed information about each model's capabilities [[256](https://rubygems.org/gems/ollama-client/versions/1.1.0)]. When a developer requests a model, e.g., `client.models.fetch("qwen3:8b")`, the result should be a rich `InstalledModel` object that contains a nested `capabilities` object . This `capabilities` object would expose a clear, method-based API, such as `profile.capabilities.tools?`, `profile.capabilities.vision?`, and `profile.max_context_length`. This intelligence is then leveraged by a `CapabilityValidation` policy within the middleware stack. Before a request is ever sent over the network, this policy inspects both the requested features (e.g., `tools:` in a chat call) and the target model's capabilities. If a feature is not supported, the SDK raises a clear, actionable error at the earliest possible stage, preventing unnecessary network latency and downstream failures [[90](https://dev.to/mashrulhaque/stop-paying-openai-free-local-ai-in-net-with-ollama-50k8)]. This proactive validation transforms the SDK from a passive conduit into an intelligent partner that understands the constraints and strengths of the models it interacts with, a hallmark of production-grade software [[105](https://logic.inc/resources/best-tools-multi-llm-applications)]. This design ensures that the SDK remains resilient and performs optimally, aligning with the principles of building predictable LLM-verifier systems [[7](https://arxiv.org/html/2512.02080v2)]. The following table summarizes the proposed architectural layers and their responsibilities, providing a clear blueprint for the SDK's internal organization.

| Layer / Component | Primary Responsibility | Key Characteristics |
| :--- | :--- | :--- |
| **Application Code** | Initiates requests and consumes responses. | Uses high-level DSLs like `Messages`, `Tool`, and `Schema`. Depends on the core SDK. |
| **Ruby Abstractions** | Provides Ruby-native builders and definitions for requests. | Includes `Ollama::Messages`, `Ollama::Tool`, `Ollama::Schema`. Not concerned with transport or JSON. |
| **Core SDK** | Exposes provider-agnostic endpoints (chat, generate, etc.). | Contains the main `Client` class and the middleware pipeline configuration. |
| **Request Object** | An immutable container for all request data. | Holds attributes like `model`, `messages`, `tools`, `stream`. Prevents mutation during processing. [[40](https://softwareengineering.stackexchange.com/questions/278318/should-http-request-response-objects-be-immutable), [84](https://medium.com/rubyinside/building-a-creative-fun-api-client-in-ruby-a-builder-pattern-variation-f50613abd4c3)] |
| **Serializer** | Converts a `Request` object into a provider-specific hash for JSON. | Endpoint-specific (e.g., `ChatSerializer`). Decouples domain logic from payload format. [[292](https://hexdocs.pm/instructor_lite/custom-ollama-adapter.html), [294](https://github.com/modelcontextprotocol/ruby-sdk/blob/main/conformance/README.md)] |
| **Pipeline** | Orchestrates the execution of middleware and the transport. | Implements the Rack-like `call` interface. Manages the chain-of-responsibility. [[13](https://github.com/igrigorik/em-http-request), [14](https://stackoverflow.com/questions/2256569/what-is-rack-middleware)] |
| **Middleware/Policies** | Composable units of logic that extend SDK behavior. | Share a common `call` interface. Handle logging, retry, validation, etc. [[11](https://platform.claude.com/docs/en/cli-sdks-libraries/middleware), [86](https://mattbrictson.com/blog/advanced-http-techniques-in-ruby)] |
| **Transport** | Handles the low-level HTTP/SSE communication. | Abstracts the underlying HTTP library (e.g., Net::HTTP). Returns a `Transport::Response`. [[88](https://www.rubydoc.info/gems/faraday/0.15.4)] |
| **Parser** | Converts a `Transport::Response` into a typed domain object. | Endpoint-specific (e.g., `ChatParser`). Produces objects like `Responses::Chat`. [[229](https://sourcegraph.com/docs/technical-changelog), [295](https://ai-sdk.dev/v4/docs/ai-sdk-core/testing)] |
| **Response Object** | A Ruby-native representation of the API's return value. | Provides clean accessors (e.g., `response.message.content`). Separated from raw transport data. |

By rigorously implementing these foundational principles, `ollama-client` can transcend its current limitations. It will become a system characterized by strong contracts, predictable behavior, and a powerful, unified extension mechanism. This architectural discipline is the prerequisite for achieving the ambitious goal of becoming the definitive Ruby AI SDK—a piece of infrastructure so reliable and ergonomic that developers reach for it instinctively.

## Implementation Roadmap: A Phased Approach to v1.0 Stability and Feature Maturity

Achieving the vision of a foundational Ruby AI SDK requires a systematic and phased implementation strategy, treating the evolution of `ollama-client` as a major rewrite rather than a series of incremental additions . This approach prioritizes establishing a stable, well-defined public API and a robust architectural foundation before expanding into higher-level features and ecosystem integrations. The roadmap is structured around nine key milestones, progressing from initial repository hygiene to the establishment of a mature, production-ready SDK capable of supporting future growth . This disciplined path minimizes technical debt and ensures that each new feature builds upon a solid base, thereby increasing the likelihood of widespread adoption and long-term success.

The first phase, **Milestone 0: Repository Cleanup and API Freeze**, focuses on setting a professional tone and defining the project's public surface area. The immediate priority is to clean up the repository root directory by moving all experimental files (e.g., `devagent_proper.rb`, `market.jpg`) into a dedicated `examples/` directory . This action signals to potential users that the repository is intentional and production-oriented, not just a collection of experiments [[211](https://stackoverflow.com/questions/7860751/git-fatal-unable-to-create-path-my-project-git-index-lock-file-exists)]. Concurrently, the README.md file must be restructured to lead with the most compelling aspects of the SDK: a concise summary of its production-safety guarantees, followed by concrete examples of its superior, typed response objects [[256](https://rubygems.org/gems/ollama-client/versions/1.1.0)]. This reframes the narrative from "wrapper" to "developer experience." The core task of this milestone is to freeze the public API contracts. This involves implementing the foundational classes that will never change in a backward-incompatible way: `Ollama::Request`, `Ollama::Response`, `Ollama::Error`, and the public-facing `Ollama::Client` and `Ollama::Config` classes . Every API endpoint within the SDK must be refactored to use this new request-response contract, routing all traffic through the yet-to-be-built pipeline. This establishes a clear and stable boundary for the SDK's public interface, which is essential for v1.0 [[57](https://docs.readme.com/main/docs/api-reference)].

With the API contracts defined, **Milestone 1: Transport Layer and Compliance Suite** shifts focus to the lowest level of the architecture. The current monolithic transport logic should be extracted into its own namespace, `Ollama::Transport` . This module will serve as the terminal node in the middleware pipeline. Initially, it will contain an adapter for the standard `Net::HTTP` library. Critically, alongside this implementation, a comprehensive compliance suite must be created in a `spec/compliance` directory [[294](https://github.com/modelcontextprotocol/ruby-sdk/blob/main/conformance/README.md)]. This suite will consist of shared RSpec examples that define the expected behavior for every major operation: `chat_compliance_spec.rb`, `generate_compliance_spec.rb`, `streaming_compliance_spec.rb`, `tool_calling_compliance_spec.rb`, and so on [[30](https://raw.githubusercontent.com/lostisland/faraday_middleware/master/README.md)]. The purpose of this suite is to enforce consistency across all future implementations. Any new transport adapter (e.g., one built on `HTTPX`) or a new provider's adapter must pass all of these exact same compliance tests. This practice, borrowed from successful open-source projects like Faraday, ensures that regardless of the underlying transport or provider, the SDK's behavior from the user's perspective remains consistent and predictable [[173](https://lists.opensuse.org/archives/list/factory@lists.opensuse.org/2022/2/?count=200)]. This commitment to conformance is a powerful guarantee of quality and reliability.

**Milestones 2 and 3: Core Engine - Middleware and Policies** constitute the heart of the SDK's new architecture. Here, the abstract pipeline is brought to life. The `Ollama::Pipeline` class is implemented, providing the machinery to compose a stack of middleware handlers and execute them in sequence [[269](https://github.com/particle-iot/ruby-faraday-middleware/blob/master/lib/faraday_middleware/response/chunked.rb)]. Following this, the core policies that provide resilience and intelligence are built. These include `Ollama::Policies::Retry` for handling transient network errors, `Ollama::Policies::AutoPull` for automatically downloading models that aren't present locally, `Ollama::Policies::JsonRepair` and `Ollama::Policies::SchemaRepair` for gracefully handling malformed or invalid responses, and the crucial `Ollama::Policies::CapabilityValidation` for pre-flight checks against model capabilities . As these policies are developed, they are integrated into the SDK's default middleware stack, making the client robust by default. For example, a developer who simply calls `client.chat(...)` will benefit from automatic retries, schema repair, and capability validation without having to explicitly configure any of these features. This phase directly addresses the "production-safe" promise by embedding failure-handling logic deep within the core engine [[256](https://rubygems.org/gems/ollama-client/versions/1.1.0)].

Once the core engine is stable, **Milestone 4: Ruby-Ergonomic DSLs** focuses on elevating the developer experience. This is where the SDK transitions from feeling like an API wrapper to feeling like a native Ruby library. The first step is the creation of the `Ollama::Messages` builder, a fluent interface for constructing the `messages` array in a provider-neutral way, supporting text, images, and other attachments . Next, the `Ollama::Tool` and `Ollama::Schema` DSLs are implemented. These allow developers to define tools and data structures using expressive Ruby code, which the SDK's serializers will then convert into the correct JSON Schema format for the provider [[50](https://python.useinstructor.com/), [240](https://pub.towardsai.net/structured-output-for-llms-in-production-from-json-loads-to-validated-objects-84e14a2504d0)]. For example, a developer defines a tool with `input { string :city }`, and the SDK automatically generates the corresponding JSON Schema and populates the `tools` parameter in the request payload . These DSLs are the SDK's primary competitive advantage, offering a level of ergonomics that direct API calls cannot match. They hide the complexity of JSON construction and validation, reducing boilerplate and minimizing the chance of human error.

Finally, **Milestone 5: Quality Assurance and Testing** aims to remove the largest barrier to adoption: testing. The existing mock transport is a good start, but it needs to be replaced with a comprehensive, first-class testing suite . This involves creating a top-level `Ollama::Testing` module with helper methods like `stub_chat`, `stub_stream`, `stub_error`, and `stub_embeddings` [[295](https://ai-sdk.dev/v4/docs/ai-sdk-core/testing)]. These helpers would allow developers to easily stub out AI provider responses in their unit and integration tests, completely eliminating the need for a live internet connection or expensive LLM API calls during CI/CD runs [[15](https://rubycoder.ai/directory)]. This dramatically speeds up test suites and makes them more reliable. The compliance suite from Milestone 1 becomes mandatory for any new transport or provider, ensuring that the entire ecosystem adheres to the same behavioral standards. Reaching this point signifies that `ollama-client` is not just functional, but truly ready for production use in demanding environments. The following table outlines the proposed timeline and focus for these initial milestones.

| Milestone | Timeline | Focus Area | Key Actions | Outcome |
| :--- | :--- | :--- | :--- | :--- |
| **M0** | Week 1 | Repository & API | Clean repo root, refactor docs, freeze public API (`Request`, `Response`, `Client`). | Professional presence, stable public contract. |
| **M1** | Weeks 2-3 | Transport & Compliance | Create `Ollama::Transport` namespace. Implement `NetHTTP` adapter. Build `spec/compliance` suite. | Decoupled transport, guaranteed behavioral consistency. |
| **M2** | Weeks 4-5 | Middleware Engine | Implement the `Ollama::Pipeline` class and its `call` interface. | Unified extension mechanism. |
| **M3** | Weeks 6-7 | Core Policies | Develop and integrate core policies: `Retry`, `AutoPull`, `JsonRepair`, `SchemaRepair`, `CapabilityValidation`. | Resilient, intelligent, and performant by default. |
| **M4** | Weeks 8-9 | Ruby Ergonomics | Implement `Ollama::Messages`, `Ollama::Tool`, and `Ollama::Schema` DSLs. | Native Ruby developer experience, reduced boilerplate. |
| **M5** | Weeks 10-11 | Testing & QA | Replace mock transport with `Ollama::Testing` helpers (`stub_chat`, `stub_stream`, etc.). Make compliance suite mandatory. | Effortless testing, high confidence in reliability. |
| **v1.0.0** | Week 12 | Release | Merge `v1-rewrite` branch to `main`. Declare public API stable. | Stable, feature-complete, and production-ready SDK. |

Following the stabilization of the core SDK with v1.0, the roadmap continues with the expansion of the ecosystem, starting with framework-specific integrations and eventually multi-provider support . This phased approach ensures that the foundation is rock-solid before attempting to build the more complex and interconnected upper layers of the ecosystem.

## Ruby-Native Abstractions: The Path to Superior Developer Ergonomics

While a robust, production-ready core is the foundation, the true differentiator that elevates `ollama-client` from a utility to an indispensable tool is the creation of deeply integrated, Ruby-native abstractions . These abstractions—namely the Messages builder, Tool DSL, and Schema DSL—are designed to translate the developer's intent expressed in idiomatic Ruby code directly into the structured payloads required by Large Language Model (LLM) APIs. This approach fundamentally shifts the developer experience from manually constructing JSON hashes to declaratively defining interactions, resulting in code that is more readable, less error-prone, and significantly more productive [[50](https://python.useinstructor.com/), [240](https://pub.towardsai.net/structured-output-for-llms-in-production-from-json-loads-to-validated-objects-84e14a2504d0)]. These features are not merely syntactic sugar; they represent a paradigm shift towards treating the AI interaction as a first-class citizen within the Ruby programming language.

The cornerstone of these abstractions is the `Ollama::Messages` builder. Instead of passing a raw array of message hashes to the `chat` method, developers interact with a fluent, chainable object that represents the conversation history . This builder keeps the entire conversation context as a provider-neutral Ruby object, deferring conversion to a provider-specific format until the very end, just before serialization [[288](https://github.com/mock-server/mockserver-monorepo/blob/master/changelog.md)]. This design choice is critical for future-proofing the SDK, as it allows for the seamless addition of new content types (like audio or video) without requiring changes to the core DSL [[44](https://docs.lightningrails.com/features-setup/multi-provider-ai)]. A developer's workflow becomes highly expressive:

```ruby
messages = Ollama::Messages.new
messages.system("You are a helpful assistant.")
messages.user("What is the capital of France?")
messages.assistant("Paris is the capital of France.")
messages.user("Can you tell me about its history?", attachment: Ollama::Attachments::File.new("paris.txt"))
```

This approach contrasts sharply with the traditional hash-based method, which often leads to verbose and nested structures prone to typos. By encapsulating the logic of message construction, the `Messages` builder ensures that the generated payload is always valid and correctly formatted, freeing the developer to focus on the conversational logic itself [[229](https://sourcegraph.com/docs/technical-changelog)]. The ability to inject attachments like files or even images directly into the message stream further enhances its flexibility, mirroring the multimodal capabilities of modern LLMs [[73](https://rubyllm.com/ecosystem/)].

Building upon the `Messages` abstraction, the `Ollama::Tool` and `Ollama::Schema` DSLs provide a powerful mechanism for enabling structured output and function calling. The Tool DSL allows developers to define reusable actions that an LLM can be prompted to execute. A tool is defined as a Ruby class that inherits from `Ollama::Tool`, featuring a descriptive `description`, a declarative `input` block specifying the expected parameters, and a `output` block describing the expected return type . The SDK's serializers are responsible for introspecting this class definition and generating the corresponding JSON Schema that the LLM provider requires for function calling. For example:

```ruby
class WeatherTool < Ollama::Tool
  description "Get the current weather in a given city"

  input do
    string :city, description: "The name of the city"
    string :unit, optional: true, default: "celsius"
  end

  output do
    number :temperature
    string :condition
  end

  def call(city:, unit:)
    # ... logic to fetch weather ...
    { temperature: 23, condition: "Sunny" }
  end
end
```

The developer never needs to write a single line of JSON. The SDK handles the entire translation, serializing the `WeatherTool` class into the `tools` parameter of the API request [[82](https://hanamimastery.com/episodes/10-dry-structs-in-action)]. This pattern is not only more ergonomic but also more maintainable. Changes to a tool's signature are made in one place—the Ruby class—and propagate automatically to the API payload. This approach is analogous to how frameworks like Instructor use Pydantic models in Python to achieve type-safe, structured outputs from LLMs [[51](https://github.com/567-labs/instructor), [240](https://pub.towardsai.net/structured-output-for-llms-in-production-from-json-loads-to-validated-objects-84e14a2504d0)].

Similarly, the `Ollama::Schema` DSL offers a clean, Ruby-centric way to define data structures for generating structured data, such as JSON objects . Instead of writing verbose JSON Schema documents, developers can define a schema using a simple, DSL-based syntax that closely resembles Ruby structs or ActiveModel attributes [[78](https://discourse.dry-rb.org/t/convert-dry-result-to-dry-struct/1030)]. This schema can then be passed to the `generate` or `chat` methods, instructing the LLM to produce a response that conforms to the specified structure. The SDK's serializers automatically compile this Ruby definition into a JSON Schema object and include it in the request, often using provider-specific mechanisms like OpenAI's `response_format: { type: "json_object" }` or Ollama's `format: "json"` parameter [[235](https://docs.litellm.ai/docs/completion/json_mode), [239](https://www.alibabacloud.com/help/en/model-studio/qwen-structured-output)]. This solves a major pain point in AI development: reliably parsing LLM output. Without such a mechanism, developers are forced to either trust the LLM to output perfect JSON (a fragile assumption) or use complex post-processing and error-correction logic [[234](https://www.glukhov.org/llm-performance/benchmarks/llm-structured-output-validation-python/), [237](https://medium.com/@rosgluk/your-llm-json-is-valid-and-still-wrong-12dbbecf1fdc)]. The schema DSL, combined with policies for repairing invalid JSON, provides a robust solution to this problem [[292](https://hexdocs.pm/instructor_lite/custom-ollama-adapter.html)].

The ultimate goal of these abstractions is to create a frictionless developer experience where the underlying technology is almost invisible. The SDK acts as a translator, taking the clean, expressive language of Ruby and converting it into the precise dialect required by the AI provider. This philosophy is evident in other successful Ruby libraries, which prioritize a natural API over strict adherence to external specifications [[2](https://rubyllm.com/overview/)]. For example, the Stripe and Octokit libraries for Ruby have become staples precisely because they feel like Ruby, not just wrappers around REST APIs . The proposed abstractions for `ollama-client` follow this same principle. They are not meant to be a full-fledged programming language for AI, but rather a set of powerful, opinionated helpers that solve common problems in a way that feels intuitive to Ruby developers. The inclusion of a Prompt DSL was debated, with some arguing against inheritance-based approaches in favor of a simpler builder pattern . The `Messages` builder already fulfills this need effectively, providing a flexible and extensible foundation for managing prompts of any complexity, including few-shot learning and conditional logic, without exploding the complexity of the DSL itself [[49](https://dev.to/aairom/bob-strikes-again-pageindex-test-and-implementation-5ae)]. By focusing on these core, high-leverage abstractions, `ollama-client` can deliver a level of productivity and enjoyment that competitors fail to provide, cementing its position as the go-to SDK for Ruby developers.

## Future Ecosystem Vision: Building a Modular, Multi-Provider Platform

The long-term ambition for `ollama-client` extends far beyond serving as a simple Ollama wrapper. The ultimate goal is to establish it as the central pillar of a vibrant and modular Ruby AI ecosystem, supporting a wide array of AI providers and integrating seamlessly with popular Ruby frameworks . Achieving this vision requires a forward-thinking architectural design that anticipates growth and avoids the pitfalls of premature optimization or over-engineering. The strategy involves three distinct but interconnected directions: first, designing the SDK from day one to be multi-provider aware; second, creating a modular ecosystem of framework-specific integration gems; and third, positioning agent orchestration frameworks as applications that depend on the core SDK, not as integral parts of it. This modular, layered approach ensures that the core SDK remains lightweight, stable, and broadly applicable, while the surrounding ecosystem can grow and adapt independently.

The most critical aspect of this future vision is the architectural separation of the SDK from any specific AI provider. Attempting to bake support for OpenAI, Anthropic, and Ollama directly into a single `ollama-client` gem would lead to a bloated, difficult-to-maintain codebase and a lowest-common-denominator API that fails to leverage the unique features of each provider [[102](https://github.com/durableprogramming/durable-llm), [119](https://github.com/BerriAI/litellm)]. The recommended approach is to introduce a provider abstraction layer early in the development process, even if it initially only contains an Ollama provider . This involves defining a generic `AI::Provider` base class that specifies a common interface for core operations like `chat`, `generate`, and `embed` [[9](https://github.com/patterns-ai-core/langchainrb)]. Then, provider-specific adapters are created, such as `Ollama::Provider` and `OpenAI::Provider`, each of which implements this interface according to its own API's nuances [[293](https://tanstack.com/ai/latest/docs/adapters/ollama)]. The main `Ollama::Client` (or a new, more generic `AI::Client`) would be instantiated with a provider object. This design means that switching between providers becomes a simple configuration change in the application's initializer, not a complete rewrite of the business logic [[118](https://github.com/MadBomber/ai_client)]. This pattern is widely used in the Ruby ecosystem for database adapters (e.g., Sequel) and web servers (e.g., Rack), and it has proven to be a highly effective way to build extensible systems [[17](https://dev.to/daviducolo/what-is-rack-middleware-881), [147](https://www.reddit.com/r/ruby/comments/1hhnbhd/whats_wrong_with_ruby_and_ruby_on_rails/)]. The `ai-client` project mentioned in the feedback serves as a perfect template for this abstraction, defining the core contracts while leaving the implementations to provider-specific gems [[66](https://github.com/open-feature/ruby-sdk/issues/220), [161](https://github.com/genkit-ai/genkit)].

Following the establishment of the multi-provider architecture, the next step is to build a modular ecosystem of integration gems. The core `ollama-client` SDK must remain framework-agnostic, with no dependencies on Rails, ActiveModel, or other web frameworks . Its sole responsibility is to provide a robust, transport-agnostic interface to AI providers. All framework-specific conveniences should be extracted into their own, optional gems. The prime example of this is `ollama-client-rails`, which would handle everything related to integrating the SDK into a Rails application . This gem would contain the `Railtie` for automatic configuration loading, generators for scaffolding AI-related directories (`rails g ollama:install`), helpers for ActiveJob workers, ActionCable streaming, and integrations with Rails' caching and instrumentation layers like ActiveSupport Notifications [[44](https://docs.lightningrails.com/features-setup/multi-provider-ai), [87](https://oneuptime.com/blog/post/2026-02-06-trace-ruby-http-clients-faraday-httparty-opentelemetry/view)]. This separation is crucial for several reasons. First, it keeps the core SDK lean and accessible to developers using other Ruby frameworks like Sinatra, Hanami, or Roda, or those building simple command-line applications [[196](https://www.facebook.com/groups/nodejs.egypt/posts/6938163909638888/)]. Second, it creates a clear and maintainable dependency graph. The `ollama-client-rails` gem would simply depend on `ollama-client`, and developers would opt-in to the Rails integration only if needed. This mirrors the successful model of gems like `faraday-retry` or `rack-protection`, where core functionality is extended through small, focused packages [[16](https://clerk.com/docs/reference/ruby/rack), [22](https://github.com/lostisland/faraday_middleware)]. This modular structure allows the ecosystem to grow organically, with community members able to create and distribute their own niche integration gems, such as `ollama-client-pgvector` or `ollama-client-langfuse`, without touching the core SDK [[15](https://rubycoder.ai/directory)].

Finally, the role of the `ollama_agent` project must be clearly defined in relation to the SDK. `ollama_agent` should not be a part of `ollama-client`. Instead, it should be positioned as a higher-level application framework built *on top of* the core SDK . Its purpose is to solve the complex problems of AI orchestration, such as planning, memory management, tool execution loops, and multi-agent collaboration [[33](https://github.com/conductor-oss/ruby-sdk/blob/main/AGENTS.md), [110](https://temporal.io/blog/a-mental-model-for-agentic-ai-applications)]. It would consume the `ollama-client` gem as its primary dependency for all low-level communication with LLM providers. This dependency relationship is vital: improvements made to the core SDK—such as better streaming performance, enhanced error handling, or support for a new provider—automatically benefit `ollama_agent` and all other applications that depend on it. This decoupling allows `ollama_agent` to evolve rapidly and experiment with advanced agent-centric concepts without introducing instability or bloat into the foundational SDK [[67](https://github.com/activeagents/activeagent)]. The architecture would look something like this:
```text
Rails App -> ollama-client-rails -> ollama-client -> [Ollama Provider]
                                    |
                                    v
                               ollama_agent -> Memory, Planning, MCP
```
This layered architecture ensures that each component has a single, well-defined responsibility. The SDK is the universal transport layer. The Rails gem is the framework glue. And the agent framework is the intelligent orchestrator. This clear separation of concerns is the key to building a scalable, maintainable, and ultimately successful ecosystem. By adopting this modular, multi-provider-first approach, `ollama-client` can fulfill its destiny as the definitive Ruby AI SDK, providing a stable foundation upon which a diverse and thriving community of developers can build the next generation of AI-powered applications.

## Production Readiness and Quality Assurance: Ensuring Reliability and Ease of Testing

For `ollama-client` to earn the trust of developers and become the default choice for production applications, it must be engineered for resilience and come with a first-class quality assurance story. This goes beyond simply exposing API endpoints; it requires building in mechanisms for handling failures gracefully, providing comprehensive observability, and, most critically, making testing effortless and deterministic. The feedback from experienced developers highlights that a poor testing story is a major adoption blocker, and a lack of robust error handling undermines the "production-safe" claim [[256](https://rubygems.org/gems/ollama-client/versions/1.1.0)]. Therefore, a significant portion of the effort must be dedicated to implementing a compliance test suite, creating powerful testing helpers, and structuring the SDK to facilitate monitoring and debugging.

A cornerstone of a production-grade SDK is its ability to handle the inevitable failures that occur in distributed systems. Network timeouts, server errors, broken JSON responses, and model unavailability are not edge cases; they are common operational realities . The previously discussed middleware pipeline is the ideal vehicle for implementing these resilience patterns. Policies like `Retry`, which transparently retries failed requests, and `SchemaRepair` or `JsonRepair`, which attempt to salvage malformed responses, transform the SDK from a brittle wrapper into a robust service [[292](https://hexdocs.pm/instructor_lite/custom-ollama-adapter.html)]. However, these policies must be complemented by a rich and granular hierarchy of custom error classes. Instead of a generic `RuntimeError`, the SDK should raise specific exceptions like `Ollama::ConnectionError`, `Ollama::TimeoutError`, `Ollama::ModelNotFound`, and `Ollama::SchemaError` . This allows developers to write targeted rescue blocks in their application code, enabling sophisticated fallback strategies. For instance, a `ModelNotFound` error could trigger an automatic `AutoPull` policy, while a `RateLimitError` could trigger an exponential backoff retry. This proactive and differentiated handling of errors is a hallmark of mature SDKs like the AWS SDK for Ruby or Stripe's libraries [[56](https://docs.amazonaws.cn/en_us/sdk-for-ruby/v3/developer-guide/aws-sdk-ruby-dg.pdf), [61](https://www.rubydoc.info/github/googleapis/google-api-ruby-client/)].

Equally important for production readiness is observability. Developers need to understand what their application is doing when it interacts with an LLM, especially in a distributed tracing context. The SDK should emit structured events using a standard mechanism like `ActiveSupport::Notifications` (for Rails apps) or a pluggable event system [[243](https://gist.github.com/lmullen/a7b157cec3b9259fc5d1)]. Each major operation—`ollama.chat.start`, `ollama.chat.finish`, `ollama.chat.error`—should trigger a notification. These notifications would carry contextual data such as the model being used, prompt and completion token counts, total duration, and any relevant metadata [[87](https://oneuptime.com/blog/post/2026-02-06-trace-ruby-http-clients-faraday-httparty-opentelemetry/view)]. This turns the SDK into a first-class citizen in the application's observability stack, allowing developers to monitor performance, debug issues, and track costs without manual instrumentation. This level of built-in observability is a key feature of modern cloud SDKs and is essential for diagnosing problems in complex, AI-driven systems [[55](https://docs.aws.amazon.com/sdk-for-ruby/v3/api/)].

Perhaps the most critical factor for adoption, especially in enterprise environments, is the testing story. The requirement to have a running Ollama instance or make real API calls to OpenAI/Gemini during automated tests is untenable [[256](https://rubygems.org/gems/ollama-client/versions/1.1.0)]. A truly great SDK provides a powerful mocking and stubbing mechanism that allows developers to control the SDK's behavior in a repeatable and deterministic way [[295](https://ai-sdk.dev/v4/docs/ai-sdk-core/testing)]. The existing mock transport is a good starting point, but it should be superseded by a comprehensive `Ollama::Testing` module with a clean, namespaced API . This module would offer helper methods for stubbing every major SDK call:

```ruby
# Example of proposed testing helpers
stub_chat(content: "Hello, World!")
stub_generate(schema: TradeSignal, content: '{ "direction": "buy", "confidence": 0.95 }')
stub_stream(chunks: ["data: ", "[DONE]"])
stub_error(Ollama::TimeoutError)
```

These helpers would allow developers to simulate any scenario—from successful responses to specific error conditions—with minimal boilerplate. This capability is a major driver for adoption, as it enables fast, reliable, and cost-effective unit and integration tests [[15](https://rubycoder.ai/directory)]. The existence of such a tool removes a significant barrier to entry and demonstrates a deep understanding of the practical challenges developers face. The architecture must support this by separating the logic of sending a request from the logic of receiving a response, making it possible to swap out the transport for a mock implementation in test environments.

Finally, the entire project must be underpinned by a rigorous compliance or conformance test suite. As previously mentioned, this suite of shared examples ensures that every component of the SDK behaves as expected [[294](https://github.com/modelcontextprotocol/ruby-sdk/blob/main/conformance/README.md)]. But it also serves another crucial purpose: it acts as executable documentation. Anyone wanting to contribute a new transport adapter or provider implementation can run the compliance suite to verify that their code meets the required behavioral standards. This formalizes the SDK's contract with its users and contributors, ensuring that the quality and consistency promised in the README are maintained over time. The combination of resilient error handling, deep observability, an exceptional testing story, and formal compliance testing constitutes the complete package of a production-ready SDK. By investing heavily in these areas, `ollama-client` can differentiate itself from competitors and build the trust necessary to become the de facto standard for AI in the Ruby ecosystem.

## Synthesis and Strategic Recommendations

The transformation of `ollama-client` from a promising wrapper into the definitive Ruby AI SDK is a strategic imperative rooted in architectural discipline and a deep understanding of developer needs. The provided materials converge on a clear and coherent blueprint for this evolution, moving beyond a checklist of features to a foundational re-imagining of the project's purpose and structure. The core recommendation is to treat this as a Systematic Rewrite, prioritizing the establishment of a stable, well-defined architecture over the rapid addition of features. Success will be measured not by the breadth of supported endpoints, but by the depth of the SDK's integration into the Ruby ecosystem as a reliable, ergonomic, and extensible foundation for all things AI.

The strategic pivot must be from a narrow "Ollama-first" identity to a broad "Ruby AI SDK-first" identity . This requires a multi-layered architecture that cleanly separates concerns, enabling the SDK to serve a wide range of use cases from simple CLI scripts to complex, multi-provider Rails applications . The architectural pillars for this transformation are immutable request-response contracts, an explicit serializer/parser boundary, and a unified middleware pipeline for all composability needs. These elements, drawn from the patterns of successful Ruby libraries like Faraday, form the bedrock of a maintainable and extensible system [[13](https://github.com/igrigorik/em-http-request), [203](https://honeyryderchuck.gitlab.io/2023/10/15/state-of-ruby-http-clients-use-httpx.html)]. Furthermore, the architecture must be capability-aware from its inception, querying and validating model features before requests are sent to prevent runtime failures and optimize performance .

The implementation roadmap should proceed in a disciplined, phased manner. The initial focus must be on establishing this architectural foundation: cleaning up the repository to project professionalism, freezing the public API contracts, and building a comprehensive compliance suite to guarantee behavioral consistency across transports and providers [[294](https://github.com/modelcontextprotocol/ruby-sdk/blob/main/conformance/README.md)]. Only after this solid core is in place should development proceed to build out the middleware engine and the higher-level, Ruby-native abstractions like the Messages builder, Tool DSL, and Schema DSL. These ergonomic features are the SDK's primary differentiator, providing a developer experience that feels truly native to Ruby and sets it apart from competitors [[50](https://python.useinstructor.com/)]. The entire journey must be guided by a relentless focus on production-readiness, with robust error handling, deep observability through standardized events, and, most importantly, an exceptional testing story that empowers developers to write reliable code without costly or slow external dependencies [[295](https://ai-sdk.dev/v4/docs/ai-sdk-core/testing)].

Looking forward, the ecosystem scope must be built on a modular, multi-provider-first principle. The core `ollama-client` gem must remain provider-agnostic and framework-agnostic. Framework-specific integrations, such as `ollama-client-rails`, should exist as separate gems to keep the core lightweight and accessible to the entire Ruby community . Similarly, the `ollama_agent` project should be positioned as a higher-level application framework that *uses* the SDK, not a component of it. This layered dependency graph ensures that advancements in the core SDK benefit the entire ecosystem automatically, while allowing each part to evolve independently. This modular approach, where each provider and framework integration is a pluggable gem, is the proven path to building a scalable and sustainable open-source platform [[173](https://lists.opensuse.org/archives/list/factory@lists.opensuse.org/2022/2/?count=200)].

In conclusion, the opportunity before the `ollama-client` project is substantial. By embracing this architectural blueprint, it can evolve from a niche tool into the foundational AI infrastructure for the Ruby language. The path forward requires patience and discipline, but the rewards—a trusted, widely adopted, and deeply integrated SDK—are immense. The project should not aim to be "another Ollama client"; it should aim to be the "Faraday of AI for Ruby"—the essential, unopinionated, and incredibly powerful foundation upon which all other Ruby AI endeavors are built.


