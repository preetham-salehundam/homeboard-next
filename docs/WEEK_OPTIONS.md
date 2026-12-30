# Week-at-a-glance mockup options

User requests more visual options, possibly smaller dates. Mockups only: the earlier stop on application layout changes remains in effect. Installed0.1.0 and source layout stay unchanged.

Three section-only concepts use the same fictional week and approved Nightboard palette:

- A — Smaller dates: two columns of content-sized day cards, small inline day/date headings and compact time/title rows; Sunday spans final row.
- B — Compact agenda: all seven days as horizontal rows, narrow weekday/date gutter, aligned times and titles, subtle dividers and highlighted focus day.
- C — Weekdays + weekend: five weekday agenda rows left, two weekend cards right. All events listed.

All include Monday–Sunday including the focus day, unlike the installed six-other-days view. Date labels support the event content rather than dominate. Do not reduce event text to fit; no +N replacement or omitted events. The finite-screen busy-week scrolling policy still needs review for final implementation. These generated close-ups are conceptual; no device/layout testing or new APK implied. No option is approved yet.

Prompt set: produce close-ups of the week section in ink/slate/ivory/teal with identical sample appointments, including two-event days and an all-day event; compare compact cards, seven horizontal agenda rows and a weekday/weekend split. Use built-in image generation; previews shown in chat.

## User selection and Notes placement

User likes Option A (compact cards, smaller day/date labels) and requests a Notes section beneath the Today widget. Preserve selected reference in docs/references/week-cards-a.png. Create a full-dashboard visual mockup to assess fit: left Today above a separate Notes panel; center complete Option A week above scribble; right tall groceries/tasks. All seven dates including focused day stay in overview; every event has a time/All day label and remains available without count-only truncation. Notes are separate from handwriting, with Add/edit and bounded internal scrolling. This records design direction, not authorization to replace the installed layout automatically; no source or APK changes in this mockup pass. App remains0.1.0.

## Remove top header; consolidate bottom bar

User requests moving the global time/day/date/week information from the top to the menu bar to reclaim content height. Next landscape mockup removes the complete global header, retains Today over Notes, compact Option A week over Scribble, and tall grocery/task lists. One combined bottom bar contains compact clock/day/date, existing eleven ordered menu actions, week previous/Today/next and Photo Wall access. Do not add another footer row or shrink touch targets/text to fit; ensure the move yields actual extra panel space. Day/date labels inside calendar cards remain meaningful. Portrait behavior still needs design/device validation. Mockup only; no new APK or source layout change.

## Contextual week navigation

User requests moving the week navigation away from the global bottom bar. Latest direction: place previous-week arrow, date range, next-week arrow and Today control together in the Week at a glance panel header. Bottom bar retains clock/day/date, eleven app navigation actions and Photo Wall only. Keep no global top header; do not duplicate week controls. Notes stays beneath Today. Mockup-only revision; no installed app/source change.

## Clock/day/date inside Today

Latest user direction moves current time and full weekday/date into the Today panel, compactly above its agenda. Bottom menu now contains only app navigation and Photo Wall; week arrows/range/Today remain in week-panel header. Global top header remains absent. Do not reintroduce a giant clock or push required Today events out of view; retain useful Notes below Today, complete compact week A and readable lists. This supersedes prior clock/date-in-bottom proposal. Visual mockup only; installed0.1.0/source unchanged.

## Content-sized centered menu

User explicitly requests that the landscape menu bar wrap its contents and remain horizontally centered rather than stretch across the full display. Preserve eleven action order and Photo Wall, readable labels and minimum48dp targets; fixed comfortable gaps, equal visible outer margins. Clock/day/date remain in Today; week controls remain in week panel. This reinforces the earlier content-sized dock requirement and supersedes stretched mockup examples. Visual revision only; no APK/source changes.

## Implementation authorized
User explicitly asks to apply the latest mockup and render it, superseding the earlier pause. Implement final Option A/Notes/clock/week-control/dock design in0.1.1, build/install and inspect ADB screenshots. User additionally requests HD photos to test the real Photo Wall. Actual evidence belongs in RELEASE.md.

## Delivered0.1.1
Latest mockup now implemented and device-rendered at explicit user request. Complete seven-day/Notes/clock/contextual controls/centered dock checked in artifacts/0.1.1-dashboard-final.png. Three HD sample photos imported and tested. Current evidence is RELEASE.md, replacing prior mockup-only/pause statements.
