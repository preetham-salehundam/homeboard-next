# One-shot Super VL image diagnostic (0.1.13)

Affected features: AI-01 / INK-03 / SYS-04. Explicit user request: one handwriting-image test, then made harder before any image inference. This is a separate fixed-fixture diagnostic, not household cloud handwriting support.

Super VL accepts image input and structured output. Current model listing: https://openrouter.ai/nvidia/nemotron-3.5-super-vl:free . Its free endpoint asks users not to upload personal/confidential data; only the generated fictional fixture is sent.

## Protocol and image

Built-in image_gen produced assets/samples/super-vl-handwriting-v1.png (1536×1024). Exact generation prompt, hash and human fixture ground truth: results/super-vl-image-v1-fixture.json. The initial easy generated preview was rejected by the user and was never sent to Super VL or bundled. The chosen image has two groups across four lines: Bike svc tmrw, a canceled3:30p replaced by4:15p–5p, and a wrapped shopping list with2x oat milk, beer and tortilla chips(family size). This is generated legible handwriting, not actual user ink or an adversarial benchmark.

Native aiSampleImageTest accepts no arguments; it reads only the bundled image and fixed reference date2026-12-30/offset-300. One attempt per native app session and per open page, no automatic run/retry. Shared native key/caps/HTTPS/free-only price restriction; key never returned to Dart or host. No board read/save/import or selected-model mutation. Back blocked while bounded request pending. Existing ML Kit/local strokes and household text-review route unchanged.

One multimodal request: v2 extraction prompt plus generic image transcription/grouping/crossout/abbreviation instructions, response schema passages+items, text context with reference date/offset, and image_url data:image/png;base64. NO expected transcription/date/time/items are supplied. Existing v2 few-shot examples remain general development context. No paid fallback, no other-model call.

Evaluation checks five aspects separately: appointment reading, wrapped grocery reading/quantity, corrected appointment date/start/end, three grocery candidates retaining quantity/size, and two-group boundaries. After the reply, strict item validation uses human fixture ground truth locally; a second run of the existing field guard uses model transcription and reports rejection separately. This prevents the tmrw/p shorthand limitation in current text guards from being silently relaxed or hidden. It is still a diagnostic, never a saveable plan.

## Verification

Exactly one authorized request returned HTTP503. No model output, transcription, field extraction or quality score. No retry, other-model call or household-data upload. The displayed “No provider currently meets…” explanation is the app’s generic503 mapping; the precise provider/root cause was not returned in safe diagnostics. Do not call it quota exhaustion, prove lack of image support, or claim poor handwriting recognition. Duration was not captured on this HTTP-error path and is not invented.

Saved immutable attempt: results/super-vl-image-2026-12-30.json. Screenshot artifacts/super-vl-image-result.png shows the actual failed request and disabled test button; portrait capture artifacts/super-vl-image-portrait.png. Both inspected, no clipping; original rotation settings restored. No app-process Flutter/AndroidRuntime error entries. Leave the display on this diagnostic result; no more API calls without a new explicit request.

47 cached Flutter tests pass (four new image checks: independent visual/field checks, strict invalid-field/source rejection, argument-free one-attempt/no-retry behavior and no-save result flow). New test initially failed because image diagnostic was absent. Mocked responses do not establish model accuracy. Dart analysis clean. First native build caught message-construction syntax errors; corrected before final successful standard Gradle offline debug/release build31s/118tasks. ARM32-only APK and exact fixture bytes verified; checked updater installed0.1.13/code14 over0.1.12/code13 with matching identity. No stale APK relabel or changes to launcher/density/firmware/original apps. Actual text model prompt remains v2 unchanged.

APK SHA256: 947c04a22db663d3f30d7ae2e5183ed981a23b75657b399916e602763719fcce. Broader real handwriting, image-to-review integration and local abbreviation support remain unverified/planned. Existing household ML Kit flow and text-only cloud boundary remain unchanged.

## Superseded by0.1.14
User requested removing experiments and using local ML Kit text→SuperVL review. Test pages/native routes and APK fixture removed. Historical generated image archived at docs/references/super-vl-image-v1.png; original v2 prompt at docs/references/prompts/super_vl_v2.json. Saved HTTP503 result remains immutable. Current implementation uses text-v3 only; no image upload.

## Newly authorized0.1.18 follow-ups
Reused fictional fixture only; original historical result above unchanged. New freeSuperVL attempt503; paid models and frontier follow-up in PAID_IMAGE_TESTS.md and results/*.json. GPT passes one known case; no production cloud-image route enabled.
