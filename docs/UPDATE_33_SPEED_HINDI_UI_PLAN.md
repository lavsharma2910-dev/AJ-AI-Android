# Update 33 — Response Speed, Hindi Quality & Premium UI
Status: diagnostic and implementation plan; no release acceptance until CI and device testing pass.

## Scope
- Android client request/response timing and user-visible wait behavior.
- Backend stage timing using safe metrics only.
- Natural Devanagari Hindi language consistency.
- Premium abstract AI Core design, Neon Blue/Purple, responsive small-screen layout.
- Regression testing of existing chat features.

## Baseline facts from source inspection
- Chat currently uses an HTTP POST and awaits the complete response body.
- The inspected request timeout is 60 seconds.
- Streaming is not implemented in this inspected client request path.
- Chat state and offline queue persistence are present; their regression tests remain required.
- Current observed 19–20 second response latency is user feedback, not a benchmark.

## Latency measurement plan
Record only durations and non-sensitive outcome flags. The Android client now emits a debug-only line in the form `AJ_AI_METRIC request_ms=<duration> status=<code-or-none> outcome=<category>`. It measures the HTTP round-trip through response-body completion; it does not include later UI persistence/display work. The diagnostic line never includes message/answer text, prompt history, account identifiers, tokens, or PII. Outcomes are limited to success, HTTP error, network error, and response error. No metric is sent to a separate analytics service. Never log message text, AI answer text, account identifiers, tokens, or personal data.
- Android: request start, response received, decode completed, UI answer displayed.
- Backend: total chat completion duration; primary model attempt duration; fallback used (boolean); HTTP outcome category.
- Compare at least 10 representative requests before and after changes; report median and range. Include Hindi, English, short, multi-part, calculation, and follow-up prompts.
- No target promise (e.g. 2–3 seconds) until results demonstrate it.

## Hindi quality acceptance
- Explicit Hindi preference is respected with natural Devanagari.
- Avoid archaic/overly Sanskritized wording and avoid Hinglish unless user asks.
- One-line questions get concise direct answers.
- Multi-part questions answer each part.
- Ambiguous prompts ask one focused clarification.
- Live facts are not invented when live retrieval is unavailable.
- Contextual follow-up uses prior relevant details without unrelated repetition.

## Premium UI acceptance
- Neon Blue + Purple visual system, abstract holographic/infinity AI Core (no human avatar).
- Home cards and navigation remain tappable and have meaningful destinations or clearly labeled previews.
- No overflow on small screens; accessible text contrast and tap targets.
- Animations remain smooth and do not block chat input.

## Regression matrix
Mark each test PASS / FAIL / PARTIAL / NOT TESTED and attach evidence:
- Home render, AI Core animation, cards, navigation, small-screen layout.
- Chat send/receive, New Chat, History restore, Copy All, Share All, Delete All and confirmation.
- Message selection/copy/share/delete.
- Offline queue persistence, retry and reconnect.
- Hindi/English, follow-up context, arithmetic, multi-part answers, uncertainty.
- Slow network, repeated sends, loading state, response timing.
- Restart persistence, crash/recovery, deletion behavior, no data loss.

## Change/backup discipline
For each significant source change: checkpoint branch/commit -> change -> analyze/test -> build APK -> device test -> fix -> rebuild/retest -> checkpoint successful result. Keep failing experiments on the development branch; do not overwrite the last verified checkpoint.

## Approval boundary
Do not deploy production Cloudflare Worker, merge protected PRs, or publish/release without explicit user approval.


## Verified checkpoint — 24 Nov 2026

