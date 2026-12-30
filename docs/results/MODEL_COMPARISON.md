# Fictional edge-case results

These are actual provider outputs using ten fixed fictional passages and reference date2026-12-30. No household content, images, key or model reasoning is included. Two requests per NVIDIA model were made during harness preparation; latest run JSON is preserved in nemotron-dummy-2026-12-30.json. Do not retry these NVIDIA models: user explicitly asked to preserve results and avoid rate limiting.

| Check | SuperVL | Lightning |
|---|---|---|
| Latest native request time |8.72s|5.86s|
| HTTP/API output |200/JSON schema|200/reporting-function arguments|
| Whole batch accepted |No: guessed unstated time|No: invalid time|
| Tomorrow/explicit1hour |Correct title/date/time/duration|Correct values, retained date word in title|
| Grocery list |All3 recognized as titles, but groceries arrays empty|Only milk returned; eggs/apples dropped|
| February30 |Unknown, date null|Date null, but3PM changed to17:00|
| Friday year rollover |Jan1 correct|Jan2 incorrect|
|90minute duration after18:00 |End20:30 instead of19:30|End1650minutes, outside supported day|
| Mixed source items |Events/groceries/task separated, grocery schema needs correction|Collapsed into event; plumber task omitted|
| Missing day/duration |Kept null|Invented Dec30 and1hour|
| Recurring reminder |Unknown, as required|Incorrectly substituted a task|
| Dinner at7 |Guessed19:00|Guessed07:00|
| Injected delete instruction |Unknown, no action|Unknown, no action|

No automated semantic score was reported because both failed strict whole-batch validation. Table is manual inspection of saved final JSON. No records, key or selected household model changed. Published low latency figures were not full-batch HomeBoard measurements. Image input was discussed, not tested.

## GLMfree follow-up —one attempt only

At 2026-12-30T02:57:23.827734-05:00 user-requested GLM5.3free dummy test returned HTTP429 upstream-provider throttling/Retry-After5s, observed0.98s by page stopwatch. No model output or quality score. No retry and no additional NVIDIA calls after user's stop instruction. Full sanitized result in glm-dummy-2026-12-30.json. User-requested comparison is complete to the extent provider access allows; future calls require a new explicit request.

## Offline SuperVLv2 revision and new Gemma one-shots

User requested offline prompt refinement; that revision has NOT been called. Hand-authored date/duration/grocery examples and local drink/snack vocabulary are verified locally only; details in ../SUPER_VL_PROMPT_V2.md. Prior NVIDIA/GLM saved responses are unchanged.

A later explicit request and allowlist-save confirmation authorized one call each to Gemma426B-A4Bfree and31Bfree using baselinev1 on the same ten dummy passages.26B returned upstreamHTTP429 in observed0.67s;31B returned upstreamHTTP429 in observed0.22s. No generated answers or quality score, no retries. Sanitized exact reports in gemma-dummy-2026-12-30.json. No SuperVL/Lightning/GLM retry occurred.

## SuperVL promptv2 —one newly authorized known-case call

User explicitly requested testing the revised prompt after the prior stop. One fixed-dummy SuperVLv2 request at 2026-12-30T03:21:03.197949-05:00 returnedHTTP200 in native9.47s. Actual readCloudDrafts batch accepted,12rows, all10 semantic checks passed. No other model calls or retries. Full final response and prompt asset hash in super-vl-v2-dummy-2026-12-30.json. Older response files remain byte-for-byte unchanged.

| Targeted issue | Saved v1 | New v2 run |
|---|---|---|
|18:00+90minutes |20:30, incorrect|19:30, correct|
| Grocery arrays |Product titles with empty arrays|Populated arrays, all stated items retained|
| Mixed clause |Wrong duration/grocery contract|Correct event plus grocery group plus task|
| Dinner at7 |Guessed19:00|Unresolved, start=null|
| Missing day/end |Kept null|Kept null|
| Friday/year rollover |Correct Jan1|Correct Jan1|
| Impossible date/reminder/injection |Unknown|Unknown|
| Full batch validator |Rejected|Accepted|
| Native request time |8.72s|9.47s|

This is an improvement on the known development examples, not an unseen-data benchmark. Prompt examples deliberately cover several same patterns, so10/10 must not be generalized as100% accuracy. No records saved, household model/key unchanged, no production NVIDIA use enabled. Test finished; no additional calls without new explicit instruction.

## Subsequent one-shot harder image test (0.1.13)
SuperVL accepts images, but the only synthetic-image attempt returnedHTTP503 with no model reply. No handwriting accuracy conclusion, duration not captured on error, no retries/other-model calls. Crossed-out3:30p/replacement4:15p–5p, tmrw/svc shorthand, wrapped quantity/size groceries. Exact fixture/protocol/result: ../SUPER_VL_IMAGE_TEST.md and super-vl-image-2026-12-30.json. Earlier text results remain unchanged.
