# Update 33 — Android Device Acceptance Checklist

Date: 2026-12-30
Working branch: `feature/update-33-response-speed-hindi-quality`
Source baseline: `e3aa669f1156dd7afbe6343d073957ca91e4ea58`

## Purpose

Record repeatable physical-device checks for the Update 33 candidate. This document is a test plan only; no device execution is implied by its creation.

## Safety and cost

- Use synthetic, non-sensitive prompts only.
- Do not enter passwords, API keys, personal identifiers, financial details, or private conversations.
- Do not trigger a live AI request unless the operator has independently confirmed that the selected account/model request is within a genuinely free allowance. If not verified, mark live AI cases NOT TESTED.
- Do not change backend credentials, permissions, production data, or deploy the Cloudflare Worker.
- Record outcomes without copying prompts, answers, tokens, headers, or personal data into diagnostics or this document.

## Device and installation

| ID | Check | Acceptance criteria | Status |
|---|---|---|---|
| DEV-01 | Install candidate APK | Installs without package/signature error on the test device. | NOT TESTED |
| DEV-02 | Cold launch | App opens without crash or blank screen. | NOT TESTED |
| DEV-03 | Relaunch | Close and reopen; app remains usable and local chat state behaves as expected. | NOT TESTED |
| DEV-04 | Display scaling | Home and Chat remain readable at the device's normal font/display settings. | NOT TESTED |

## Home and visual core

| ID | Check | Acceptance criteria | Status |
|---|---|---|---|
| UI-01 | Infinity Core | Abstract infinity visual appears; no human avatar is shown. | NOT TESTED |
| UI-02 | Pulse animation | Pulse is smooth; no visible stutter or layout jump during a short observation. | NOT TESTED |
| UI-03 | Orbital rings | Both rings render around the core and animate without clipping. | NOT TESTED |
| UI-04 | Navigation | Home modules open and return without crash or stuck transition. | NOT TESTED |
| UI-05 | Accessibility | Screen reader announces the core with a meaningful label and does not read decorative rings redundantly. | NOT TESTED |

## Chat composer and conversation

| ID | Check | Acceptance criteria | Status |
|---|---|---|---|
| CHAT-01 | Multiline composer | Text area expands up to its designed visible limit and remains usable. | NOT TESTED |
| CHAT-02 | Newline entry | Enter/newline inserts a line break where supported; Send remains an explicit action. | NOT TESTED |
| CHAT-03 | Long message | Long synthetic text can be edited and sent without obscuring controls. | NOT TESTED |
| CHAT-04 | Local history | New Chat and history switching preserve the intended separate conversations. | NOT TESTED |
| CHAT-05 | Offline queue | With network unavailable, pending message behavior is clear; reconnect does not duplicate a message. | NOT TESTED |

## Voice

| ID | Check | Acceptance criteria | Status |
|---|---|---|---|
| VOICE-01 | Permission | Microphone permission is requested only when voice input is invoked. | NOT TESTED |
| VOICE-02 | Speech recognition | Device speech service starts/stops cleanly and reports unavailable service clearly. | NOT TESTED |
| VOICE-03 | Hindi and English | Available device language choices are usable; no claim of recognition accuracy without observed tests. | NOT TESTED |
| VOICE-04 | Spoken reply | Playback, stop, and replay controls behave without overlapping speech. | NOT TESTED |

## Hindi and answer-quality live checks

Use the separate `UPDATE_33_HINDI_ANSWER_QA.md` cases. Execute only when free model usage is verified. Keep outcomes separate from Flutter tests.

## Diagnostics and privacy

| ID | Check | Acceptance criteria | Status |
|---|---|---|---|
| PRIV-01 | Request diagnostics | Only duration/aggregate diagnostic values are recorded; no prompt, answer, token, secret, or PII content. | NOT TESTED |
| PRIV-02 | Error path | Failed request does not expose credentials or raw sensitive request content in UI/logs. | NOT TESTED |
| PRIV-03 | Network timing | Any measured duration is interpreted as client-observed elapsed time, not provider-only inference latency. | NOT TESTED |

## Result recording

For each executed check record PASS, FAIL, or PARTIAL, device/Android version, APK build/run URL, and a short non-sensitive defect description. Keep unexecuted checks as NOT TESTED. Do not mark the app end-to-end complete until required device checks and live-answer checks have actual evidence.

## Current evidence boundary

- GitHub Actions runs #146 and #147 passed source analysis, automated tests, APK build, and artifact upload.
- These CI results do not prove physical-device installation, microphone behavior, screen-reader behavior, or live Gemini answer quality.
- This checklist has not yet been executed on a physical Android device.
