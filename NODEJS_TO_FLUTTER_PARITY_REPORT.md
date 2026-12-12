# Node.js -> Flutter Functional Parity Report

## Goal

Make `cloud_text_to_speech_flutter` functionally identical to `cloud_text_to_speech_nodejs` while respecting language/runtime differences (TypeScript/Node.js vs Dart/Flutter).

---

## Snapshot (Current State)

- **Node.js version:** `3.0.0` (`cloud_text_to_speech_nodejs/package.json`)
- **Flutter version:** `2.3.2` (`cloud_text_to_speech_flutter/pubspec.yaml`)
- **Source file count:** Node `156` TS files in `src/`; Flutter `93` Dart files in `lib/src/`
- **Test file count:** Node `20` TS files in `tests/`; Flutter `1` Dart file in `test/` (placeholder)

---

## High-Level Difference Summary

1. **Architecture maturity gap**
   - Node has broader shared infrastructure (retry handlers, interceptors, rate limiter, cache/config managers, text+SSML processing pipeline).
   - Flutter has core provider implementations but lacks many cross-cutting runtime and resilience modules.

2. **Feature surface gap**
   - Node exposes more public modules (error handling, HTTP enhancement, cache/rate-limit/retry, richer convert options).
   - Flutter public exports are mainly provider/universal TTS + voices/audio + locale/provider model.

3. **Testing gap (largest risk)**
   - Node has provider/common/universal test suites.
   - Flutter has effectively no package behavior tests.

4. **Version/docs parity gap**
   - Node includes migration docs and broader generated docs pipeline.
   - Flutter docs/changelog are present but less detailed and older feature set.

---

## Detailed Gap Matrix

## 1) Public API / Export Surface

- **Node entrypoint:** `cloud_text_to_speech_nodejs/src/main.ts`
  - Exports provider APIs + universal APIs + common utilities (`tts_error`, retry, interceptors, rate limiter, cache, HTTP proxy base).
- **Flutter entrypoint:** `cloud_text_to_speech_flutter/lib/src/cloud_text_to_speech_base.dart`
  - Exports provider APIs + universal APIs + locale model + provider constants.

**Gap:** Flutter does not expose Node-equivalent common runtime utilities/errors/infrastructure APIs.

---

## 2) Shared/Common Infrastructure

### Present in Node but missing (or significantly reduced) in Flutter

- **Error/reliability**
  - `src/common/errors/retry_handler.ts`
  - `src/common/http/http_interceptors.ts`
  - `src/common/http/http_rate_limiter.ts`
  - `src/common/errors/tts_error.ts`
- **Config/cache**
  - `src/common/config/configuration_manager.ts`
  - `src/common/cache/cache_manager.ts`
- **Text/SSML processing pipeline**
  - `src/common/convert/input/text/*`
  - `src/common/convert/input/ssml/*` (validator/minimizer/splitter/sanitizer)
- **Audio composition helpers**
  - `src/common/convert/audio/audio_joiner.ts`

### Flutter equivalents today

- Locale helpers/models (`lib/src/common/locale/*`)
- Basic logging/helpers (`lib/src/common/utils/*`)
- Base HTTP abstractions (`lib/src/common/http/*`)
- Provider SSML wrappers (`lib/src/{google,microsoft,amazon}/ssml/ssml.dart`)

**Gap:** Flutter has provider-focused implementation, but lacks Node’s richer shared processing/reliability framework.

---

## 3) Provider Implementations (Google / Microsoft / Amazon)

### Similarities

- Both repos implement:
  - Init/config/auth
  - Voices retrieval
  - Audio synthesis (convert/tts)
  - Response mapping for success/failure
  - Universal routing across providers

### Functional mismatches to close

- **Resilience wiring**
  - Node uses retry + optional interceptor stack in provider clients.
  - Flutter clients currently do direct calls with mapper logic but no equivalent retry/rate-limit framework.
- **Convert option richness**
  - Node has granular convert option models (`convert_process_options`, `convert_text_options`, `convert_audio_options`, defaults).
  - Flutter params are simpler and closer to provider request payloads.
- **Input normalization/validation**
  - Node has systematic text/SSML sanitize/split/minimize/validate pipeline.
  - Flutter has sanitizer helpers and provider SSML filtering, but not full equivalent pipeline.

---

## 4) Universal Layer

- **Node universal module** includes dedicated mapper/options architecture (`src/universal/convert/*`, `src/universal/voices/*`, format mappers).
- **Flutter universal module** supports provider switching and mapping, but with fewer option models and fewer integration controls.

**Gap:** Flutter universal API needs richer option compatibility and mapping behavior to fully match Node semantics.

---

## 5) Testing & Quality

### Node tests (present)

- Universal params tests
- Provider params tests (Google/Microsoft/Amazon)
- Common text/SSML processing tests
- Utility tests
- Integration-style universal test file

