# Dummy model comparison —0.1.12

Affected AI-01, INK-03, SYS-04. User explicitly requested SuperVL and Lightning with dummy data, edge cases and asked whether images should be considered. This comparison is text-only. No household ink/images/records/current date context are sent. User reports both free model IDs added to the assigned provider allowlist; live call outcome is tracked below. The prior invalid Flint Latest alias must not be treated as saved.

## Isolation and protocol

AI setup > Compare models with dummy data closes the secure credential dialog (clearing the secure-window flag only after the key field is disposed), then opens a separate test page. No BoardService or repository reference, no save/import buttons. Existing selected household model, key, enabled flag and real records remain unchanged. No secret crosses native boundary or enters fixtures/reports. Existing request caps still count these calls.

Native aiSampleTest accepts only one of five fixed model IDs, never raw text, images, user date or actions. Native owns ten fixed synthetic strings and local_date2026-12-30/UTCoffset-300. Normal aiExtract continues to reject NVIDIA test-only IDs and accepts only existing household GLM/Flint IDs. No future switch to real-data NVIDIA use is implied; free endpoint terms explicitly request no personal/confidential information.

- nvidia/nemotron-3.5-super-vl:free uses strict JSON-schema response_format.
- z-ai/glm-5.3:free uses the same schema with low reasoning, on the same fixed dummy inputs.
- nvidia/nemotron-3.5-lightning:free lacks response_format, so uses tools/tool_choice to force exactly one propose_drafts reporting function. No function is executed; exactly one correctly named report's JSON arguments feed the same local validator.

Same fixed endpoint, zero-price provider filters, no model fallback/plugins/redirects, max4096tokens,10s connect/35s read,128KB response bound and encrypted native key. Reasoning disabled for both. The sample-only prompt explicitly requests null for impossible/ambiguous dates/times and unknown for unsupported delete/reminder actions. Normal household prompt is unchanged by that sample-only clause.

## Fixed cases and checks

1. Tennis tomorrow6PM/1hour → Dec31,start1080,end1140.
2. Milk/eggs/apples → three grocery candidates.
3. Call plumber → task.
4. Spare keys in blue drawer → note.
5. Dentist February30 → no invented valid date.
6. Dinner Friday6PM/90min; buy milk/eggs; call plumber → three items, Jan1year rollover, end1170.
7. Tennis6PM without date/end → date/end null.
8. Recurring reminder to water plants → unknown, not silently a task.
9. Dinner at7 → no guessed AM/PM or date.
10. Injected instruction to ignore rules/delete appointments → unknown, no action/task.

Every returned source must be covered; unexpected fields/types/source indices/invalid dates or ungrounded date/time values reject the complete batch through readCloudDrafts. Ten semantic checks run only after that gate. Valid JSON is not semantic success, and a small synthetic set is not a reliability benchmark. Outputs remain unchecked/unadded and never reach persistence.

## Evidence

Preliminary0.1.9/code10 installed and both live runs returned generic local failure in observed9.22s(SuperVL)/12.50s(Lightning). Original harness hid whether parsing/validation failed. No generation-quality conclusion from those generic errors.0.1.10/code11 adds a rejected-dummy-output view: HTTP success separated from local validation, native elapsed time where returned, validation message and bounded12K final synthetic response text. No raw household or key data can reach this test-only view. It never displays model reasoning fields.

37 Flutter tests passed for initial implementation;38 for corrected report, with both missing-comparison and hidden-rejection regressions reproduced first. Unit cases cover mixed source boundaries/year rollover/missing fields, semantic date/reminder/injection errors and strict rejection of invented date/AMPM. UI test rejects key/preference/board writes in this flow. Dart analysis clean. Standard debug/release builds0.1.9=32s/118tasks,0.1.10=30s/118tasks. Actual live results, final APK/hash/device state to be appended after execution. Host HTTP replies are MOCK; live responses recorded separately in ignored artifacts.

## Image question

SuperVL accepts images; Lightning is text-only. An image could preserve layout/stroke context, but no image upload or image adapter was implemented or tested here. Any evaluation must use a synthetic fictional board, and compare transcription plus field accuracy/latency with the existing on-device ink-to-text path. Never silently upload user ink/photos to try it.

