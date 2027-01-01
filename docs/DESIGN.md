# Design

Approved palette: Nightboard background #10242E, surface #1D3540, raised #2B4651, text #F2F0E8, muted #B5C7CB, accent #8AD5BF, amber #F1BB70. Shared BoardColors/boardTheme in lib/main.dart. Inter Regular/Medium/Semibold bundled with OFL license; native engine text, Material outline vector icons. No blur or rasterized UI labels. Skia/OpenGL used instead of Impeller on this Android10 Allwinner target. No density/resolution/font-scale changes.

Content drives hierarchy: selected-day full agenda, complete seven-day overview, useful full-height lists and writing. Body16–18sp, titles18–22sp, minimum48dp actions; editor text22sp in a spacious720dp-wide dialog. Header clock is compact. Internal scrolling handles dense contents; dashboard itself does not scroll. Portrait and landscape use independent layouts. Dock is centered/content-sized bottom in landscape, top-left scrollable rail in portrait, 72dp action width.

Initial mockup reference in ../HomeBoard/docs/references/nightboard-approved-colors.png. Mockup-like appearance does not imply pixel-perfect fidelity or verified physical sharpness.

## Historical mockup directions (superseded by implemented 0.1.1 below)
User requests removing the global top header and moving time/day/date/week information to a single combined bottom navigation bar in landscape. Preserve eleven action order, Photo Wall/week navigation access, touch targets and approved Nightboard colors. Notes below Today; compact week Option A. This refinement is visual/specification only; installed0.1.0 has not changed.

Latest navigation refinement: week range/previous/next/Today belong in the Week at a glance header. Bottom bar holds clock/day/date, app navigation and Photo Wall; global top header remains removed in mockups. This supersedes placing week controls in the bottom bar.

Latest clock placement: current time and full day/date belong compactly in Today panel, not bottom menu. Week navigation stays in week header; bottom holds eleven app actions plus Photo Wall. Mockup-only direction.

Landscape menu refinement: content-sized and horizontally centered, not full width. Preserve all actions, Photo Wall and touch targets; fixed modest gaps. This is the latest mockup requirement.

## Implemented0.1.1 direction
User authorizes implementation and device render of the latest mockup. Today/Notes left, complete seven-day week/Scribble center, tall grocery/task lists right. No global header. Time/full day/date inside focus panel; previous/range/next/Today within week header. Centered content-sized bottom dock with eleven ordered actions plus Photo Wall; portrait keeps left rail. Compact day labels14sp, event/body16–18sp with wrapping and minimum48dp actions. Internal scrolling handles unbounded lists.

## 0.1.2 refinements
Week cards use two independent vertical stacks with6dp gaps so a short day does not leave a pair-height hole. Calendar dates/content/order, full-width Sunday and outer placements preserved. List headers offer Compact/Comfortable/Spacious; type stays17sp and targets remain at least48dp. Photo controls use32% idle opacity and100% on touch, a180ms transition and8-second idle timeout, paused during menus/import/confirmation; clock remains readable and opaque.

0.1.3 load preview intentionally fills existing panels without changing their dimensions, typography, theme or density. Test busy calendars, completed list checks and long wrapping entries in landscape and portrait; report visible-capacity limits honestly.

0.1.4: day headers provide calendar date context; fixture appointment titles contain only activity names. No renderer stripping of real user titles. Layout and theme unchanged.

Scribble exploration after0.1.4: user requests Scribble-only interface options; A side review/B bottom tray/C context card are MOCK, selection pending. Same approved palette/native controls and original ink preservation. Proposed title/time prefilling is not implemented. See SCRIBBLE_OPTIONS.md and reference images/prompts.

Multi-item Scribble continuation: paired writing/review mockups extend B. Writing uses full canvas; explicit Review handwriting opens per-passage rows, editable types, missing-field actions and Save selected. Encourage separated thoughts without requiring per-line recognition. Group boundaries need Split/Combine correction. MOCK only; see SCRIBBLE_OPTIONS.md.

## Approved0.1.5 Scribble design
User authorized write-all then explicit review, based on paired batch-write/batch-review concepts (B extension). Full-width native vector canvas while writing; bottom review drawer afterward, compact type/detail/actions per passage, Split/Combine and Save selected. Portrait uses two-line rows and internal scrolling. Preserve palette, original ink, keyboard actions,48dp targets and existing dashboard/dock geometry. Historical A/B/C exploration is superseded for this editor. See INK_REVIEW.md.

0.1.6 review tray uses row count to bound its height instead of reserving half the screen for one row. Use OpenRouter remains a secondary outlined action, with explicit send/replace confirmation. Both native orientations inspected; dashboard geometry and saved layouts unchanged.

0.1.14 review workflow only: existing native controls/theme/dock/dashboard geometry retained. Replace experimental test entrypoints with SuperVL text-send preview and readable internally scrolling passages; existing unchecked review rows and Save selected govern actions.

## 0.1.24 QA refinements

Retain Nightboard base#10242E/surface#1D3540/raised#2B4651, ink#F2F0E8 and accent#8AD5BF with bundled Inter and existing Material vectors. The week is the visual anchor: fixed date/count navigation above the complete scrolling cards, left-aligned focus agenda alongside it. Keep current geometry/settings by default; an opt-in content-focused preset devotes more height to the week and less to sparse focus/notes. Edit mode uses an opaque full-width56dp control strip and a separate clipped live preview below it, with48dp controls and no change to placement/collision rules. No blur, new palette, animation or density adjustment. Photo Fit shows all edges; explicit Fill previews cropping immediately and persists through shared settings.

## 0.1.25 menu simplification and month calendar

User removed AI and Weather from navigation. Keep nine remaining labels in relative order, same72dp items and48dp minimum hit targets, centered bottom dock / top-left portrait rail, plus Photo Wall. Settings has Handwriting AI. Month Calendar uses the same Nightboard/Inter/theme roles, true circular selected/today dates, seven columns and date/count summaries with a complete selected-day agenda alongside in landscape and below in portrait. Planner retains the seven-day navigator and complete event cards. Media chooser uses large80dp labeled buttons; external browser pages are not app-rendered UI. No saved layout or theme migration.
