import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' show PointerDeviceKind;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'domain.dart';
import 'main.dart' show BoardColors;
import 'ink_painter.dart';
import 'ink_review.dart';
import 'ink_review_edit.dart';
import 'ai_setup.dart';
import 'ink_image.dart';

typedef InkImageRenderer = Future<Uint8List> Function(List<InkStroke>);

typedef InkReader = Future<List<String>> Function(List<InkStroke>);

class InkEditor extends StatefulWidget {
  final BoardService service;
  final InkReader? reader;
  final InkImageRenderer? imageRenderer;
  const InkEditor({
    super.key,
    required this.service,
    this.reader,
    this.imageRenderer,
  });
  @override
  State<InkEditor> createState() => _InkEditorState();
}

class _InkEditorState extends State<InkEditor> {
  late List<InkStroke> strokes;
  late List<InkReviewEntry> drafts;
  final canvasScroll = ScrollController();
  double canvasExtent = 2100;
  double get pageHeight {
    double bottom = 0;
    for (final s in strokes) {
      for (final p in s.points) {
        bottom = math.max(bottom, p.y);
      }
    }
    return math
        .max(canvasExtent, ((bottom / 700).floor() + 2) * 700.0)
        .clamp(2100, 1000000)
        .toDouble();
  }

  final history = <List<InkStroke>>[];
  final reviewHistory = <List<InkReviewEntry>>[];
  List<InkPoint> live = [];
  Set<String> selected = {};
  Rect? selection;
  Offset? origin;
  int? activePointer;
  String mode = 'pen';
  bool reviewing = false,
      reading = false,
      rpcActive = false,
      savingBatch = false;
  bool inkDirty = false, draftDirty = false;
  int revision = 0, draftRevision = 0, persisting = 0, request = 0;
  String? inkError, draftError, message;
  String progress = '';
  Future<void> pending = Future.value();
  BoardService get service => widget.service;
  bool get locked => reading || savingBatch || persisting > 0;
  @override
  void initState() {
    super.initState();
    strokes = List.of(service.data.strokes);
    drafts = service.data.inkReview.where((e) => !e.archived).toList();
    reviewing = drafts.any((e) => !e.added);
  }

  @override
  void dispose() {
    request++;
    canvasScroll.dispose();
    super.dispose();
  }

  Future<bool> enqueue(
    Future<void> Function() action,
    VoidCallback success,
    void Function(Object) fail,
  ) {
    final result = Completer<bool>();
    setState(() => persisting++);
    pending = pending
        .then((_) async {
          try {
            await action();
            if (mounted) setState(success);
            result.complete(true);
          } catch (e) {
            if (mounted) setState(() => fail(e));
            result.complete(false);
          }
        })
        .whenComplete(() {
          if (mounted) setState(() => persisting--);
        });
    return result.future;
  }

  Future<bool> persistInk() {
    final snapshot = List<InkStroke>.of(strokes), at = revision;
    inkDirty = true;
    return enqueue(
      () => service.saveInk(snapshot),
      () {
        if (revision == at) {
          inkDirty = false;
          inkError = null;
        }
      },
      (_) => inkError =
          'Ink could not save. Your drawing remains here. Retry before leaving.',
    );
  }

  Future<bool> persistDrafts() {
    final snapshot = List<InkReviewEntry>.of(drafts), at = draftRevision;
    draftDirty = true;
    return enqueue(
      () => service.saveInkReview(snapshot),
      () {
        if (draftRevision == at) {
          draftDirty = false;
          draftError = null;
        }
      },
      (_) => draftError =
          'Review could not save. Your edits remain here. Retry before leaving.',
    );
  }

  void changeInk(List<InkStroke> next, {bool remember = true}) {
    if (remember) {
      history.add(List.of(strokes));
      if (history.length > 80) history.removeAt(0);
    }
    setState(() {
      strokes = next;
      revision++;
      selected = {};
      selection = null;
    });
    persistInk();
  }

  void changeDrafts(List<InkReviewEntry> next, {bool remember = true}) {
    if (remember) {
      reviewHistory.add(List.of(drafts));
      if (reviewHistory.length > 20) reviewHistory.removeAt(0);
    }
    setState(() {
      drafts = next;
      draftRevision++;
    });
    persistDrafts();
  }