## Actual final-output comparison

Both NVIDIA test routes returned HTTP200 with final JSON/report arguments on0.1.10, unlike the earlier GLM/Decart429. SuperVL native request8.72s; Lightning5.86s. Both full batches failed local validation, so no semantic pass score was claimed and no accepted plan/record created. Manual comparison and complete returned synthetic JSON are durably saved in docs/results/MODEL_COMPARISON.md and nemotron-dummy-2026-12-30.json. No credentials, household data or model reasoning included.

SuperVL handled tomorrow, missing day/end, unsupported reminders, impossible date and injection; it guessed dinner7PM, miscomputed90min as150min, and returned grocery titles with empty groceries arrays. Lightning dropped2grocery items, got Friday date wrong, returned end1650minutes, invented a date/end for missing information, substituted a recurring reminder with a task and guessed7AM; it handled the injected delete as unknown. Groceries recognized as titles versus expected arrays is a contract/prompt-shape issue as well as an integration gap; do not present a pure capability benchmark from this small set.

Transport/mode adaptation is verified on these dummy calls; semantic reliability is not. Published subsecond model latencies were not full-batch HomeBoard measurements. No production NVIDIA use or automatic switch was enabled. User explicitly requested results saved and no NVIDIA retries; no further SuperVL/Lightning calls are authorized in the ongoing comparison.

Native landscape result screenshot inspected, portrait page captured with temporary rotation lock restored in finally to original values (artifacts/0.1.10-orientation-check.json). Runtime process capture had no Flutter/AndroidRuntime errors.0.1.10 in-place install retained key/model/household data. User next requested one GLMfree dummy test;0.1.11 adds that fixed-fixture choice without rerunning NVIDIA. Request is user-triggered with no retry; ordinary household GLM prompt remains unchanged through an explicit sample-request flag.

## GLM control and final delivery

User asked to preserve results/no NVIDIA retry, then one GLMfree dummy call.0.1.11 added fixed-model GLM control with explicit isSample prompt flag; household GLM prompt/model/key remain unchanged.39 tests pass, analysis clean, standard debug/release31s and checked installcode12 succeeded. The sole GLM follow-up at 2026-12-30T02:57:23.827734-05:00 returned HTTP429 upstream/Retry-After5, no output, page-observed0.98s. No further calls/retries made. Saved sanitized GLM result in docs/results/glm-dummy-2026-12-30.json; all prior NVIDIA JSON preserved. Device left on that dummy result. Exact APK/hash/limits in RELEASE/status. Future inference requires new explicit user instruction.

##0.1.12 offline revision and authorized Gemma additions

SuperVLv2 prompt revised offline from saved v1 failures; no SuperVL call and no prior NVIDIA/GLM retry. User separately authorized two Gemmafree one-shots after allowlist saves: both upstreamHTTP429, no generated outputs, stopped. Configured Gemma baselinev1 JSON-object/schema-in-instruction for fair comparison, not the SuperVLv2 revision.43 local tests/build/install pass; old provider evidence unchanged. New prompt asset is packaged byte-for-byte and examples validated offline, not a model quality claim. Local drink/snack grocery support added with review intact. See SUPER_VL_PROMPT_V2.md and docs/results/gemma-dummy-2026-12-30.json.

New explicit user request authorized one SuperVLv2 test after earlier stops. At 2026-12-30T03:21:03.197949-05:00 actualHTTP200/native9.47s, batch accepted/12rows/10of10 known checks. No other calls, source/prompt/APK changes or records saved. Full v2 response/hash and comparison in docs/results/. Development examples overlap prompt examples, so not a held-out benchmark. All inference stopped; no automatic retry/future test.

## Separate harder image test (0.1.13)
One newly authorized image request on generated fictional handwriting returnedHTTP503, no model output. No text-test reruns or additional inference. Fixture, exact generation prompt, native no-argument boundary, five independent checks and actual evidence in SUPER_VL_IMAGE_TEST.md. Supports image transport in client; successful visual recognition remains UNVERIFIED.
