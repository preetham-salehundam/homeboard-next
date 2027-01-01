# Panels and layouts

Twelve by twelve logical placement grid, stored separately per orientation. Today4x12, week4x6, ink4x6, groceries4x6, tasks4x6 default landscape. Portrait uses two upper columns for focus/week and writing/lists below. Layouts are view preferences; record data is independent. Edit mode uses actual pan gestures; planPlacement backtracks displaced panels without changing their dimensions and publishes only a fully valid plan. Local outlines preview relocations; empty-cell guides never paint over panels. Impossible moves rejected; individual resize requires space.

Week lists every appointment in each day, including All day; no +N-only substitute. Day cards are content-sized in an internally scrollable region. Today/event/list contents have their own lazy scrolling. Grocery/task editors stay large even when cards are compact. Notes are bounded with internal scrolling; ink opens a full editor. Original app's widget gallery/delete and wider widget catalog are not implemented here.

## 0.1.1 placement
Six-panel landscape defaults on unchanged12×12 grid: Today(0,0,4,6), Notes(0,6,4,6), Week(4,0,5,7), Ink(4,7,5,5), Groceries(9,0,3,6), Tasks(9,6,3,6). New portrait defaults also include Notes. Valid saved five-panel custom layouts are retained; user can explicitly apply current defaults per orientation in Settings. Week has small inline day/date labels, every event with time/All day, and full-width Sunday; no count-only or ellipsis substitution.

0.1.2: week cards use independent two-column stacks (6dp vertical, 8dp horizontal gap; Sunday full width). Grocery/task headers expose one shared list-density preference; minimum row heights 48/56/64dp, card insets 12/16/20dp. Wrapping and internal scrolling preserve content at every density. This does not alter saved grid placements or panel dimensions.

0.1.3 filled sample uses the same panel geometry and body type; long content stays in the existing internal scroll regions. No saved placement changes or density changes. Hourly events can exceed the visible week area, so later day cards require week scrolling.

0.1.4: filled fixture activity titles omit repeated weekday suffixes; header dates still provide context. Real user titles and panel geometry are unchanged.

0.1.5 changes the expanded Scribble editor only; dashboard panel placement/dock/layout geometry unchanged. Full canvas while writing; responsive bottom review with internal lazy scrolling and48dp actions. Original vector painter moved into ink_painter.dart without replacing it with a raster asset.

0.1.6 makes only the expanded review tray content-sized (bounded half-viewport with internal scrolling); no panel coordinates/dock/layout preset changes.

0.1.24 HOME-01/02/03,CAL-11,UI-02: retain default and saved widget bounds. Fixed seven-day navigation with appointment counts supplements (never replaces) complete event cards and the selected-day agenda. Opt-in content-focused landscape: Today4x4, Notes4x3, Ink4x5 left; Week5x12 center; grocery/task3x6 right. Portrait: Today/Notes/grocery/task6x3 down left; Week6x8/Ink6x4 right. Existing layouts are never silently reset. Edit previews reserve a separate handle strip.