  Future<void> finish() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (reading || savingBatch || live.isNotEmpty) return;
    await pending;
    if (!mounted) return;
    if (inkDirty || draftDirty) {
      setState(
        () => message =
            'Save your ink and review edits with Retry save before leaving.',
      );
      return;
    }
    Navigator.pop(context);
  }

  void cancelReading() {
    setState(() {
      request++;
      reading = false;
      progress = '';
      message = 'Review stopped. Completed passages and original ink are kept.';
    });
  }

  Future<List<String>> read(List<InkStroke> values) async {
    if (widget.reader != null) return widget.reader!(values);
    return await AndroidBoardRepository.channel
            .invokeListMethod<String>('recognize', {
              'strokes': values.map((s) => s.toJson()).toList(),
            })
            .timeout(const Duration(seconds: 90)) ??
        [];
  }

  Future<void> saveReadyKimiRows(List<InkReviewEntry> rows) async {
    final candidates = rows.where(
      (e) => !RegExp(
        r'\b(every|daily|weekly|monthly|yearly|recurring|repeat|remind|reminder|alarm|notify|delete|cancel|remove)\b',
        caseSensitive: false,
      ).hasMatch(e.rawText),
    );
    final ready = candidates
        .where(
          (e) =>
              (e.kind == 'grocery' ? e.copy(itemsReviewed: true) : e).problem ==
              null,
        )
        .map((e) => e.id)
        .toList();
    if (ready.isEmpty) {
      setState(
        () => message =
            'Some details are missing. Complete the remaining rows to save.',
      );
      return;
    }
    setState(() {
      reading = false;
      savingBatch = true;
    });
    try {
      final count = await service.commitInkReview(
        ready,
        acceptValidatedGroceries: true,
      );
      final savedRevision = service.data.revision;
      if (!mounted) return;
      setState(() {
        drafts = service.data.inkReview.where((e) => !e.archived).toList();
        draftRevision++;
        draftDirty = false;
        reviewHistory.clear();
        reviewing = drafts.any((e) => !e.added);
        message =
            '$count ${count == 1 ? 'item' : 'items'} saved.${reviewing ? ' Remaining items need manual attention.' : ''} Original handwriting is kept.';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$count items saved'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              if (service.data.revision != savedRevision || !service.canUndo) {
                return;
              }
              await service.undo();
              if (!mounted) return;
              setState(() {
                drafts = service.data.inkReview
                    .where((e) => !e.archived)
                    .toList();
                draftRevision++;
                reviewing = true;
                message = 'Save undone. Items remain as drafts.';
              });
            },
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => savingBatch = false);
    }
  }

  Future<void> reviewImageInk(
    List<InkStroke> values, {
    List<InkReviewEntry> replacing = const [],
  }) async {
    if (locked || rpcActive || activePointer != null) return;
    if (values.isEmpty || values.length > 2000) {
      setState(
        () => message =
            'Select a smaller handwriting area. Original ink is kept.',
      );
      return;
    }
    final ticket = ++request, at = revision;
    final oldIds = replacing.map((e) => e.id).toSet();
    setState(() {
      reading = true;
      rpcActive = true;
      reviewing = true;
      message = null;
      progress = 'Preparing handwriting image…';
    });
    try {
      if (replacing.isEmpty) {
        final pendingEntry = InkReviewEntry(
          id: newId(),
          rawText: '',
          title: 'Handwriting awaiting review',
          strokeIds: values.map((e) => e.id).toList(),
        );
        oldIds.add(pendingEntry.id);
        setState(() {
          drafts = [...drafts, pendingEntry];
          draftRevision++;
        });
        if (!await persistDrafts()) return;
      }
      final png =
          await (widget.imageRenderer?.call(values) ?? renderInkImage(values));
      if (!mounted || ticket != request || at != revision) return;
      setState(() => progress = 'Reading handwriting with Kimi…');
      final now = DateTime.now();
      final response = await extractImageWithKimi(png, now);
      if (!mounted || ticket != request || at != revision) return;
      final parsed = readKimiImageDrafts(response, values, now);
      reviewHistory.add(List.of(drafts));
      if (reviewHistory.length > 20) reviewHistory.removeAt(0);
      setState(() {
        drafts = [...drafts.where((e) => !oldIds.contains(e.id)), ...parsed];
        draftRevision++;
        message =
            'Kimi suggestions ready. Missing day uses the next occurrence; missing duration uses 60 minutes. Ready items will be saved automatically.';
      });
      if (!await persistDrafts()) return;
      if (!mounted || ticket != request || at != revision) return;
      await saveReadyKimiRows(parsed);
    } catch (e) {
      if (mounted && ticket == request) setState(() => message = aiMessage(e));
    } finally {
      if (mounted) {
        setState(() {
          rpcActive = false;
          reading = false;
          progress = '';
        });
      }
    }
  }

  Future<void> reviewInk() async {
    if (locked || rpcActive || activePointer != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await pending;
    if (!mounted || inkDirty || draftDirty) return;
    final handled = [...drafts, ...service.data.inkReview.where((e) => e.added)]
        .where((d) => d.added || d.rawText.isNotEmpty || d.title.isNotEmpty)
        .expand((d) => d.strokeIds)
        .toSet();
    final fresh = strokes
        .where(
          (s) =>
              !handled.contains(s.id) &&
              (selected.isEmpty || selected.contains(s.id)),
        )
        .toList();
    if (fresh.isEmpty) {
      setState(() {
        reviewing = true;
        message = drafts.isEmpty
            ? 'Write something first, then review it.'
            : 'This ink is already in the review list. Edit its row, or remove an unsaved draft to read it again.';
      });
      return;
    }
    final entryRevision = revision, setupTicket = ++request;
    setState(() {
      reading = true;
      progress = "Checking smart review…";
    });
    try {
      final config = await aiStatus();
      if (!mounted ||
          setupTicket != request ||
          entryRevision != revision ||
          activePointer != null) {
        return;
      }
      if (config['configured'] == true && config['enabled'] == true) {
        setState(() {
          reading = false;
          progress = '';
        });
        await reviewImageInk(fresh);
        return;
      }
    } catch (_) {
      /* Local reader remains usable if AI setup is unavailable. */
    }
    if (!mounted || setupTicket != request) return;
    setState(() {
      reading = false;
      progress = '';
    });
    List<List<InkStroke>> groups;
    try {
      groups = groupInk(fresh);
    } catch (_) {
      setState(
        () => message =
            'Too much ink at once. Select a smaller region; all handwriting is kept.',
      );
      return;
    }
    final limited = groups.take(32).toList();
    final ticket = ++request, at = revision;
    setState(() {
      reading = true;
      reviewing = true;
      message = null;
    });
    try {
      for (int i = 0; i < limited.length; i++) {
        if (!mounted || ticket != request || revision != at) return;
        setState(() {
          progress =
              'Reading passage ${i + 1} of ${limited.length} on this device…';
          rpcActive = true;
        });
        List<String> candidates = [];
        try {
          candidates = (await read(limited[i]))
              .where((t) => t.trim().isNotEmpty && t.length <= 4000)
              .take(5)
              .toList();
        } catch (_) {
          if (mounted && ticket == request) {
            setState(
              () => message =
                  'Some handwriting could not be read. Edit the unread passage or remove its draft and retry; the ink is kept.',
            );
          }
        } finally {
          if (mounted) setState(() => rpcActive = false);
        }
        if (!mounted || ticket != request || revision != at) return;
        final entry = localInkDraft(
          candidates.firstOrNull ?? '',
          limited[i].map((s) => s.id).toList(),
          DateTime.now(),
          candidates: candidates,
        ).copy(checked: true);
        setState(() {
          final sources = entry.strokeIds.toSet();
          drafts = [
            ...drafts.where(
              (d) =>
                  d.added ||
                  d.rawText.isNotEmpty ||
                  d.title.isNotEmpty ||
                  !d.strokeIds.every(sources.contains),
            ),
            entry,
          ];
          draftRevision++;
        });
        if (!await persistDrafts()) return;
      }
      if (!mounted || ticket != request) return;
      setState(
        () => message =
            'Local ML Kit suggestions ready. Enable Kimi smart review to read handwriting images.',
      );
      if (groups.length > 32 && mounted && ticket == request) {
        setState(
          () => message =
              'First 32 passages reviewed. Review new writing again for the remaining ink.',
        );
      }
    } finally {
      if (mounted && ticket == request) {
        setState(() {
          reading = false;
          progress = '';
        });
      }
    }
  }

  Future<void> saveSelected() async {
    if (locked) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await pending;
    if (!mounted || inkDirty || draftDirty) return;
    final chosen = drafts.where((e) => e.checked && !e.added).toList();
    if (chosen.isEmpty) return;
    setState(() => savingBatch = true);
    try {
      final count = await service.commitInkReview(
        chosen.map((e) => e.id).toList(),
      );
      if (!mounted) return;
      setState(() {
        drafts = service.data.inkReview.where((e) => !e.archived).toList();
        draftRevision++;
        draftDirty = false;
        reviewHistory.clear();
        message =
            '$count ${count == 1 ? 'item' : 'items'} added. Original handwriting stays; added passages will not be read again.';
      });
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              message = e.toString().replaceFirst('Invalid argument(s): ', ''),
        );
      }
    } finally {
      if (mounted) setState(() => savingBatch = false);
    }
  }

  Future<void> refreshAi() async {
    if (locked || rpcActive || activePointer != null) return;
    await pending;
    if (!mounted || inkDirty || draftDirty) return;
    final rows = drafts.where((e) => !e.added).toList();
    final checked = rows.where((e) => e.checked).toList();
    final chosen = checked.isEmpty ? rows : checked;
    if (chosen.isEmpty) return;
    final ids = chosen.expand((e) => e.strokeIds).toSet();
    if (rows.any((e) => !chosen.contains(e) && e.strokeIds.any(ids.contains))) {
      setState(
        () => message =
            'These rows share an image batch. Clear selection to organize the whole batch, or edit this row manually.',
      );
      return;
    }
    final at = revision, draftAt = draftRevision;
    final values = strokes.where((e) => ids.contains(e.id)).toList();
    final added = service.data.inkReview
        .where((e) => e.added)
        .expand((e) => e.strokeIds)
        .toSet();
    if (values.length != ids.length || ids.any(added.contains)) {
      setState(
        () => message =
            'Some source ink changed or this image batch was partly added. Edit the remaining rows manually to avoid duplicates.',
      );
      return;
    }
    try {
      final config = await aiStatus();
      if (!mounted ||
          at != revision ||
          draftAt != draftRevision ||
          activePointer != null) {
        return;
      }
      if (config['configured'] != true || config['enabled'] != true) {
        await showAiSetup(context);
        return;
      }
      await reviewImageInk(values, replacing: chosen);
    } catch (e) {
      if (mounted) setState(() => message = aiMessage(e));
    }
  }

  Future<void> edit(InkReviewEntry entry) async {
    if (locked || entry.added) return;
    final next = await editInkEntry(context, entry);
    if (next != null && mounted) {
      changeDrafts(drafts.map((e) => e.id == entry.id ? next : e).toList());
    }
  }

  Future<void> removeDraft(InkReviewEntry entry) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Remove this unsaved draft?'),
        content: const Text(
          'Original handwriting stays. No saved appointment or list item is deleted. Use Undo review edit to restore this row; partly saved image batches cannot be read again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Remove draft'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) {
      changeDrafts(drafts.where((e) => e.id != entry.id).toList());
    }
  }

  Future<void> split() async {
    final chosen = drafts.where((e) => e.checked && !e.added).toList();
    if (chosen.length != 1) return;
    final entry = chosen.single;
    final lines = TextEditingController(text: entry.rawText);
    final result = await showDialog<List<String>>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Split passage'),
        content: SizedBox(
          width: 640,
          child: TextField(
            controller: lines,
            minLines: 3,
            maxLines: 8,
            maxLength: 4000,
            decoration: const InputDecoration(
              labelText: 'One separate thought per line',
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              final values = lines.text
                  .split('\n')
                  .map((v) => v.trim())
                  .where((v) => v.isNotEmpty)
                  .toList();
              if (values.length >= 2 && values.length <= 32) {
                Navigator.pop(c, values);
              }
            },
            child: const Text('Split into items'),
          ),
        ],
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    lines.dispose();
    if (result != null && mounted) {
      final index = drafts.indexOf(entry);
      final next = List<InkReviewEntry>.of(drafts)..removeAt(index);
      next.insertAll(
        index,
        result.map(
          (t) => localInkDraft(
            t,
            entry.strokeIds,
            DateTime.now(),
          ).copy(checked: true),
        ),
      );
      changeDrafts(next);
    }
  }

  void combine() {
    final chosen = drafts.where((e) => e.checked && !e.added).toList();
    if (chosen.length < 2) return;
    final ids = chosen.map((e) => e.id).toSet();
    final entry = localInkDraft(
      chosen.map((e) => e.rawText).join('\n'),
      chosen.expand((e) => e.strokeIds).toSet().toList(),
      DateTime.now(),
    ).copy(checked: true);
    final next = <InkReviewEntry>[];
    bool inserted = false;
    for (final old in drafts) {
      if (ids.contains(old.id)) {
        if (!inserted) {
          next.add(entry);
          inserted = true;
        }
      } else {
        next.add(old);
      }
    }
    changeDrafts(next);
  }

  Offset point(Offset p, Size size) {
    final scale = size.width / 1200;
    return Offset(
      (p.dx / scale).clamp(0, 1200),
      (p.dy / scale).clamp(0, pageHeight),
    );
  }

  Widget canvas() {
    final c = BoardColors.of(context);
    final highlighted = reviewing
        ? drafts.where((e) => e.checked).expand((e) => e.strokeIds).toSet()
        : selected;
    return LayoutBuilder(
      builder: (context, limits) {
        final scale = (limits.maxWidth - 24) / 1200,
            size = Size(1200 * scale, pageHeight * scale);
        return ColoredBox(
          color: c.background,
          child: Scrollbar(
            controller: canvasScroll,
            thumbVisibility: true,
            interactive: true,
            thickness: 14,
            child: Padding(
              padding: const EdgeInsets.only(right: 24),
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: mode == 'move' || reviewing
                      ? PointerDeviceKind.values.toSet()
                      : <PointerDeviceKind>{},
                ),
                child: SingleChildScrollView(
                  key: const ValueKey('ink-scroll'),
                  controller: canvasScroll,
                  physics: const ClampingScrollPhysics(),
                  child: Container(
                    key: const ValueKey('ink-writing-surface'),
                    width: size.width,
                    height: size.height,
                    decoration: BoxDecoration(color: c.surface),
                    foregroundDecoration: BoxDecoration(
                      border: Border.all(
                        color: c.accent.withValues(alpha: .7),
                        width: 2,
                      ),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Listener(
                      onPointerDown: (e) {
                        if (mode == 'move' ||
                            reading ||
                            savingBatch ||
                            reviewing ||
                            activePointer != null) {
                          return;
                        }
                        activePointer = e.pointer;
                        final p = point(e.localPosition, size);
                        if (mode == 'select') {
                          setState(() {
                            origin = p;
                            selection = Rect.fromPoints(p, p);
                            selected = {};
                          });
                        } else if (mode == 'pen') {
                          setState(
                            () => live = [
                              InkPoint(
                                p.dx,
                                p.dy,
                                DateTime.now().millisecondsSinceEpoch,
                              ),
                            ],
                          );
                        } else {
                          final hit = strokes
                              .where(
                                (s) => s.points.any(
                                  (q) => (Offset(q.x, q.y) - p).distance < 24,
                                ),
                              )
                              .firstOrNull;
                          if (hit != null) {
                            changeInk(
                              strokes.where((s) => s.id != hit.id).toList(),
                            );
                          }
                        }
                      },
                      onPointerMove: (e) {
                        if (reading ||
                            savingBatch ||
                            reviewing ||
                            e.pointer != activePointer) {
                          return;
                        }
                        final p = point(e.localPosition, size);
                        if (mode == 'select' && origin != null) {
                          setState(
                            () => selection = Rect.fromPoints(origin!, p),
                          );
                        } else if (mode == 'pen' && live.isNotEmpty) {
                          setState(
                            () => live = [
                              ...live,
                              InkPoint(
                                p.dx,
                                p.dy,
                                DateTime.now().millisecondsSinceEpoch,
                              ),
                            ],
                          );
                        }
                      },
                      onPointerUp: (e) {
                        if (e.pointer != activePointer) return;
                        activePointer = null;
                        if (reviewing) return;
                        if (mode == 'select' && selection != null) {
                          setState(() {
                            selected = strokes
                                .where(
                                  (s) => s.points.any(
                                    (p) =>
                                        selection!.contains(Offset(p.x, p.y)),
                                  ),
                                )
                                .map((s) => s.id)
                                .toSet();
                            origin = null;
                          });
                        } else if (live.isNotEmpty) {
                          final complete = InkStroke(newId(), live);
                          live = [];
                          changeInk([...strokes, complete]);
                        }
                      },
                      onPointerCancel: (e) {
                        if (e.pointer == activePointer) {
                          setState(() {
                            activePointer = null;
                            live = [];
                            origin = null;
                          });
                        }
                      },
                      child: CustomPaint(
                        key: const ValueKey('ink-canvas'),
                        painter: InkPainter(
                          strokes,
                          live,
                          c.ink,
                          logicalHeight: pageHeight,
                          selected: highlighted,
                          selection: reviewing ? null : selection,
                        ),
                        child: strokes.isEmpty
                            ? Center(
                                child: Text(
                                  'Write everything. Review when ready.',
                                  style: TextStyle(
                                    color: c.muted,
                                    fontSize: 20,
                                  ),
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> clearInk() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Clear the writing pad?'),
        content: const Text(
          'Review drafts and added records stay. Undo can restore this ink while the editor remains open.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Clear ink'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) changeInk([]);
  }

  Future<void> clearReview() async {
    if (locked || rpcActive || activePointer != null || drafts.isEmpty) return;
    await pending;
    if (!mounted || draftDirty || inkDirty) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Clear the handwriting review list?'),
        content: const Text(
          'Remove unsaved review drafts and hide already-added passages. Your handwriting, saved appointments, lists and notes stay. Added-source history is kept to prevent duplicates. A partly saved image batch cannot be read again; edit its remaining rows before clearing.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Clear review list'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    setState(() => savingBatch = true);
    try {
      await service.clearInkReview();
      if (!mounted) return;
      setState(() {
        drafts = service.data.inkReview.where((e) => !e.archived).toList();
        draftRevision++;
        reviewHistory.clear();
        draftDirty = false;
        message =
            'Review list cleared. Ink and saved records are kept. Settings can undo the last saved change.';
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => message =
              'Review could not be cleared. Existing drafts are kept.',
        );
      }
    } finally {
      if (mounted) setState(() => savingBatch = false);
    }
  }

  Widget tools() {
    final c = BoardColors.of(context);
    final controls = <Widget>[
      TextButton.icon(
        onPressed: locked
            ? null
            : () => setState(() => mode = mode == 'move' ? 'pen' : 'move'),
        icon: Icon(
          mode == 'move' ? Icons.edit_outlined : Icons.pan_tool_outlined,
        ),
        label: Text(mode == 'move' ? 'Write' : 'Move'),
      ),
      TextButton.icon(
        onPressed: locked
            ? null
            : () => setState(() => canvasExtent = pageHeight + 700),
        icon: const Icon(Icons.expand_more),
        label: const Text('More space'),
      ),

      for (final e in [
        ('pen', 'Pen', Icons.edit_outlined),
        ('erase', 'Eraser', Icons.auto_fix_normal),
        ('select', 'Select', Icons.crop_free),
      ])
        TextButton.icon(
          onPressed: locked
              ? null
              : () => setState(() {
                  mode = e.$1;
                  reviewing = false;
                  selection = null;
                  selected = {};
                }),
          style: TextButton.styleFrom(
            minimumSize: const Size(72, 48),
            backgroundColor: mode == e.$1 && !reviewing ? c.accent : null,
            foregroundColor: mode == e.$1 && !reviewing ? c.background : c.ink,
          ),
          icon: Icon(e.$3),
          label: Text(e.$2),
        ),
      TextButton.icon(
        onPressed: locked || history.isEmpty
            ? null
            : () {
                final old = history.removeLast();
                changeInk(old, remember: false);
              },
        icon: const Icon(Icons.undo),
        label: const Text('Undo'),
      ),
      TextButton.icon(
        onPressed: locked || strokes.isEmpty ? null : clearInk,
        icon: const Icon(Icons.delete_outline),
        label: const Text('Clear'),
      ),
      if (!reviewing && drafts.isNotEmpty)
        IconButton(
          key: const ValueKey('clear-review'),
          tooltip: 'Clear review list',
          onPressed: locked || rpcActive ? null : clearReview,
          icon: const Icon(Icons.playlist_remove),
        ),
      if (mode == 'select' && !reviewing)
        TextButton(
          onPressed: locked
              ? null
              : () =>
                    setState(() => selected = strokes.map((e) => e.id).toSet()),
          child: const Text('Select all'),
        ),
    ];
    final action = reading
        ? OutlinedButton.icon(
            onPressed: cancelReading,
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Stop review'),
          )
        : FilledButton.icon(
            onPressed: locked || rpcActive || strokes.isEmpty
                ? null
                : reviewInk,
            icon: const Icon(Icons.text_fields),
            label: Text(
              reviewing
                  ? 'Read new writing'
                  : selected.isEmpty
                  ? 'Read handwriting'
                  : 'Read selection',
            ),
          );
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: LayoutBuilder(
        builder: (context, space) => space.maxWidth > 800
            ? Row(
                children: [
                  Expanded(
                    child: Wrap(spacing: 6, runSpacing: 4, children: controls),
                  ),
                  const SizedBox(width: 12),
                  action,
                ],
              )
            : Wrap(spacing: 8, runSpacing: 8, children: [...controls, action]),
      ),
    );
  }

  String details(InkReviewEntry e) {
    if (e.added) return '${e.addedIds.length} added';
    if (e.kind == 'event') {
      return [
        if (e.date != null) dayLabel(DateTime.parse(e.date!)),
        if (e.allDay) 'All day' else if (e.start != null) minuteLabel(e.start),
        if (e.end != null && !e.allDay) 'until ${minuteLabel(e.end)}',
      ].join(' · ');
    }
    if (e.kind == 'grocery') {
      return '${e.groceries.length} separate ${e.groceries.length == 1 ? 'item' : 'items'}';
    }
    return e.problem ?? 'Ready';
  }

  Widget typePicker(InkReviewEntry e) => DropdownButtonFormField<String>(
    key: ValueKey('type-${e.id}-${e.kind}'),
    initialValue: e.kind,
    isExpanded: true,
    decoration: const InputDecoration(
      isDense: true,
      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(),
    ),
    items: const [
      DropdownMenuItem(value: 'unknown', child: Text('Choose type')),
      DropdownMenuItem(value: 'event', child: Text('Appointment')),
      DropdownMenuItem(value: 'grocery', child: Text('Groceries')),
      DropdownMenuItem(value: 'task', child: Text('Task')),
      DropdownMenuItem(value: 'note', child: Text('Note')),
    ],
    onChanged: locked || e.added
        ? null
        : (v) => changeDrafts(
            drafts
                .map(
                  (d) => d.id == e.id
                      ? d.copy(
                          kind: v!,
                          itemsReviewed: v == 'grocery'
                              ? false
                              : d.itemsReviewed,
                        )
                      : d,
                )
                .toList(),
          ),
  );

  Widget reviewRow(InkReviewEntry e, int index, bool wide) {
    final c = BoardColors.of(context);
    final exists = e.strokeIds.every((id) => strokes.any((s) => s.id == id));
    final problem = !exists && !e.added ? 'Ink changed' : e.problem;
    final label = e.title.isEmpty ? 'Unread passage' : e.title;
    final check = SizedBox(
      width: 48,
      height: 48,
      child: Checkbox(
        value: e.checked,
        onChanged: locked || e.added
            ? null
            : (v) => changeDrafts(
                drafts
                    .map((d) => d.id == e.id ? d.copy(checked: v) : d)
                    .toList(),
                remember: false,
              ),
      ),
    );
    final title = Text(
      '${index + 1}. $label',
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500),
    );
    final action = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (e.added)
          const Padding(padding: EdgeInsets.all(12), child: Text('Added'))
        else
          OutlinedButton(
            onPressed: locked ? null : () => edit(e),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(130, 48),
              foregroundColor: problem != null ? c.amber : c.ink,
            ),
            child: Text(problem ?? 'Edit'),
          ),
        if (!e.added)
          IconButton(
            tooltip: 'Delete review row ${index + 1}',
            onPressed: locked ? null : () => removeDraft(e),
            icon: const Icon(Icons.delete_outline),
          ),
      ],
    );
    return Container(
      key: ValueKey('review-row-${e.id}'),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.muted.withValues(alpha: .2)),
        ),
      ),
      child: wide
          ? Row(
              children: [
                check,
                Expanded(flex: 4, child: title),
                const SizedBox(width: 16),
                SizedBox(width: 195, child: typePicker(e)),
                const SizedBox(width: 20),
                Expanded(
                  flex: 3,
                  child: Text(
                    details(e),
                    style: TextStyle(color: c.muted, fontSize: 16),
                  ),
                ),
                const SizedBox(width: 12),
                action,
              ],
            )
          : Column(
              children: [
                Row(
                  children: [
                    check,
                    Expanded(child: title),
                    const SizedBox(width: 12),
                    SizedBox(width: 190, child: typePicker(e)),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 48, top: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          details(e),
                          style: TextStyle(color: c.muted, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      action,
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget reviewDrawer() {
    final c = BoardColors.of(context);
    final pendingRows = drafts.where((e) => !e.added).toList();
    final chosen = pendingRows.where((e) => e.checked).toList();
    final allSelected =
        pendingRows.isNotEmpty && chosen.length == pendingRows.length;
    final inkIds = strokes.map((s) => s.id).toSet();
    final invalid = chosen.any(
      (e) => e.problem != null || !e.strokeIds.every(inkIds.contains),
    );
    return Container(
      key: const ValueKey('ink-review-drawer'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                'Review handwriting · ${drafts.length} ${drafts.length == 1 ? 'passage' : 'passages'}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Wrap(
                spacing: 6,
                children: [
                  OutlinedButton.icon(
                    key: const ValueKey('clear-review'),
                    onPressed: locked || rpcActive || drafts.isEmpty
                        ? null
                        : clearReview,
                    icon: const Icon(Icons.playlist_remove),
                    label: const Text('Clear'),
                  ),
                  TextButton.icon(
                    onPressed: locked || pendingRows.isEmpty
                        ? null
                        : () => changeDrafts(
                            drafts
                                .map(
                                  (e) => e.added
                                      ? e
                                      : e.copy(checked: !allSelected),
                                )
                                .toList(),
                            remember: false,
                          ),
                    icon: Icon(allSelected ? Icons.deselect : Icons.select_all),
                    label: Text(allSelected ? 'Deselect all' : 'Select all'),
                  ),
                  OutlinedButton.icon(
                    onPressed:
                        locked ||
                            rpcActive ||
                            !drafts.any((e) => !e.added && e.rawText.isNotEmpty)
                        ? null
                        : refreshAi,
                    icon: const Icon(Icons.auto_fix_high_outlined),
                    label: const Text('Organize with Kimi'),
                  ),
                  IconButton(
                    tooltip: 'Undo review edit',
                    onPressed: locked || reviewHistory.isEmpty
                        ? null
                        : () {
                            final old = reviewHistory.removeLast();
                            changeDrafts(old, remember: false);
                          },
                    icon: const Icon(Icons.undo),
                  ),
                  OutlinedButton.icon(
                    onPressed: locked || chosen.length != 1 ? null : split,
                    icon: const Icon(Icons.vertical_split_outlined),
                    label: const Text('Split'),
                  ),
                  OutlinedButton.icon(
                    onPressed: locked || chosen.length < 2 ? null : combine,
                    icon: const Icon(Icons.link),
                    label: const Text('Combine'),
                  ),
                ],
              ),
            ],
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, space) => drafts.isEmpty
                  ? const Center(
                      child: Text(
                        'No passages yet. Write or select ink, then review it.',
                      ),
                    )
                  : Scrollbar(
                      child: ListView.builder(
                        key: const ValueKey('ink-review-list'),
                        itemCount: drafts.length,
                        itemBuilder: (_, i) =>
                            reviewRow(drafts[i], i, space.maxWidth >= 1050),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Original handwriting stays.',
                    style: TextStyle(color: c.muted),
                  ),
                  TextButton(
                    onPressed: reading
                        ? null
                        : () => setState(() => reviewing = false),
                    child: const Text('Back to writing'),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${chosen.length} selected${invalid ? ' · needs details' : ''}',
                  ),
                  FilledButton(
                    onPressed: locked || chosen.isEmpty || invalid
                        ? null
                        : saveSelected,
                    child: Text(
                      savingBatch
                          ? 'Saving…'
                          : allSelected
                          ? 'Save all'
                          : 'Save selected',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = BoardColors.of(context);
    final error = inkError ?? draftError;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop) await finish();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Back to board',
                      onPressed: reading || savingBatch ? null : finish,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Scribble pad',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (persisting > 0)
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: Text('Saving…'),
                      ),
                    if (error != null)
                      TextButton(
                        onPressed: locked
                            ? null
                            : () async {
                                if (inkDirty) await persistInk();
                                if (draftDirty) await persistDrafts();
                              },
                        child: const Text('Retry save'),
                      ),
                    IconButton(
                      tooltip: 'OpenRouter setup',
                      onPressed: locked || rpcActive
                          ? null
                          : () => showAiSetup(context),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: reading || savingBatch ? null : finish,
                      child: const Text('Done'),
                    ),
                  ],
                ),
                if (error != null || message != null || reading)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        error ?? (reading ? progress : message ?? ''),
                        style: TextStyle(
                          color: error != null ? c.amber : c.muted,
                        ),
                      ),
                    ),
                  ),
                if (reading) const LinearProgressIndicator(),
                const SizedBox(height: 10),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, space) {
                      if (reviewing && space.maxHeight < 420) {
                        return reviewDrawer();
                      }
                      final portrait = space.maxHeight > space.maxWidth;
                      final maximum = (space.maxHeight * (portrait ? .48 : .50))
                          .clamp(230.0, 720.0);
                      final desired =
                          180.0 +
                          drafts.length *
                              (space.maxWidth >= 1080 ? 76.0 : 120.0);
                      final drawerHeight = reviewing
                          ? math.min(maximum, math.max(230.0, desired))
                          : 0.0;
                      return Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: canvas(),
                            ),
                          ),
                          const SizedBox(height: 8),
                          tools(),
                          if (reviewing) ...[
                            const SizedBox(height: 10),
                            SizedBox(
                              height: drawerHeight,
                              child: reviewDrawer(),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
