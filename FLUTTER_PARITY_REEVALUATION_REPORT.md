# Flutter vs Node.js Parity Re-evaluation Report

## Scope

This report re-evaluates the current Flutter implementation against Node.js v3 and defines a correction plan to reach functional parity while keeping Dart/Flutter conventions.

Status update (current session):
- Phase A started.
- Added base orchestrators:
  - `lib/src/common/convert/input/text/text_base.dart`
  - `lib/src/common/convert/input/ssml/ssml_base.dart`
- Added typed error scaffold:
  - `lib/src/common/errors/tts_error.dart`
- Routed provider SSML processors through common base:
  - `lib/src/google/ssml/ssml.dart`
  - `lib/src/microsoft/ssml/ssml.dart`
  - `lib/src/amazon/ssml/ssml.dart`
- Expanded public exports in:
  - `lib/src/cloud_text_to_speech_base.dart`
- Added baseline tests:
  - `test/common/convert/text/text_base_test.dart`
  - `test/common/convert/ssml/ssml_base_test.dart`
  - `test/common/errors/tts_error_test.dart`
- Added provider + universal parity tests (runtime mapping, no live API):
  - `test/google/audio/audio_response_mapper_test.dart`
  - `test/microsoft/audio/audio_response_mapper_test.dart`
  - `test/amazon/audio/audio_response_mapper_test.dart`
  - `test/universal/tts/tts_params_mapper_test.dart`

Reference repos:
- Flutter: `cloud_text_to_speech_flutter`
- Node.js: `cloud_text_to_speech_nodejs`

---

## Executive Status

### What is solid (already done and correctly placed)

1. **Common convert foundation exists in Flutter (correct location):**
   - `lib/src/common/convert/input/text/*`
   - `lib/src/common/convert/input/ssml/*`
2. **Common reliability foundation exists in Flutter (correct location):**
   - `lib/src/common/errors/retry_handler.dart`
   - `lib/src/common/http/http_rate_limiter.dart`
   - `lib/src/common/http/http_interceptors.dart`
   - integrated through `lib/src/common/http/base_client.dart`
3. **Provider clients are wired to shared reliability path:**
   - Google/Microsoft/Amazon audio + voices clients use `sendWithReliability(...)`.
4. **Provider-level rate-limiter toggles now exist and are wired:**
   - `enableRateLimiter`
   - `minRequestIntervalMs`
5. **Test progress is strong and growing (common layer):**
   - convert text/ssml suites
   - reliability utility + integration suites

### What is partially done

1. **SSML/text behavior parity** is broad but not yet complete for exact-output contracts in all scenarios.
2. **Reliability behavior** has baseline parity, but Node has richer runtime policies (jitter, broader error policies, richer limiter models).

### What is still missing (high impact)

1. **Public API parity gap**: Flutter does not export most new common modules publicly (Node `src/main.ts` exports many shared modules).
2. **Base orchestration parity gap**: Node has `text_base.ts` and `ssml_base.ts`; Flutter currently has utilities without unified base processors.
3. **Provider/universal parity gap**:
   - limited provider-level behavior tests
   - no comprehensive universal mapping parity suite
4. **Typed error parity gap**:
   - no Node-equivalent `tts_error` taxonomy in Flutter.
5. **Config re-init ergonomics gap**:
   - current `late final` static config approach complicates repeated initialization/testing workflows.

---

## Structure and Placement Review

## Correct placement decisions

- `common/convert/*` under `lib/src/common` is correct.
- `common/http/*` + `common/errors/*` under `lib/src/common` is correct.
- Provider clients using shared base reliability class is correct.

## Placement/naming adjustments recommended

1. Move/rename `lib/src/common/other/voice_names.dart` to align with Node structure:
   - target: `lib/src/common/voices/voices_names.dart`
2. Add explicit base processors to mirror Node architecture:
   - `lib/src/common/convert/input/text/text_base.dart`
   - `lib/src/common/convert/input/ssml/ssml_base.dart`
3. Add missing shared abstractions (if implementing full Node-style parity):
   - `lib/src/common/errors/tts_error.dart`
   - `lib/src/common/http/http_proxy_base.dart`
   - optional: `lib/src/common/cache/cache_manager.dart`
   - optional: `lib/src/common/config/configuration_manager.dart`

---

## Test Coverage Re-evaluation

## Current strengths

- Common text splitting/sanitization/minimization covered.
- SSML sanitizer/validator/splitter/minimizer covered, including namespace and malformed XML handling.
- Reliability utilities and base-client integration covered.

## Main test gaps to close

1. **Provider behavior suites (missing)**
   - `test/google/*`, `test/microsoft/*`, `test/amazon/*` for request/response mapping and auth/signing semantics.
2. **Universal behavior suites (missing)**
   - parity tests for provider selection and mapping consistency.
3. **Exact contract parity tests (partial)**
   - broaden exact-output assertions where behavior must match Node deterministically.
4. **Error model tests (missing)**
   - once typed errors are added, verify retryability/category mapping.

---

## Pending Work Matrix (Priority)

## P0 - Required for practical functional parity

1. Create `text_base` and `ssml_base` orchestration layers and route provider convert paths through them.
2. Add typed error model (`tts_error.dart`) and integrate into mapper/handler boundaries.
3. Expand provider + universal test suites to cover runtime behavior, not just common utilities.
4. Decide and implement public export policy:
   - either match Node-style exports for shared modules
   - or document internal-only intentionally, with migration guidance.

## P1 - Strongly recommended

5. Introduce `http_proxy_base.dart` equivalent.
6. Improve reliability parity:
   - jitter strategy for retry backoff
   - richer retry conditions and optional policy tuning hooks.
7. Stabilize timing-sensitive tests with wider deterministic bounds or fake-time helpers.

## P2 - Parity hardening and maintainability

8. Add cache/config manager equivalents if they are part of required runtime feature set.
9. Align naming/folder semantics with Node for easier long-term parity audits.
10. Add compatibility table (feature-by-feature) to project docs.

---

## Correction Plan (Implementation Order)

## Phase A - Architecture Correction

1. Add `text_base.dart` and `ssml_base.dart`.
2. Route existing convert/split/sanitize/validate flow through those bases.
3. Add `tts_error.dart` and map errors in handlers/mappers.

## Phase B - Behavior Parity

4. Add provider-domain tests (`google`, `microsoft`, `amazon`).
5. Add universal-domain tests mirroring Node test intent.
6. Close exact-output parity assertions for deterministic split/validation scenarios.

## Phase C - API/Structure Finalization

7. Finalize exports (`cloud_text_to_speech_base.dart`) for intended public surface.
8. Apply naming/path alignment improvements (e.g., `voice_names` relocation).
9. Document parity status and intentional differences.

---

## Acceptance Criteria for “Parity Achieved”

Flutter can be considered functionally aligned with Node v3 when:

1. Provider/universal behavior tests exist and pass for key Node contracts.
2. Shared convert pipeline is enforced through base processors (not just utility files).
3. Reliability and error semantics are consistently applied across provider clients.
4. Public API policy is explicit and documented.
5. Remaining differences are intentional, documented, and non-functional.

---

## Immediate Next Actions

1. Route provider convert paths through `text_base.dart` and `ssml_base.dart`.
2. Add first provider behavior test packs:
   - Google: voices + audio happy/error mapping
   - Microsoft: headers/output format behavior
   - Amazon: SigV4 request path behavior
3. Start integrating `tts_error.dart` in common mapper/handler boundaries.
