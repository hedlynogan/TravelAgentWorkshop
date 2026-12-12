# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository layout

Workshop materials for "Build Your Own AI Travel Agent with Apple Foundation Models" (app name: **HelloTravel**). The same iOS app exists in six copies, split by which service does intent routing so the approaches can be compared:

| | Starter (attendee exercise) | Final (reference solution) |
|---|---|---|
| `Claude/` — Claude Messages API | `Claude/TravelApp-Starter/` | `Claude/TravelApp/` |
| `OpenAI/` — OpenAI Decisions API | `OpenAI/TravelApp-Starter/` | `OpenAI/TravelApp/` |
| `JEV/` — TypeSafe Jev System One API | `JEV/TravelApp-Starter/` | `JEV/TravelApp/` |

- **Starter vs final:** the starter has the same files, but key pieces are stubbed with `// implement ...` comments (e.g. `TravelAssistantProfile`, `FlightAssistantInstructions`), `AgentResponse` is reduced to a single `text` field, `ChatMessage` has no result arrays, the preview uses a single plain `LanguageModelSession` with inline instructions, and `classifyIntent` is a stub returning `.flight`. Changes meant for attendees must stay "incomplete" in those places.
- **Claude vs OpenAI vs JEV:** only intent routing differs — `Services/TravelAssistant.swift` (`classifyIntent`), `Models/DTOs.swift` (request/response types), `Networking/APIEndpoints.swift`, `Models/AppConfig.swift` (key). Everything else should stay identical across copies, so apply non-routing fixes to every copy. Don't mix one provider's routing code into another's folder.
- `TravelApp-Starter.zip` / `TravelApp-Final.zip` at the root are the original OpenAI downloads linked from the README; `OpenAI/` was extracted from them (minus `__MACOSX`, `.DS_Store`, `xcuserdata`). Don't rebuild them from the folders.

## Build

Requires Xcode 27+ and iOS 27 SDK. The project uses the newer text-based `project.xcproj` format (not `project.pbxproj`). Each copy has a single target/scheme `TravelApp`; no test target exists. All copies share the project name, so pass a distinct `-derivedDataPath` when building several in parallel.

```sh
# any of {Claude,OpenAI,JEV}/TravelApp or {Claude,OpenAI,JEV}/TravelApp-Starter
xcodebuild -project Claude/TravelApp/TravelApp.xcodeproj -scheme TravelApp -destination 'generic/platform=iOS' build CODE_SIGNING_ALLOWED=NO
```

Running the model requires an Apple Intelligence–capable device with Apple Intelligence enabled. Build settings of note: Swift 6, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`, approachable concurrency on — networking types are explicitly marked `nonisolated`.

## Architecture (final app, `Claude/TravelApp/TravelApp/`)

Request flow for one user prompt:

1. `ChatScreen` calls `TravelAssistant.ask(_:)` (`Services/TravelAssistant.swift`), the `@Observable` object injected via `.environment` in `TravelAppApp`.
2. **Intent routing:** `classifyIntent` POSTs a `ClaudeMessagesRequest` (in `Models/DTOs.swift`) to the Claude Messages API (`APIEndpoints.claudeMessages`) using structured output (`output_config.format` JSON schema with an `enum` of `IntentType.allCases`), then decodes `{"intent": ...}` from the text block. The OpenAI copies instead POST an `IntentClassificationRequest` (a `choice` question) to `https://api.openai.com/v1/decisions` and read `answers[0].choice`. The JEV copies POST a `JevSystemOneRequest` to `https://api.typesafe.ai/v1/systemone` (model `jev-latest`, `state` = prompt, a `choice` question named `intent` whose `criteria` map each `IntentType` raw value to a description) and read `answers.intent.choice` (plus `confidence` and `probabilities`). Jev choice names must match `IntentType` raw values, and question `type` must be lowercase. The returned choice is written to the shared `AssistantIntentSelection.selectedIntent`.
3. **Dynamic profile (Foundation Models):** The single `LanguageModelSession` was created in `TravelAppApp.init` with `TravelAssistantProfile`, a `LanguageModelSession.DynamicProfile` that switches on that same `AssistantIntentSelection` instance. Each case returns a `Profile` built from a `DynamicInstructions` type in `Profiles/Instructions/` that bundles instructions + the relevant `Tool` (`FlightSearchTool`, `HotelSearchTool`, `LocalGuideSearchTool`). Routing therefore works by mutating shared state *before* calling the session — `AssistantIntentSelection` must be the same instance passed to both the profile and `TravelAssistant`.
4. **Structured streaming:** `session.streamResponse(to:generating: AgentResponse.self)` streams a `@Generable` `AgentResponse` (`text` / `flights` / `hotels` / `places`, each optional with `@Guide` rules about when to be nil). Partial snapshots are copied into a placeholder agent `ChatMessage`, whose `*.PartiallyGenerated` arrays drive `FlightCardView`, `HotelCardView`, and `LocalGuideMapView`.

Adding a new travel domain means touching all of: `IntentType` (new case + `title`), a new `DynamicInstructions` + `Tool`, a new case in `TravelAssistantProfile`, a new optional field on `AgentResponse`, a matching field on `ChatMessage`, and a view in `ChatScreen`.

Data sources:
- Flights and hotels come from static JSON gists (`APIEndpoints.flights` / `.hotels`); the tools fetch the full list and filter client-side by city.
- `LocalGuideSearchTool` uses MapKit search, not HTTP.
- `HTTPClient` is a small generic `Resource<T>`-based client; it decodes with ISO-8601 dates and prints raw response bodies.

## API keys

- Claude copies: `AppConfig.anthropicAPIKey` reads `ANTHROPIC_API_KEY` from the process environment (scheme → Run → Environment Variables) and `fatalError`s if missing.
- JEV copies: `AppConfig.jevAPIKey` reads `JEV_API_KEY` and is sent as `Authorization: Bearer <key>`; `fatalError`s if missing.
- OpenAI copies: `AppConfig.openAIDecisionsAPI` reads `OPEN_AI_DECISIONS_API`, but `classifyIntent` currently sends a hard-coded placeholder `"Bearer OPENAI KEY"` — switch to the commented-out `AppConfig` line to use the env var.

Don't commit a real key.

## Git workflow

This clone is a fork: `origin` = `hedlynogan/TravelAgentWorkshop` (push here), `upstream` = `azamsharpschool/TravelAgentWorkshop` (the workshop author's repo; pull only, never push).

Branching uses git-flow (`git flow init -d` defaults): `main` = production, `develop` = integration, plus `feature/`, `release/`, `hotfix/`, `support/` prefixes and no version-tag prefix. Start work with `git flow feature start <name>` off `develop`; don't commit directly to `main` or `develop`. git-flow refuses to start/finish with a dirty tree, so commit or `git stash -u` first.