### Flutter tests (missing)

- No provider/unit tests for params, mappers, response types, auth headers/signing, universal routing, SSML pipeline, locale conversion.

**Gap:** This is the biggest blocker to safely claiming functional parity.

---

## 6) Documentation & Release Tooling

- Node has: `MIGRATION_v3.md`, `DOCUMENTATION.md`, typedoc scripts, generated docs.
- Flutter has: `README.md`, `CHANGELOG.md`, examples, but no equivalent migration doc for parity scope.

**Gap:** Flutter needs migration + compatibility documentation to make parity verifiable for users.

---

## Priority Migration Backlog (Node -> Flutter)

## P0 (Must-have for parity)

1. **Test foundation first**
   - Create Flutter test suites mirroring Node structure:
     - `test/common/...` (text, ssml, helpers)
     - `test/google/...`, `test/microsoft/...`, `test/amazon/...`
     - `test/universal/...`
   - Start by porting all Node params and sanitization tests.

2. **Common processing pipeline parity**
   - Implement Dart equivalents for Node text/SSML processor modules (sanitize/split/minimize/validate).
   - Keep behavior-equivalent output for same inputs.

3. **Reliability stack parity**
   - Add reusable retry handler + configurable backoff.
   - Add optional rate-limit/interceptor-like request enhancer layer (Dart idiomatic wrappers around `http` client).

4. **Universal option parity**
   - Expand universal convert/voices option models to cover Node-level semantics.

## P1 (Strongly recommended)

5. **Cache/config managers**
   - Add Dart cache manager and runtime configuration manager with behavior aligned to Node.

6. **Error model parity**
   - Introduce consistent typed error hierarchy equivalent to Node `tts_error` semantics.

7. **Provider parity checks**
   - Validate Google/Microsoft/Amazon response mapping behavior against Node for same mocked inputs/status codes.

## P2 (Finish and harden)

8. **Docs parity**
   - Add `MIGRATION_v3.md`-style Flutter migration document.
   - Add compatibility matrix in README.

9. **Coverage gate**
   - Add CI checks for test coverage and regression prevention.

---

## Language-Respectful Conversion Rules (Required)

When porting Node behavior to Flutter, preserve behavior, not syntax:

- **Promises/async-await ->** `Future` / `async` / `await`
- **TS interfaces/types ->** Dart classes with `json_serializable` where needed
- **Interceptors/middleware ->** composable Dart client wrappers/decorators
- **Thrown JS errors ->** typed Dart exceptions with equivalent error categories
- **Mutable JS option objects ->** immutable Dart params where possible
- **Node module barrels ->** Dart exports in package entry files
- **Jest tests ->** `flutter_test` unit tests with grouped suites matching Node behavior scenarios

---

## Recommended Execution Plan (4 Waves)

1. **Wave 1: Test harness + parity contract**
   - Define behavior contracts from Node tests/docs.
   - Port critical unit tests first (red -> green flow).

2. **Wave 2: Shared pipeline + reliability**
   - Implement missing common text/SSML/retry/rate-limit/cache/config modules.

3. **Wave 3: Provider & universal alignment**
   - Align API options, mapper behavior, and failure semantics.

4. **Wave 4: Documentation and release**
   - Publish migration notes, compatibility table, and coverage metrics.

---

## Definition of Done (Functional Parity)

Flutter is considered functionally identical when:

- Same input params produce equivalent provider request payloads.
- Same mocked provider responses map to equivalent success/failure result types.
- Same text/SSML inputs are transformed equivalently.
- Universal routing behavior matches Node for provider selection and output formatting.
- Equivalent test suites pass in both repos for core behavior scenarios.

---

## Notes

- This report focuses on **functional parity**. Internal implementation can remain Dart-idiomatic and does not need one-to-one file/class duplication.
- Some Node docs/claims appear ahead of current test reality; parity should be validated against code behavior and executable tests, not docs alone.

---

## Implementation Tracker (Live)

## Done (this session)

1. Added first Wave 1 common processing modules in Flutter:
   - `lib/src/common/convert/input/text/text_minimizer.dart`
   - `lib/src/common/convert/input/text/text_sanitizer.dart`
   - `lib/src/common/convert/input/ssml/ssml_minimizer.dart`
   - `lib/src/common/convert/input/ssml/ssml_validator.dart`

2. Added initial parity-oriented test suites:
   - `test/common/convert/text/text_minimizer_test.dart`
   - `test/common/convert/text/text_sanitizer_test.dart`
   - `test/common/convert/ssml/ssml_minimizer_test.dart`
   - `test/common/convert/ssml/ssml_validator_test.dart`

3. Verification completed:
   - `flutter test` passed (`50` tests total).
   - Lint diagnostics show no errors in changed files.

