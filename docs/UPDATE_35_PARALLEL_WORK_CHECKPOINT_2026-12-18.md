# Update 35 — Parallel Feature Development Checkpoint

Date: 2026-12-18
Base commit: b295509c0ca2e829302dc1baa0f28fb11db9095b
Backup branch: backup/update-35-pre-parallel-work-20261218
Working branch: feature/update-35-parallel-voice-hub-modules

## Goal
Move AJ AI forward across Voice Chat, AI Hub, chat reliability, and remaining module foundations in parallel. Hindi response quality remains a regression gate, not the only active workstream.

## Verified preparation
- Backup branch created and verified at the exact base SHA above.
- Working branch created from the same base SHA.
- Added open-source Flutter packages for on-device speech recognition and text-to-speech:
  - speech_to_text ^7.4.0
  - flutter_tts ^4.2.5
- Updated Android CI workflow to add RECORD_AUDIO permission and speech-recognition/TTS package visibility queries.
- Added the Update 35 working branch to Android APK workflow push triggers.
- Copied the guarded Gemini Code Writer workflow, including GEMINI_CLI_TRUST_WORKSPACE=true, onto the Update 35 branch.

## Voice integration design
- Integrate push-to-talk speech recognition into the existing Chat composer, not a disconnected chat screen.
- Recognized speech must populate the existing message composer; sending must use the existing request queue, request IDs, history/context and persistence.
- Add optional spoken assistant replies with stop/replay and device-supported voice selection.
- Keep microphone permission user-triggered; do not record in the background.
- Provide clear errors when the Android speech service or TTS voice is unavailable.
- Do not send audio to a new cloud provider; device speech recognition/TTS only.

## Parallel feature tracks
1. Voice Chat integration and physical-device acceptance tests.
2. AI Hub foundation: agent registry, 1 Main Centre + up to 3 Admin roles + Sub-AI agents; no fake execution or unsupported live status.
3. Chat reliability: queue, retry, context, multiline composer and copy/share/select regression checks.
4. Core modules: make existing module entry points honest and incrementally functional; preserve approved hologram dashboard design.
5. Security and backend audit: CORS, authentication, rate limiting, input limits and privacy review. No production Worker deployment.

## Design constraints
- Restore and preserve approved Dark Navy / Purple / Pink palette and hologram AI Core.
- No human/female avatar.
- Keep the seventh dashboard box intentionally empty.
- Free-first: no paid APIs, subscriptions, credits, hosting upgrades or billing without explicit user approval.

## Gemini workflow limits
- The guarded Gemini workflow can edit only Dart files under lib/ and test/, and JavaScript files under backend/.
- It cannot edit pubspec.yaml, lockfiles, workflows, Android files or docs. Those prerequisites are handled separately.
- It requires the repository GEMINI_API_KEY secret. The secret value must never be printed or committed.
- Gemini must run Flutter analyze/tests and Worker syntax checks before opening its review PR.
- No merge or production deployment is authorized.

## Verification status at checkpoint
- Backup: verified.
- Working branch: created.
- Dependency and Android workflow edits: committed.
- Gemini workflow: copied; manual workflow dispatch and Gemini execution not yet verified.
- Flutter analyze/tests/APK build: pending after Voice code integration.
- Physical Android device QA: pending.
- Production backend: unchanged; no deployment.

## Next action
Run the guarded Gemini Code Writer on target_ref feature/update-35-parallel-voice-hub-modules with a narrowly scoped task to integrate voice input/output into the existing ChatScreen using the new dependencies, preserving queue/history/context. Review Gemini's PR and CI before any merge.
