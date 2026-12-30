# Current status

User approved the paired write-all/review design. Installed0.1.6 implements the B batch flow; see INK_REVIEW.md for current code/limits and RELEASE.md for tests. Original raster options below remain historical design references, not proof of integrations. OpenRouter with a personal encrypted on-device key was selected; server proxy/local LLM not selected.

# Historical Scribble pad options and appointment extraction proposal

Status: UI MOCK / field extraction PLANNED. Installed app remains0.1.4/code5. No app source, models, settings, key, provider, firmware, layout, ink, record or APK changed for this design/research task. Microphone investigation remains paused. User clarified that mockups should cover Scribble pad, not Home.

## Current device observation

Captured current device via adb exec-out screencap -p at1920×1080: `artifacts/current-ui-design-review.png` (local ignored evidence, not committed household screenshot). Screen is Scribble pad with original mint handwriting and recognized Tennis6pm text/candidates. No navigation/recognition/conversion was triggered; active review state preserved. Screenshot observes the existing recognition UI; it is not a new offline/accuracy/performance test.

Code confirms why conversion asks for time: InkEditor passes the full edited text through onConvert to eventEditor(prefill:text). eventEditor initializes only the title with that text, date with current focus, start/end null. There is no natural-language field extractor in this Flutter app. ML Kit recognition reads ink; extracting title/date/time is another step. Do not strip title text globally or change existing records to fix this.

## Shared design constraints

Nightboard tokens: background#10242E, surface#1D3540, raised#2B4651, ivory#F2F0E8, muted#B5C7CB, mint#8AD5BF, restrained amber#F1BB70. Inter/native medium sans,17sp body baseline,48dp+ controls, solid native surfaces. Preserve original strokes, manual rectangular selection, pen/eraser/Undo/Clear/manual Recognize selection, editable recognized text, manual Convert to dropdown, candidate alternatives and explicit review/save. No fake automatic classification. Candidate variants move under collapsed Other readings. Full-screen editor retains Back/Done, not the Home dock. Actual ink is independent of theme.

These generated raster images are design references only. They do not prove touch sizing, pixel-fit, parsed data or implemented integration. Any subtle generated shading is not a request for gradients/blur or raster UI; final Flutter UI must retain flat semantic surfaces and native text/vectors.

## A — Focused review

`[              writing canvas              ][review text / type / fields]`
`[Pen Eraser Select Undo Clear | Recognize   ][Review appointment         ]`

Reference: references/scribble-options/option-a.png. Wide left canvas with compact, top-aligned review on right. Predictable location, straightforward correction and form review; narrower writing width. Avoid the current vertically centered panel/empty chrome. Selection type is explicitly chosen by user. Good conservative refinement of current editor.

## B — Bottom review tray (recommendation, not user selection)

`[                         full-width writing canvas                        ]`
`[                    Pen Eraser Select Undo Clear Recognize               ]`
`[recognized text / alternatives][type / title / day / start][Review action ]`

Reference: references/scribble-options/option-b.png. Full width for writing; low horizontal tray brings correction/conversion/fields together and places actions within lower-screen reach. Best landscape starting point for wall use; tray costs some canvas height. Portrait should stack the tray below canvas with an internally scrollable review, not shrink fields. Writing/recognition states should collapse the tray when there is no candidate, without losing current draft on mode/orientation changes. These adaptations remain proposed.

## C — Context card

`[ manual ink selection ][context card: text / type / fields / review]`
`[              canvas remains behind both                         ]`
`[                    drawing tools                                ]`

Reference: references/scribble-options/option-c.png. Review appears beside selected ink, freeing the canvas outside review. Needs careful edge placement, keyboard/orientation handling and stable focus; never cover selected ink or move the card while editing. More interaction complexity than A/B. Current rectangular selection is retained; not a lasso promise.

## Proposed semantic extraction (INK-03 / AI-01, PLANNED)

For manually selected Appointment + recognized Tennis at6pm (or Tennis6pm), proposed draft:

- Title:Tennis
- Start:18:00
- Day:unspecified, or visibly confirm current selected-day context
- End/duration:unspecified

Do not ask user to re-enter the already stated start time. Do not silently invent a date or duration. The existing selected-day default can be shown as an explicit, editable assumption; weekday/relative date parsing must use device-local date/time/timezone context. Text without AM/PM that is ambiguous must request clarification. Review appointment opens the full editor; explicit Save and validated BoardService operations remain mandatory. Original ink and the editable recognized text remain available after conversion/failure/cancel. These drafts in the images are not live results.

Recommended staged architecture:

1. Keep existing local ink-to-text adapter.
2. Add a small deterministic English extractor for clear time/date spans and safe title cleanup. It can fix this example without loading an LLM or a network call. Bounded supported grammar and unknown fields must be explicit; no timing claim before measurements.
3. Optional, opt-in text-only complex-language fallback through one authenticated HTTPS endpoint to OpenRouter. Keep provider credentials server-side; no shared key in APK, no mandatory server for core local functions. Send only corrected selected text/type and required temporal context; never send ink images/strokes or whole household database. No actual upload/API call was made in this task.
4. A compatible model returns a strict structured draft (type/title/nullable date/start/end/missing fields); local validation checks semantics, dates and operations, then user reviews. JSON schema does not ensure semantic correctness. Backend/model never write records or generate SQL/IDs.
5. On timeout/offline/uncertainty keep ink/draft and offer manual fields, not a fake success. Bound latency/output/cost; no arbitrary paid fallback or provider switch.

Local parser versus on-display LLM: measured target is Android10,32-bit ARMv7, approximately2GB total RAM shared with Android/Flutter. A tiny local model might be possible with an appropriate runtime/custom build, but ABI availability, actual resident memory, cold/warm latency and extraction accuracy need on-device benchmarks. Do not claim quick offline LLM support or categorical impossibility. Start with deterministic parser + optional cloud fallback. A separately hosted model on an always-on Mac/LAN is another opt-in option, not required infrastructure.

OpenRouter is a hosted model gateway; a small authenticated proxy/function would be our credential/quota boundary. GitHub Actions builds are not the app's inference backend. Require compatible structured-output model/provider selection, actual latency/accuracy evaluation on representative household phrases, explicit retention/no-training endpoint settings and no request-body logging. ZDR has provider/policy qualifications; do not describe it as an absolute guarantee.

Research: [OpenRouter structured outputs](https://openrouter.ai/docs/guides/features/structured-outputs), [API quickstart](https://openrouter.ai/docs/quickstart), [retention controls](https://openrouter.ai/docs/guides/features/zdr), [LiteRT-LM runtime](https://github.com/google-ai-edge/LiteRT-LM). No model/provider selected or benchmarked; no key requested/copied/configured. Original Kotlin command engine is a useful validated-operations reference (../HomeBoard/docs/ASSISTANT.md); it is not ported merely by proposing this flow.

## Resume

User has not chosen A/B/C. Prompts/source filenames: references/scribble-options/PROMPTS.md. Before implementation, preserve the chosen draft through recognition/type changes/orientation and add meaningful extraction cases (clear/ambiguous times, tomorrow/weekday context, missing date/duration, false-positive numbers, edited OCR, cancellation/stale result, unsupported/malformed cloud output) plus target-device UI/latency checks. No rebuild needed for this documentation/mock-only change.

## Multiple items — write everything, review together (MOCK / PLANNED)

User asks whether to recognize one line at a time or write all thoughts and identify separate items. Recommended default is write all first, then explicit Review handwriting. One thought per line or separated cluster helps; it must not require recognizing every line before continuing. Single-selection recognition remains available. User has not approved an implementation or selected a final design.

Two companion frames extend option B without committing it as the chosen design:

- references/scribble-options/batch-write.png: full canvas, no permanent review drawer while writing. Four handwritten passages, drawing controls and Review handwriting.
- references/scribble-options/batch-review.png: drawer opens after explicit review, original ink remains above. Four indexed passages map to separate rows with editable Convert to suggestions. Tennis tomorrow6pm extracts title/start/day, flags missing duration; milk/eggs/bread becomes a reviewed3-item grocery proposal; task/note rows are checked only as an example of user-reviewed selection. Save selected commits only reviewed rows; no automatic creation. With more rows the drawer must scroll internally, not shrink text/targets.

Grouping is a proposal, not infallible: nearby strokes/spacing/line layout establish candidate passages before text interpretation. A multiline appointment can be one item; a line of grocery nouns can contain several items. Do not hardcode one visual line=one domain record. Users can Split/Combine or select a specific region when grouping is wrong. Bad/unclear recognition must remain visible with its original ink/candidates; never silently discard passages. No spatial grouping/highlighting capability is claimed for the current text-only candidate result.

Implementation still needed: preserve stable source-group/ink-revision links through geometry grouping, per-group recognition and edits; never recognize during an active stroke or accept stale snapshots. Retain stroke originals when split/join/type changes/cancel/offline errors occur. Treat extracted dates/duration as explicit/unknown/context assumptions, not invented values. Category is an editable suggestion in this optional smart review, with manual type choice always available. Optional model sees recognized text and minimal context only, never ink/images/database. All results validate locally and await user confirmation.

Mixed selected actions need a validated atomic BoardService batch operation; current individual editors do not already implement this feature. Track successfully added source passages to avoid creating duplicates on the next review; leave unselected/uncertain items pending and original ink intact. Session/persistence/undo and failure behavior must be specified and tested before claiming implementation. Selecting or converting one group must not accidentally clear, reclassify or save other groups.

Design critique: review frame is the AFTER state and intentionally gives about half the screen to several rows; writing frame restores the full canvas. In a finished review state, the toolbar action should read Refresh review/Read new writing only when ink changed, rather than competing with the drawer's Review handwriting heading. No APK, model/API call, provider credential, app state or device setting changed for these mockups.
