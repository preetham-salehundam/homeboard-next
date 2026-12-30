# Super VL prompt v2 — known-case live test completed

AI-01 / INK-03. User requested better date/duration/grocery instructions using saved model results, without more API calls. A later explicit request and successful allowlist save separately authorized one dummy-only call to each Gemma4free model. That authorization does not permit retesting SuperVL, Lightning or GLM.

## Runtime change

Production prompt asset: android/app/src/main/assets/prompts/super_vl_v2.json. This is runtime application data, not documentation used as a build input. Native loads its instructions and hand-authored JSON examples only for a future explicitly requested SuperVL fixed-dummy test. No ordinary household model/key/setting changes; NVIDIA and Gemma remain excluded from household aiExtract. Other test models retain baselinev1 for comparison consistency. Test reports record prompt version so old v1 responses are not confused with v2.

## Intended contract

- Real calendar dates and correct weekday/year rollover; tomorrow adds one local calendar day. Ambiguous numeric/next-weekday dates stay null. Impossible February30 stays unknown rather than being repaired.
- No inferred AM/PM from dinner or activities. Missing day/end stays null; all-day only when explicit.
- Explicit duration is converted to minutes once.18:00+90min=19:30 (1080+90=1170); no default1hour, truncation or midnight wrapping. Unsupported overnight/conflicting intervals remain unknown with original text.
- One grocery row per shopping clause/list; nonempty groceries array, one product string per item; no grocery-only titles with empty arrays. Other kinds have empty groceries. Mixed shopping/event/task clauses split without loss.
- Beer, wine, drinks, chips, crisps, snacks, soda, juice and water count as groceries in shopping/list context. Preserve quantities and multiword products. Generic drinks remains generic; no invented brands, alcohol type or quantities. Uncertain OCR spelling remains a review candidate, never silently invented/corrected.
- Unsupported reminder/delete instructions stay unknown. Exact existing schema/source references, unchecked human review, no actions/IDs/SQL or extra fields.

## Local grocery fallback

Expanded the small deterministic vocabulary for those drink/snack products plus soft drinks, potato chips, sparkling water and orange juice. Plain beer/drinks/chips now becomes an unreviewed grocery group. Timing context still wins for Drinks Friday6PM; Water plants remains a task. Unknown c chips is preserved verbatim; no automatic correction, record save or invented extra c item. This remains a limited fallback dictionary, not comprehensive semantic recognition.

## Offline evidence and limits

Regression first reproduced missing grocery classification. Runtime prompt examples pass the real readCloudDrafts contract, independent calendar/1170-minute assertions, unknown/missing-field checks and product quantity preservation. Both saved rejected NVIDIA responses still fail validation unchanged: guards were not relaxed to raise scores. Full43 local Flutter tests pass; Dart analysis clean; cached/offline Gradle builds used. At initial delivery, no API call had tested SuperVLv2. The subsequently authorized single known-case result is recorded below; general quality/latency improvement remains unverified. Stronger wording/few-shot examples can help, but deterministic date/duration validation and manual confirmation remain necessary.

Saved v1 provider results in docs/results/nemotron-dummy-2026-12-30.json remain unchanged. The revised prompt examples are human-authored examples, not provider output. No user ink/photo/record/key included. See RELEASE/status for exact APK/device evidence and separate Gemma one-shot outcomes.

## Newly authorized live result

User explicitly asked test the new prompt. One SuperVLv2 fixed-dummy request at 2026-12-30T03:21:03.197949-05:00 returnedHTTP200/native9.47s, accepted by the actual batch validator,12rows and10/10 semantic checks. Corrected90minute end1170, proper nonempty grocery arrays and mixed rows, ambiguous dinner time null; no guessed missing day/end. No other models or retries. Full response in docs/results/super-vl-v2-dummy-2026-12-30.json.

This only demonstrates improvement on this known development batch; several patterns appear in hand-authored examples. No held-out/randomized evaluation or reliability guarantee. Manual review and deterministic safeguards remain. NVIDIA is still dummy-only; no household records, private ink or photos sent/saved. Prompt asset unchanged by the test. No rebuild or repeated automated suite for this documentation-only evidence update. All inference stopped.

## Current continuation0.1.14
Production review now uses prompts/super_vl_text_v3.json, derived from these rules/examples with explicit common shorthand interpretation. v2 is archived under docs/references/prompts/super_vl_v2.json outside build inputs. Earlier result/hash remains historical. No comparison test UI or image inference route remains.
