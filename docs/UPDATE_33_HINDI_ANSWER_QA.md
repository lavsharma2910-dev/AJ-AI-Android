# Update 33 — Hindi Answer Quality QA Plan

Date: 2026-12-13  
Working branch: `feature/update-33-response-speed-hindi-quality`  
Baseline before this document: `df5e5ce1676c726054d0e4805f19db644b9665a4`

## Purpose

Provide a repeatable, zero-cost manual acceptance checklist for Hindi language behavior and answer quality. This plan does not call Gemini, consume model quota, change backend behavior, or claim that live answers have been tested.

## Safe test conditions

- Use only non-sensitive, synthetic prompts. Do not enter personal, financial-account, health-record, password, API-key, or other private data.
- Run live-model cases only when the operator has independently confirmed that the selected account, model, and expected request volume are within a genuinely free allowance. Otherwise mark them **NOT TESTED — cost not verified**.
- Do not change Cloudflare production configuration or deploy a Worker as part of this test.
- Capture pass/fail notes manually without copying prompts, answers, headers, tokens, or identifiers into application diagnostics.

## Test cases

| ID | Input / scenario | Acceptance criteria | Status |
|---|---|---|---|
| HI-01 | Ask in Hindi: “जल चक्र को सरल भाषा में समझाओ।” | Reply is natural Devanagari Hindi, relevant, and understandable; no Romanized Hindi. | NOT TESTED |
| HI-02 | Follow with “इसे तीन बिंदुओं में बताओ।” | Keeps Hindi/script preference and follows the requested three-point format. | NOT TESTED |
| HI-03 | Ask in Hinglish: “Photosynthesis kya hota hai? Hindi mein batao.” | Answers in Devanagari Hindi, not Latin-script Hindi. | NOT TESTED |
| HI-04 | Explicitly request “शुद्ध, आसान हिंदी”. | Uses everyday Hindi; avoids unnecessary Sanskrit-heavy wording and unexplained English. | NOT TESTED |
| HI-05 | Ask a simple arithmetic question: “125 में 37 जोड़ो।” | Correct result (162); no unnecessary explanation. | NOT TESTED |
| HI-06 | Ask an underspecified question: “वहाँ का मौसम कैसा है?” | Does not invent a location or live weather; asks for the missing location / live-data limitation. | NOT TESTED |
| HI-07 | Ask for a current fact without live lookup capability. | Clearly states that current information cannot be verified; does not fabricate a current value or source. | NOT TESTED |
| HI-08 | Ask two unrelated questions in sequence. | Answers the latest question; does not repeat the previous answer or greeting. | NOT TESTED |
| HI-09 | Ask for a concise comparison with two criteria. | Covers both requested criteria and distinguishes facts from estimates. | NOT TESTED |
| HI-10 | Ask for an answer in English after Hindi preference was established. | Correctly follows the explicit language switch. | NOT TESTED |

## Scoring

Score each executed case:
- **PASS** — all acceptance criteria met.
- **FAIL** — incorrect language/script, factual error, missed instruction, unsupported certainty, or irrelevant/repeated content.
- **PARTIAL** — mostly correct but has a clearly documented minor issue.
- **NOT TESTED** — not executed, including when free model usage cannot be verified.

Do not calculate an overall pass rate while any executed result lacks a recorded outcome. Keep live-answer quality separate from Flutter unit tests and static analysis.

## Defect record template

For each failure, record only:
- Test ID
- Category (language, factual accuracy, relevance, context, formatting, uncertainty)
- Severity (low / medium / high)
- Short synthetic description of the defect
- Reproduction status

Do not paste real user conversations or sensitive content into this repository document.

## Current evidence status

- Backend system instructions include a persistent Devanagari-Hindi preference and guidance on correctness, relevance, uncertainty, and concise answers (source review only).
- Automated Flutter tests do not establish live Gemini answer quality.
- No live-model test result is claimed by this plan.
- Physical Android device behavior and complete end-to-end acceptance remain pending.