- Working branch commit: `f2c7ee78aa1e514cb27a3af7d2380a680cedc84b`.
- CI run: [Build #69](https://github.com/lavsharma2910-dev/AJ-AI-Android/actions/runs/45332936299) — **PASS**.
- Flutter analysis: **PASS** with 23 info-level lint/deprecation findings; no analyzer errors or warnings blocked the run.
- Automated tests: **16/16 PASS** (queue model, request diagnostics, and app startup).
- Release APK: **PASS**, built as `app-release.apk` (51.1 MB).
- APK SHA-256: `9f1668f0c565b2ebe1dc580936710f86f0dcf271fa1fc54eb1100e3af0225bdf`.
- GitHub artifact: `AJ-AI-APK`, artifact ID `14892990929`, expires 22 Feb 2027.
- Request timing is client-side round-trip timing only and is emitted in debug builds as duration/status/outcome fields. No prompt or answer content is written by this metric. Backend stage timing is **NOT IMPLEMENTED**; no Cloudflare production Worker was changed or deployed.
- Device QA is **NOT TESTED**. The current premium neon blue/purple abstract AI Core UI is included. Home modules Voice Chat, Code Studio, Web Search, My Files, Memory, Notifications, and the Avatar/Profile destinations remain preview/placeholders and must not be treated as fully implemented.
- Next gate: install this APK on a physical Android device, verify the existing chat/history/queue actions and home navigation, then record Hindi quality and at least 10 request timings. Keep the build as a test APK, not a public release.


## Install compatibility gate — 24 Nov 2026

The previously confirmed phone build (GitHub Actions build #18, artifact `14245265678`) and the Update 33 test build #69 (artifact `14892990929`) were both downloaded and their APK v2 signing certificates were inspected.

- Earlier build #18 certificate SHA-256: `97ab1c74070fed6543ae61ab8f130bd704b9f1b0dcecced3f95c709531810349`.
- Update 33 build #69 certificate SHA-256: `c7904b93d5ab39327708c989bdd5063d2db9a781751770d30eb77450dcf06174`.
- The signing certificates **do not match**. Android will reject installing #69 as an update over #18.
- **Do not uninstall the existing app** to work around this: local chat history and pending messages may be lost.
- The old runner's private debug signing key is not present in the repository or either APK artifact. A new stable signing key would secure future builds but cannot recreate the old certificate.
- Physical-device QA is **BLOCKED pending a safe install route**. Possible routes requiring user approval: a side-by-side test package with a distinct application ID (separate app data), or a user-approved export/backup process before a fresh install. A persistent signing keystore and GitHub Actions secret also require explicit user approval and only solve future upgrades.
- No signing secrets were created or changed; no app uninstall, data deletion, PR merge, or production deployment was performed.

## Repository audit — 25 Nov 2026

- Requested base commit `9c358ce9bdee255dd2e8d25e080cc1d35a195f7c` was verified to exist. The working branch `feature/update-33-response-speed-hindi-quality` currently points to `49f8d285b66f7a129344d5edd5c1a3885657dacb`; GitHub comparison confirms the requested base is its merge base.
- A recoverable pre-audit checkpoint was created and verified at `backup/update33-before-latency-privacy-20261125`, pointing to `49f8d285b66f7a129344d5edd5c1a3885657dacb`.
- Privacy review of `lib/request_diagnostics.dart`: emitted client diagnostic fields are restricted to elapsed request milliseconds, HTTP status (or `none`), and one of four fixed outcome categories. No prompt, response, account ID, token, or PII is accepted by the metric API.
- Privacy review of `backend/worker.js`: structured console events contain fixed event names, model identifier, success flag, HTTP status, duration milliseconds, and fallback boolean. They do not include request body, prompt, generated answer, API key, or user identifier. This is source inspection only; production logs were not accessed.
- Existing tests in `test/request_diagnostics_test.dart` cover success, HTTP failure, pre-response/network failure, malformed/empty response classification, and idempotent finalization. The success test's exact output regex also guards against extra content fields.
- Android debug metrics are guarded by `kDebugMode`; the Worker logs duration/outcome metadata on the server. No external analytics service is used.
- Last verified CI for this branch: [Build #71](https://github.com/lavsharma2910-dev/AJ-AI-Android/actions/runs/45334026024) — PASS on commit `49f8d285b66f7a129344d5edd5c1a3885657dacb`.
- This run made no application-source or Worker changes. No new CI run was triggered. Physical-device latency sampling (10 representative requests), backend log sampling, and end-to-end Hindi answer-quality verification remain NOT TESTED.


## Conversation reliability audit and fixes — 26 Nov 2026

### Verified source findings
- The backend prompt already requested Devanagari when Hindi is explicitly requested, but did not clearly state that this preference should persist across later short follow-ups when the user types Hinglish. This was a prompt-level instruction gap; model compliance still requires live response testing.
- The Android chat queue can accept another message while a previous request is processing. User messages are appended immediately, while assistant replies were appended only after each request completed. When multiple prompts are queued quickly, an earlier answer can therefore appear after a later user prompt, making the transcript look out of order.
- New chat messages previously had no stable request ID attached to their displayed transcript entry. This prevented reliable association of a delayed reply with its originating user message.
- In saved-history restoration, the code parsed pending queue entries into a temporary list but cleared the active queue without adding the restored entries back. A restored conversation could therefore fail to resume pending work and could overwrite the saved state without those queued items.

### Changes committed on the Update 33 branch
- Backend prompt now treats an explicit Hindi/script choice as a persistent preference across follow-up turns, and says not to switch to English or Romanized Hindi merely because the user types Hinglish. This is an instruction improvement, not proof of model compliance.
- Android now attaches the queue request ID to each new user message and preserves it through current and legacy history loading and saved-conversation restoration.
- When a queued answer arrives, Android inserts it immediately after the matching user message. A duplicate assistant entry with the same request ID is not inserted again. Older messages without IDs retain an append-at-end compatibility fallback.
- Saved-conversation restoration now rehydrates the pending queue from the parsed restored queue entries.

### Checkpoints
- Pre-audit checkpoint: `backup/update33-before-conversation-audit-20261126` (created from the working branch before the first 26 Nov code change; source blob comparisons matched).
- After Hindi preference change: commit `68ca06a293821b3ddc7001ae6b7b987da7fcd32c`; checkpoint `backup/update33-after-hindi-preference-20261126` verified by matching Worker blob SHA.
- Before transcript ordering change: `backup/update33-before-message-order-20261126` verified by matching Android source blob SHA.
- After transcript ordering change: commit `bd2c0246019b0684229548d61bd6db6a1888f4bf`; checkpoint `backup/update33-after-message-order-20261126` verified by matching Android source blob SHA.
- Before saved-history queue restoration fix: `backup/update33-before-history-queue-restore-20261126` verified by matching Android source blob SHA.
- After saved-history queue restoration fix: commit `dfe9cff2eb45e5cc1c6e3ca0efd515354263e19b`; checkpoint `backup/update33-after-history-queue-restore-20261126` verified by matching Android source blob SHA.

### Validation status
- Source review of request-ID propagation, reply insertion, backwards-compatible history loading, and queue rehydration: **PASS (static review only)**.
- GitHub compare from `68ca06a293821b3ddc7001ae6b7b987da7fcd32c` to `bd2c0246019b0684229548d61bd6db6a1888f4bf`: **PASS**, one focused Android source commit.
- Flutter analyze, automated test suite, CI/APK build for the latest 26 Nov commits: **NOT VERIFIED in this audit**.
- Live Hindi model behavior, duplicate-response reproduction, rapid multi-send ordering, pending-queue restore after app restart, and physical-device regression: **NOT TESTED**.
- Live News/search capability remains unsupported by the inspected Worker; no search provider or paid service was added.
- No production Worker deployment, PR merge, release, signing-secret change, or production data change was performed.


## Reliability hardening — 26 Nov 2026 (continued)

### Additional implementation
- Added `lib/chat_context.dart` as a pure, separately testable layer for conversation-context construction, request-ID-based pending-message exclusion, reply insertion, duplicate-reply protection, and per-request retry notices.
- Android chat now delegates its model-history construction and assistant-reply insertion to that helper instead of keeping the logic embedded in the screen widget.
- Context filtering now uses stable request IDs for modern messages, with a text-count compatibility fallback only for legacy messages that have no request ID. This prevents an identical completed question from being removed just because another identical question is still pending.
- Reply insertion is tested against out-of-order completion: even if a later response arrives first, each answer is placed beside its own originating question.
- Failed network attempts now maintain one retry notice per request. Repeated retries replace the same notice, and a successful answer removes it. These notices are excluded from the model's conversation context.
- Added 13 focused regression tests in `test/chat_context_test.dart`: pending-vs-completed identical text, legacy fallback, bounded context, greeting/error filtering, exact reply association, out-of-order completion, duplicate suppression, invalid input, retry-notice replacement, request isolation, and notice cleanup on success.

### New commits and checkpoints
- Added helper and initial tests: commit `966a0cc17939f13205f8b67cc7192f574dc2c87b` (helper), then `97a2a91d32a724cbd674b11a92cf515dfe2dc6b0` (tests); post-change backup `backup/after-reliability-helpers-20261126-0815`.
- Wired helper into Android chat: commit `5276f182c1a315f5725cec827ae9fd4374477b98`; post-change backup `backup/after-reliability-wiring-20261126-0816`.
- Added retry-notice deduplication and cleanup: commit `ea7ae9030725b1b3f294f1c57e7adb2732254af6`; post-change backup `backup/after-retry-notice-fix-20261126-0820`.
- Added explicit out-of-order response regression coverage: commit `a54db6689f355697917c9438d93f934ff4321481`; post-change backup `backup/after-out-of-order-test-20261126-0821`.
- Every post-change backup was created from the exact resulting commit. GitHub compare confirmed the latest post-retry backup and working branch were identical before the later test-only commit; the latest out-of-order backup is based on the latest test commit.

### Validation status
- GitHub source-file fetch and blob checks: **PASS** for the committed helper, Android integration, and tests.
- Static reasoning/review of request-ID matching, legacy fallback, reply association, and retry-notice lifecycle: **REVIEWED; not a substitute for execution**.
- Automated Flutter test run: **NOT YET VERIFIED**. The 13 new tests have been committed but have not been executed in this session.
- Flutter analyze, release APK build, and physical-device regression: **NOT TESTED** for these commits.
- Latest commit combined status endpoint returned no status entries. The workflow-run connector only exposes pull-request-triggered runs, so it did not establish whether the push-triggered APK workflow has completed. Do not infer PASS from the absence of a reported failure.
- Backend Worker remains unchanged since the prior Hindi prompt update. No Cloudflare deployment, paid provider, new API credential, PR merge, signing change, or release was performed.

### Remaining blockers before design work
- Verify the GitHub Actions Flutter analyze/test/APK build for the latest commit and inspect exact logs.
- Resolve the previously documented APK signing-certificate mismatch safely before installing a new build over the existing app. Do not uninstall the existing app or risk local chat data.
- Device-test Devanagari persistence, rapid multi-message queueing, retry recovery, app restart with pending messages, and at least 10 response-time samples.
- Live market/news research is still unsupported by the current Worker. Do not label stale model knowledge as live. Any search provider integration must first meet the zero-cost policy and be reviewed before credentials or external services are introduced.
- Keep premium UI work paused until these core reliability gates are measured and accepted.


## CI verification and latency observability — 26 Nov 2026

### Verified CI result for reliability module
- GitHub Actions run **#101**, run ID `45782195582`, commit `59956e13fead8e36841dfec34e38004e2c9b3f57`: **success**.
- Flutter Analyze command completed successfully with `--fatal-warnings --no-fatal-infos`; it reported 23 info-level deprecation/style notices (not fatal warnings).
- Flutter automated tests: **29 passed**, including all 13 new `chat_context_test.dart` regression tests.
- Release APK build: **success**, APK output reported as 51.1 MB.
- Artifact `AJ-AI-APK`, ID `15098468386`, ZIP size 24,117,375 bytes, SHA-256 `bb1217ba6163ea75b765cb6ddf3d4b901de9b6f9d221ddc762f33314ca3556ff`.
- Artifact link: https://github.com/lavsharma2910-dev/AJ-AI-Android/actions/runs/45782195582/artifacts/15098468386
- This CI run was for commit `59956e13...`, before the subsequent backend telemetry and workflow syntax-check commits. It does not validate those later changes.

### Backend latency telemetry added (not deployed)
- Cloudflare Worker now accepts a validated 32-character request ID from the Android client, or generates a UUID when absent/invalid.
- Structured logs correlate `chat_start`, each `gemini_attempt`, `chat_complete`, `chat_failed`, and invalid-message rejection using that request ID.
- Logs include history count, message length, model name, HTTP status, per-model duration, total server duration, and fallback usage. Prompt text, conversation history, and API credentials are deliberately not logged.
- Successful Worker responses now include `requestId` and `serverDurationMs`; terminal temporary-unavailability responses include those fields plus `retryable: true`.
- No Cloudflare deployment was performed. Production behavior remains unchanged until the user explicitly approves deployment.

### CI hardening
- Added a GitHub Actions step using `node --input-type=module --check < backend/worker.js` so future builds validate Worker module syntax in addition to Flutter analysis, tests, and APK build.
- Pre-change backup: `backup/before-worker-syntax-ci-20261126-0827`.
- Post-change backup: `backup/after-worker-syntax-ci-20261126-0827`.
- Worker telemetry pre-change backup: `backup/before-worker-request-telemetry-20261126-0825`.
- Worker telemetry post-change backup: `backup/after-worker-request-telemetry-20261126-0826`.

### Remaining validation and safety gates
- Wait for the new CI run after commits `a2153386...` and `757e16fa...`; verify Worker syntax-check, Flutter analyze, all tests, and APK build.
- Compare the new APK signing certificate against the previous installed APK before asking the user to install over the existing app. The current workflow generates Android files fresh on each CI run and does not configure a stable release keystore, so do not assume update-compatible signing.
- Device tests remain necessary for Devanagari preference persistence, queue/retry recovery, rapid submissions, saved-history restoration, and real response-time samples.
- Backend telemetry only becomes available in production Cloudflare logs after an approved deployment. Do not deploy automatically.

## Request-size contract audit — 29 Nov 2026

- Verified Update 33 working branch head: `413c92e11329cd37c669695c41cef371dc94894e`; requested base `9c358ce9bdee255dd2e8d25e080cc1d35a195f7c` is an ancestor (29 commits ahead, 0 behind).
- Verified pre-change recovery checkpoint: `backup/before-message-limit-contract-audit-20261129-1049`, pointing to the exact working commit above.
- Backend contract: `backend/worker.js` rejects a current user message longer than 6,000 JavaScript characters with HTTP 400. It also accepts at most the latest 12 history entries and truncates each history item to 4,000 characters.
- Android client review: the chat composer/send path currently has no matching 6,000-character validation or explicit maximum-length UI. It can therefore persist a longer message locally and enqueue it, only for the Worker to reject it. This is a verified client/server contract mismatch; it does not establish that the client has a 20,000-character cap.
- No limit was changed in this audit. Choosing a new supported message size (for example 6,000, 20,000, or a separately designed long-prompt flow) changes the product/API contract and needs Project Owner direction. Until then, preserve the existing backend limit and avoid claiming larger prompt support.
- Automated baseline evidence for the preceding code state: GitHub Actions Build #111 completed `success` on commit `413c92e11329cd37c669695c41cef371dc94894e`; workflow file includes Worker syntax check, Flutter analyze, Flutter tests, and release APK build/upload. This run did not include the documentation-only audit addition.
- No code, backend behavior, secret, deployment, PR, or production setting was changed by this audit entry.