4. Added text splitting parity foundation:
   - `lib/src/common/convert/input/text/text_options.dart`
   - `lib/src/common/convert/input/text/text_splitter.dart`
   - `test/common/convert/text/text_splitter_test.dart`
   - Implemented Node-equivalent delimiter priority in splitter (`.` -> `;` -> `,` -> space -> hard boundary).

5. Added SSML splitting parity foundation:
   - `lib/src/common/convert/input/ssml/ssml_options.dart`
   - `lib/src/common/convert/input/ssml/ssml_splitter.dart`
   - `test/common/convert/ssml/ssml_splitter_test.dart`
   - Implemented chunk splitting with ancestor tag reopening/closing and SSML delimiter-aware text segmentation.

6. Expanded SSML validator parity:
   - Enhanced `lib/src/common/convert/input/ssml/ssml_validator.dart` with:
     - validation options (`validateAttributeValues`, `allowUnknownElements`, `maxDepth`)
     - attribute-value rules for `time`, `strength`, `level`, `src`
     - max-depth structural validation
   - Expanded tests in `test/common/convert/ssml/ssml_validator_test.dart` to cover new options and behaviors.

7. Added provider-schema and namespace edge-case parity:
   - Added `test/common/convert/ssml/ssml_provider_schema_test.dart` with Google/Microsoft/Amazon sanitizer schema checks.
   - Expanded `test/common/convert/ssml/ssml_splitter_test.dart` with nested-structure chunking scenario.
   - Improved namespace-aware sanitization in `lib/src/common/utils/helpers.dart`:
     - auto-inject namespace declarations for `mstts` and `amazon` when missing
     - preserve prefixed element names (`mstts:*`, `amazon:*`) during allowlist checks
     - preserve prefixed attribute names when validating allowed attributes
     - gracefully handle malformed XML (returns safe empty result instead of throwing)

8. Added deeper SSML sanitizer parity tests:
   - Extended `test/common/convert/ssml/ssml_provider_schema_test.dart` with:
     - deeply nested allowed/disallowed tree case
     - malformed XML handling case
     - unknown namespace tag removal while preserving content

9. Expanded long-corpus split behavior coverage:
   - Extended `test/common/convert/text/text_splitter_test.dart` with:
     - punctuation-heavy long text scenario
     - no-punctuation large block scenario
     - mixed punctuation periods/commas scenario
   - Extended `test/common/convert/ssml/ssml_splitter_test.dart` with:
     - punctuation-heavy SSML corpus scenario
     - no-punctuation SSML corpus scenario

## Still To Do (next implementation steps)

### Immediate (Wave 1 continuation)

1. Port missing text/SSML modules from Node behavior:
   - Remaining `Ssml` parity edge cases mostly around advanced validation metadata/warning richness
2. Expand tests to mirror Node scenarios more closely:
   - Additional exact-output parity assertions where Flutter and Node chunk boundaries are intentionally identical

### Next (Wave 2)

3. Implement reliability layer parity: ✅ completed initial foundation
   - Added retry handler: `lib/src/common/errors/retry_handler.dart`
   - Added rate limiter: `lib/src/common/http/http_rate_limiter.dart`
   - Added request interceptor composition: `lib/src/common/http/http_interceptors.dart`
   - Upgraded `lib/src/common/http/base_client.dart` to centralize:
     - retry policy wiring
     - exponential backoff delays
     - optional rate limiting
     - request interceptor execution
   - Wired provider clients (`google/microsoft/amazon` audio + voices clients) to use `sendWithReliability`.
4. Added reliability tests:
   - `test/common/http/retry_handler_test.dart`
   - `test/common/http/http_rate_limiter_test.dart`
   - `test/common/http/http_interceptors_test.dart`
   - `test/common/http/base_client_reliability_test.dart` (integration-style behavior tests for retry/interceptor/rate-limiter through `BaseClient`).
   - `test/common/http/provider_rate_limit_config_test.dart` (provider config toggles for limiter behavior).

5. Added provider-level rate limiter defaults and toggles:
   - Extended provider init/config models:
     - `InitParamsGoogle` / `ConfigGoogle`
     - `InitParamsMicrosoft` / `ConfigMicrosoft`
     - `InitParamsAmazon` / `ConfigAmazon`
   - New options:
     - `enableRateLimiter` (default `true`)
     - `minRequestIntervalMs` (default `100`)
   - Wired these through provider TTS init calls and into provider audio/voices clients.
   - Added provider-client integration tests:
     - `test/common/http/provider_client_rate_limiter_integration_test.dart`
     - Validates rate-limiter delay behavior in Google voices and Microsoft audio clients when limiter is enabled.

### Later (Wave 3+)

5. Universal option model parity and mapping enhancements.
6. Provider response mapper behavior parity test matrix.
7. Cache/config manager parity and docs/migration parity updates.
