# AJ AI Design 04 — UI & Functional Integration Checkpoint
Date: 2026-11-30
Repository: lavsharma2910-dev/AJ-AI-Android
Working branch: feature/design04-real-ui-functions-20261130
Base: feature/update-33-response-speed-hindi-quality

## Project Owner approved design direction
- Use collage image item 04 ("Futuristic AJ AI Mobile App UI") as the visual reference.
- Remove the paper/hand-drawn sketch from the product UI; it is reference material only, not an app screen or asset.
- Do not show a female character/photo. Use the circular holographic AJ AI Core instead.
- Default assistant/core name: "AJ AI". Allow the user to edit the display name in Settings/Profile and persist the choice locally.
- Bottom navigation order: Home, Logout, Settings, Feedback.
- Remove Login from the bottom navigation. This instruction is scoped to the bottom navigation; do not silently remove any separate authentication/guest entry flow.
- Keep the neon blue/purple cyberpunk visual language and dashboard layout from reference 04.
- Add real actions behind controls; no control should be presented as working if it only displays a preview message.

## Functional mapping to implement and verify
| UI control/module | Intended behavior | Current evidence/status at checkpoint |
|---|---|---|
| Home | Return to dashboard/home screen | Existing home screen code exists; integration with Design 04 not yet done |
| Logout | Show confirmation; clear/close guest session safely and return to entry screen as applicable | Existing guest/logout behavior must be reviewed; not yet verified |
| Settings | Open settings/profile screen | Existing profile/settings code exists on the older Design 04 branch; not yet integrated with quality branch |
| Assistant name | Editable, default "AJ AI", persist across app restarts | Not implemented/verified on quality branch |
| Feedback | Open feedback form; validate and save locally or submit only through a verified backend endpoint | Not yet verified; no external submission may be claimed |
| AI Chat | Open existing chat implementation without breaking history/offline queue | Chat implementation exists on base branch; integration/regression test pending |
| Voice AI | Open voice module; clearly mark unavailable until actual voice capture/TTS is implemented | Not verified |
| AI Hub | Open AI Hub; only expose provider actions that are genuinely connected | Existing screen exists on older design branch; integration and provider verification pending |
| Memory, Files, Messaging, Code Studio, Tools, More | Open their respective modules; distinguish implemented functions from placeholders | Module-by-module audit and tests pending |

## Integration guardrails
- Do not overwrite the newer Chat Reliability / Hindi Quality implementation with the older Design 04 branch wholesale.
- Port the approved visual layer into the quality branch in small reviewed changes.
- Preserve chat persistence, message ordering, offline queue, retry safeguards, and backend request contract.
- No production deployment, main-branch merge, account/secret changes, or paid service usage.
- Do not claim an APK is ready until CI build, artifact integrity/signing review, installation, and phone regression are verified.
- Before each code change, create a verified pre-change backup; after each milestone, create and verify a post-change checkpoint.
- Any unresolved or nonfunctional control must be labelled honestly and recorded in the test report.

## Initial repository comparison
- Base branch selected: feature/update-33-response-speed-hindi-quality.
- Existing Design 04 work is on feature/update-34-full-neon-design, which is 46 commits ahead of main but diverges from the selected quality branch.
- The Design 04 branch has a WelcomeScreen, NeonDashboardScreen, HolographicCore, AIHubScreen and ProfileScreen, but its chat implementation must not replace the newer quality branch implementation without a reviewed port.
- Backup branches created before this checkpoint:
  - backup/before-design04-real-ui-20261130 (from main)
  - backup/before-design04-from-quality-20261130 (from feature/update-33-response-speed-hindi-quality)

## Status
- Design selection: APPROVED by Project Owner (reference 04).
- Design specification: RECORDED.
- UI code integration: NOT STARTED.
- Functional wiring: NOT STARTED.
- Automated tests: NOT RUN for this checkpoint.
- APK build / physical-device verification: NOT RUN.
- Production deploy / main merge: NOT AUTHORIZED.
