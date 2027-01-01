import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'domain.dart';
import 'ink.dart';
import 'ai_setup.dart';
import 'photo_wall.dart';
import 'app_updates.dart';
import 'backups.dart';
import 'media_shortcuts.dart';
import 'month_calendar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final service = BoardService(AndroidBoardRepository());
  runApp(HomeBoardApp(service: service));
  await service.initialize();
}

class BoardColors {
  final Color background, surface, raised, ink, muted, accent, amber;
  const BoardColors(
    this.background,
    this.surface,
    this.raised,
    this.ink,
    this.muted,
    this.accent,
    this.amber,
  );
  static const night = BoardColors(
    Color(0xFF10242E),
    Color(0xFF1D3540),
    Color(0xFF2B4651),
    Color(0xFFF2F0E8),
    Color(0xFFB5C7CB),
    Color(0xFF8AD5BF),
    Color(0xFFF1BB70),
  );
  static const buckeye = BoardColors(
    Color(0xFF202528),
    Color(0xFF30373B),
    Color(0xFF41494E),
    Color(0xFFF5F3EF),
    Color(0xFFCCD0D2),
    Color(0xFFFF9DAA),
    Color(0xFFEBC28D),
  );
  static const light = BoardColors(
    Color(0xFFE7EDF1),
    Color(0xFFF8FAFB),
    Color(0xFFDCE6EA),
    Color(0xFF1E343F),
    Color(0xFF526974),
    Color(0xFF246E63),
    Color(0xFF815217),
  );
  static BoardColors of(BuildContext c) =>
      Theme.of(c).extension<BoardTheme>()!.colors;
}

class BoardTheme extends ThemeExtension<BoardTheme> {
  final BoardColors colors;
  const BoardTheme(this.colors);
  @override
  BoardTheme copyWith({BoardColors? colors}) =>
      BoardTheme(colors ?? this.colors);
  @override
  BoardTheme lerp(covariant BoardTheme? other, double t) =>
      t < .5 ? this : other ?? this;
}

ThemeData boardTheme(String name) {
  final c = name == 'light'
      ? BoardColors.light
      : name == 'buckeye'
      ? BoardColors.buckeye
      : BoardColors.night;
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    brightness: name == 'light' ? Brightness.light : Brightness.dark,
    scaffoldBackgroundColor: c.background,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: c.accent,
          brightness: name == 'light' ? Brightness.light : Brightness.dark,
        ).copyWith(
          primary: c.accent,
          onPrimary: c.background,
          surface: c.surface,
          onSurface: c.ink,
          secondary: c.amber,
        ),
    extensions: [BoardTheme(c)],
    textTheme: TextTheme(
      bodyMedium: TextStyle(fontSize: 16, height: 1.35, color: c.ink),
      bodyLarge: TextStyle(fontSize: 18, height: 1.35, color: c.ink),
      titleMedium: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: c.ink,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: c.ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.raised,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.all(18),
    ),
    iconTheme: IconThemeData(color: c.ink),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        foregroundColor: c.accent,
        textStyle: const TextStyle(fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    checkboxTheme: CheckboxThemeData(
      side: BorderSide(color: c.muted, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
    ),
    dividerColor: c.muted.withValues(alpha: .15),
  );
}

class HomeBoardApp extends StatelessWidget {
  final BoardService service;
  const HomeBoardApp({super.key, required this.service});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: service,
    builder: (_, _) => MaterialApp(
      title: 'HomeBoard Next',
      debugShowCheckedModeBanner: false,
      theme: boardTheme(service.data.palette),
      home: BoardHome(service: service),
    ),
  );
}

class BoardHome extends StatefulWidget {
  final BoardService service;
  const BoardHome({super.key, required this.service});
  @override
  State<BoardHome> createState() => _BoardHomeState();
}

class _BoardHomeState extends State<BoardHome> {
  late DateTime focus;
  DateTime now = DateTime.now();
  Timer? timer;
  Timer? updateTimer;
  String page = 'Home';
  bool editing = false;
  List<Placement>? previewPlan;
  String? dragging;
  String? dragId;
  String? previewDensity;
  final weekScroll = ScrollController();
  BoardService get service => widget.service;
  BoardData get board => service.preview
      ? sampleBoard(now, filled: service.filledPreview)
      : service.data;
  @override
  void initState() {
    super.initState();
    focus = midnight(now);
    unawaited(checkAppUpdatesQuietly());
    unawaited(backupQuietly());
    updateTimer = Timer.periodic(const Duration(hours: 1), (_) {
      unawaited(checkAppUpdatesQuietly());
      unawaited(backupQuietly());
    });
    timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) {
        setState(() {
          final next = DateTime.now();
          if (dayKey(focus) == dayKey(now) && dayKey(next) != dayKey(now)) {
            focus = midnight(next);
          }
          now = next;
        });
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    updateTimer?.cancel();
    weekScroll.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Invalid argument(s): ', ''),
            ),
          ),
        );
      }
    }
  }

  void selectPage(String value) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (value == 'Settings') {
      settings();
      return;
    }
    if (value == 'Photos') {
      photos();
      return;
    }
    if (value == 'Board') {
      openInk();
      return;
    }
    if (value == 'Edit') {
      if (service.preview) {
        notice('Leave sample preview to customize your real board.');
        return;
      }
      setState(() {
        page = 'Home';
        editing = !editing;
      });
      return;
    }
    if (value == 'Media') {
      showMediaShortcuts(context);
      return;
    }
    setState(() {
      page = value;
      editing = false;
    });
  }

  void notice(String message) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Close'),
        ),
      ],
    ),
  );
  Future<void> openInk() async {
    if (service.preview) {
      notice('Leave sample preview to write on your real board.');
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => InkEditor(service: service)),
    );
  }

  Future<void> photos() async {
    await run(() async {
      await service.settings(photoWall: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (service.error != null) {
      return Scaffold(
        body: Center(
          child: SizedBox(
            width: 580,
            child: Text(
              service.error!,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      );
    }
    if (!service.ready) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (service.data.photoWall) return PhotoWall(service: service);
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final portrait = constraints.maxHeight > constraints.maxWidth;
            final content = Column(
              children: [
                Expanded(
                  child: page == 'Tasks'
                      ? listPage('task')
                      : page == 'Calendar'
                      ? calendarPage()
                      : page == 'Planner'
                      ? plannerPage()
                      : dashboard(portrait),
                ),
                if (!portrait)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: dock(false),
                  ),
              ],
            );
            return Padding(
              padding: const EdgeInsets.all(16),
              child: portrait
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        dock(true),
                        const SizedBox(width: 12),
                        Expanded(child: content),
                      ],
                    )
                  : content,
            );
          },
        ),
      ),
    );
  }

  static const destinations = [
    ('Home', Icons.home_outlined),
    ('Calendar', Icons.calendar_month_outlined),
    ('Planner', Icons.view_week_outlined),
    ('Tasks', Icons.check_box_outlined),
    ('Board', Icons.draw_outlined),
    ('Photos', Icons.photo_outlined),
    ('Media', Icons.play_arrow_outlined),
    ('Settings', Icons.settings_outlined),
    ('Edit', Icons.tune_outlined),
  ];
  Widget dock(bool vertical) {
    final c = BoardColors.of(context);
    final items = destinations.map((d) {
      final selected = d.$1 == (editing ? 'Edit' : page);
      return SizedBox(
        width: 72,
        height: 76,
        child: Semantics(
          selected: selected,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => selectPage(d.$1),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected ? c.accent : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    d.$2,
                    color: selected ? c.background : c.ink,
                    size: 25,
                  ),
                ),
                const SizedBox(height: 3),
                Flexible(
                  child: Text(
                    d.$1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                      color: c.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
    void openPhotos() => service.preview
        ? notice('Leave sample preview to open your Photo Wall.')
        : photos();
    items.add(
      SizedBox(
        width: vertical ? 72 : 142,
        height: 76,
        child: vertical
            ? InkWell(
                onTap: openPhotos,
                borderRadius: BorderRadius.circular(14),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.photo_library_outlined, size: 25),
                    SizedBox(height: 5),
                    Text(
                      'Photo Wall',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, height: 1.2),
                    ),
                  ],
                ),
              )
            : TextButton.icon(
                onPressed: openPhotos,
                icon: const Icon(Icons.photo_library_outlined, size: 23),
                label: const Text('Photo Wall', style: TextStyle(fontSize: 14)),
              ),
      ),
    );
    return Container(
      key: const ValueKey('navigation-dock'),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.muted.withValues(alpha: .16)),
      ),
      padding: const EdgeInsets.all(6),
      child: vertical
          ? SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 2,
                children: items,
              ),
            )
          : Wrap(
              alignment: WrapAlignment.center,
              spacing: 2,
              runSpacing: 2,
              children: items,
            ),
    );
  }

  Widget dashboard(bool portrait) {
    final saved = service.data.layouts[portrait ? 'portrait' : 'landscape'];
    final layout = saved != null && layoutValid(saved)
        ? saved
        : defaultLayout(portrait);
    final c = BoardColors.of(context);
    return LayoutBuilder(
      builder: (context, space) {
        final cw = space.maxWidth / 12, ch = space.maxHeight / 12;
        final children = <Widget>[];
        if (editing) {
          for (int y = 0; y < 12; y++) {
            for (int x = 0; x < 12; x++) {
              if (!layout.any(
                (p) => x >= p.x && x < p.x + p.w && y >= p.y && y < p.y + p.h,
              )) {
                children.add(
                  Positioned(
                    left: x * cw + 4,
                    top: y * ch + 4,
                    width: cw - 8,
                    height: ch - 8,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: c.muted.withValues(alpha: .22),
                        ),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                );
              }
            }
          }
        }
        for (final p in layout) {
          final layers = <Widget>[
            Positioned.fill(
              top: editing ? 58 : 0,
              child: IgnorePointer(
                ignoring: editing,
                child: editing
                    ? ClipRect(
                        child: OverflowBox(
                          alignment: Alignment.topCenter,
                          minHeight: p.h * ch - 10,
                          maxHeight: p.h * ch - 10,
                          child: panel(p.id),
                        ),
                      )
                    : panel(p.id),
              ),
            ),
          ];
          if (editing) {
            layers.add(
              Positioned.fill(
                child: GestureDetector(
                  onPanStart: (_) => setState(() => dragId = p.id),
                  onPanUpdate: (details) {
                    dragging ??= '${p.x},${p.y}';
                    final origin = dragging!.split(',');
                    final px = double.parse(origin[0]) + details.delta.dx / cw;
                    final py = double.parse(origin[1]) + details.delta.dy / ch;
                    dragging = '$px,$py';
                    final plan = planPlacement(
                      layout,
                      Placement(
                        p.id,
                        px.round().clamp(0, 12 - p.w),
                        py.round().clamp(0, 12 - p.h),
                        p.w,
                        p.h,
                      ),
                    );
                    setState(() => previewPlan = plan);
                  },
                  onPanEnd: (_) {
                    final plan = previewPlan;
                    setState(() {
                      previewPlan = null;
                      dragging = null;
                      dragId = null;
                    });
                    if (plan != null) {
                      run(() => service.saveLayout(portrait, plan));
                    }
                  },
                  onPanCancel: () => setState(() {
                    previewPlan = null;
                    dragging = null;
                    dragId = null;
                  }),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: dragId == p.id ? c.accent : c.muted,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    alignment: Alignment.topLeft,
                    child: Container(
                      color: c.surface,
                      key: ValueKey('edit-toolbar-${p.id}'),
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        children: [
                          const Icon(Icons.drag_indicator),
                          const SizedBox(width: 6),
                          const Expanded(child: Text('Move')),
                          IconButton(
                            tooltip: 'Resize ${p.id}',
                            onPressed: () => resize(p, layout, portrait),
                            icon: const Icon(Icons.open_in_full, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          children.add(
            Positioned(
              left: p.x * cw,
              top: p.y * ch,
              width: p.w * cw,
              height: p.h * ch,
              child: Padding(
                padding: const EdgeInsets.all(5),
                key: ValueKey('dashboard-${p.id}'),
                child: Stack(children: layers),
              ),
            ),
          );
        }
        if (previewPlan != null) {
          for (final p in previewPlan!) {
            if (layout.any(
              (old) => old.id == p.id && (old.x != p.x || old.y != p.y),
            )) {
              children.add(
                Positioned(
                  left: p.x * cw + 5,
                  top: p.y * ch + 5,
                  width: p.w * cw - 10,
                  height: p.h * ch - 10,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: c.accent, width: 4),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Container(
                        color: c.surface,
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          'Move ${p.id} here',
                          style: TextStyle(color: c.accent),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          }
        }
        return Stack(children: children);
      },
    );
  }

  Future<void> applyCompactLayout() async {
    final portrait =
        MediaQuery.sizeOf(context).height > MediaQuery.sizeOf(context).width;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Use the content-focused layout?'),
        content: const Text(
          'Gives the week more room and reduces empty panels. Replaces positions for this orientation only; records and the other orientation stay unchanged. You can undo this from Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Apply layout'),
          ),
        ],
      ),
    );
    if (yes == true) {
      await run(() => service.saveLayout(portrait, compactLayout(portrait)));
    }
  }

  Future<void> resize(
    Placement p,
    List<Placement> layout,
    bool portrait,
  ) async {
    int w = p.w, h = p.h;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: Text('Resize ${p.id}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Width $w / 12'),
                Slider(
                  value: w.toDouble(),
                  min: 2,
                  max: 12,
                  divisions: 10,
                  onChanged: (v) => update(() => w = v.round()),
                ),
                Text('Height $h / 12'),
                Slider(
                  value: h.toDouble(),
                  min: 2,
                  max: 12,
                  divisions: 10,
                  onChanged: (v) => update(() => h = v.round()),
                ),
                const Text(
                  'Other panels keep their sizes. A blocked change is rejected.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final planned = planPlacement(
                  layout,
                  Placement(p.id, p.x, p.y, w, h),
                );
                if (planned == null) {
                  notice(
                    'No room for that size. Try a smaller size or move the panel first.',
                  );
                  return;
                }
                Navigator.pop(ctx);
                run(() => service.saveLayout(portrait, planned));
              },
              child: const Text('Apply size'),
            ),
          ],
        ),
      ),
    );
  }

  Widget panel(String id) => switch (id) {
    'today' => todayPanel(),
    'week' => weekPanel(),
    'ink' => inkPanel(),
    'notes' => notesPage(),
    'grocery' => itemsPanel('grocery'),
    _ => itemsPanel('task'),
  };
  Widget card({
    Key? key,
    required Widget child,
    Color? color,
    EdgeInsets padding = const EdgeInsets.all(18),
  }) => Container(
    key: key,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: color ?? BoardColors.of(context).surface,
      borderRadius: BorderRadius.circular(18),
    ),
    padding: padding,
    child: child,
  );
  Widget titleRow(String title, VoidCallback onAdd, {String label = 'Add'}) =>
      Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          IconButton(
            tooltip: '$label $title',
            onPressed: onAdd,
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      );
  Widget todayPanel() {
    final c = BoardColors.of(context);
    final events = board.on(focus);
    return card(
      key: const ValueKey('today-panel'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  dayKey(focus) == dayKey(now)
                      ? 'Today'
                      : weekdays[focus.weekday - 1],
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (service.preview) ...[
                Flexible(
                  child: Tooltip(
                    message:
                        'Sample preview · fictional records · changes disabled',
                    child: Text(
                      service.filledPreview
                          ? 'Filled preview · read-only'
                          : 'Sample preview · read-only',
                      style: TextStyle(fontSize: 12, color: c.amber),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Leave preview',
                  onPressed: () => service.setPreview(false),
                  icon: const Icon(Icons.close, size: 19),
                ),
              ],
            ],
          ),
          Text(
            dayKey(focus) == dayKey(now)
                ? clockLabel(now)
                : 'Now ${clockLabel(now)}',
            style: TextStyle(
              fontSize: 22,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: c.ink,
            ),
          ),
          Text(
            dayKey(focus) == dayKey(now)
                ? dayLabel(focus)
                : 'Agenda · ${dayLabel(focus)}',
            style: TextStyle(fontSize: 16, height: 1.4, color: c.muted),
          ),
          const SizedBox(height: 6),
          const Divider(height: 10),
          Expanded(
            child: events.isEmpty
                ? empty(
                    'Nothing scheduled',
                    'Add an appointment',
                    () => eventEditor(),
                  )
                : Scrollbar(
                    child: ListView.separated(
                      key: const ValueKey('today-list'),
                      itemCount: events.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (ctx, i) {
                        final e = events[i];
                        return InkWell(
                          onTap: () => eventEditor(existing: e),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 86,
                                  child: Text(
                                    minuteLabel(e.start),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.title,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          height: 1.35,
                                        ),
                                      ),
                                      if (e.end != null)
                                        Text(
                                          'Until ${minuteLabel(e.end)}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: c.muted,
                                          ),
                                        ),
                                      if (e.detail.isNotEmpty)
                                        Text(
                                          e.detail,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: c.muted,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
          if (events.isNotEmpty)
            TextButton.icon(
              onPressed: () => eventEditor(),
              icon: const Icon(Icons.add, size: 20),
              label: const Text('Add appointment'),
            ),
        ],
      ),
    );
  }

  String weekRange(DateTime mon) {
    final end = mon.add(const Duration(days: 6));
    return '${months[mon.month - 1].substring(0, 3)} ${mon.day}–${mon.month == end.month ? '' : '${months[end.month - 1].substring(0, 3)} '}${end.day}';
  }

  Widget weekPanel() {
    final c = BoardColors.of(context);
    final mon = monday(focus);
    final days = List.generate(7, (i) => mon.add(Duration(days: i)));
    Widget dayCard(DateTime day) {
      final events = board.on(day);
      final active = dayKey(day) == dayKey(focus);
      return Material(
        key: ValueKey('week-card-${dayKey(day)}'),
        color: c.raised,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => setState(() => focus = day),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            decoration: BoxDecoration(
              border: active
                  ? Border(left: BorderSide(color: c.accent, width: 4))
                  : null,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.fromLTRB(active ? 8 : 12, 9, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${weekdays[day.weekday - 1].substring(0, 3)} ${day.day}',
                  key: ValueKey('week-${dayKey(day)}'),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.2,
                    color: c.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                if (events.isEmpty)
                  Text(
                    'No appointments',
                    style: TextStyle(fontSize: 14, color: c.muted),
                  ),
                for (final e in events)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${minuteLabel(e.start)}  ',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: e.start == null ? c.amber : c.ink,
                            ),
                          ),
                          TextSpan(text: e.title),
                        ],
                      ),
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.35,
                        color: c.ink,
                      ),
                      softWrap: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    return card(
      key: const ValueKey('week-panel'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 2,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(
                'Week at a glance',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Previous week',
                    onPressed: () => setState(
                      () => focus = focus.subtract(const Duration(days: 7)),
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    weekRange(mon),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next week',
                    onPressed: () => setState(
                      () => focus = focus.add(const Duration(days: 7)),
                    ),
                    icon: const Icon(Icons.chevron_right),
                  ),
                  TextButton(
                    onPressed: () => setState(() => focus = midnight(now)),
                    child: const Text('Today'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              Widget navigator() => Row(
                children: [
                  for (final day in days)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Semantics(
                          button: true,
                          selected: dayKey(day) == dayKey(focus),
                          label:
                              '${dayLabel(day)}, ${board.on(day).length} appointments',
                          excludeSemantics: true,
                          child: Tooltip(
                            message:
                                '${dayLabel(day)} · ${board.on(day).length} appointments',
                            child: Material(
                              key: ValueKey('week-day-nav-${dayKey(day)}'),
                              color: dayKey(day) == dayKey(focus)
                                  ? c.accent
                                  : c.raised,
                              borderRadius: BorderRadius.circular(12),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => setState(() => focus = day),
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    minHeight: 66,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${weekdays[day.weekday - 1].substring(0, 2)} ${day.day}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: dayKey(day) == dayKey(focus)
                                              ? c.background
                                              : c.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${board.on(day).length}',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: dayKey(day) == dayKey(focus)
                                              ? c.background
                                              : c.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
              return constraints.maxWidth >= 364
                  ? navigator()
                  : SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(width: 364, child: navigator()),
                    );
            },
          ),
          const SizedBox(height: 4),
          Text(
            'Appointments · tap a day for its agenda',
            style: TextStyle(fontSize: 14, color: c.muted),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (ctx, size) {
                final columns = size.maxWidth >= 330 ? 2 : 1;
                return Scrollbar(
                  controller: weekScroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    key: const ValueKey('week-viewport'),
                    controller: weekScroll,
                    child: Column(
                      children: [
                        if (columns == 1)
                          for (final day in days)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: SizedBox(
                                width: double.infinity,
                                child: dayCard(day),
                              ),
                            )
                        else ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int column = 0; column < 2; column++) ...[
                                if (column == 1) const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (int i = column; i < 6; i += 2)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 6,
                                          ),
                                          child: dayCard(days[i]),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: dayCard(days[6]),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget itemsPanel(String kind) {
    final items = board.items.where((e) => e.kind == kind).toList();
    final density = service.preview
        ? (previewDensity ?? service.data.listDensity)
        : service.data.listDensity;
    final rowHeight = density == 'compact'
        ? 48.0
        : density == 'comfortable'
        ? 56.0
        : 64.0;
    final inset = density == 'compact'
        ? 12.0
        : density == 'comfortable'
        ? 16.0
        : 20.0;
    Widget body = empty(
      kind == 'grocery'
          ? 'Your shopping list starts here'
          : 'A little space to plan',
      kind == 'grocery' ? 'Add an item' : 'Add a task',
      () => itemEditor(kind),
    );
    if (items.isNotEmpty) {
      body = Scrollbar(
        child: ListView.builder(
          key: ValueKey('$kind-list'),
          itemCount: items.length,
          itemBuilder: (ctx, i) {
            final e = items[i];
            return ConstrainedBox(
              key: ValueKey('$kind-row-$i'),
              constraints: BoxConstraints(minHeight: rowHeight),
              child: Row(
                children: [
                  SizedBox(
                    width: 48,
                    height: 48,
                    child: Checkbox(
                      value: e.done,
                      onChanged: service.preview
                          ? null
                          : (_) => run(() => service.toggle(e.id)),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => itemEditor(kind, existing: e),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: rowHeight),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          heightFactor: 1,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: density == 'compact'
                                  ? 6
                                  : density == 'comfortable'
                                  ? 10
                                  : 14,
                            ),
                            child: Text(
                              e.title,
                              style: TextStyle(
                                fontSize: 17,
                                height: 1.3,
                                decoration: e.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: e.done
                                    ? BoardColors.of(context).muted
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }
    return card(
      padding: EdgeInsets.all(inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  kind == 'grocery' ? 'Groceries' : 'To do',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: kind == 'grocery'
                    ? 'Grocery list spacing'
                    : 'Task list spacing',
                icon: const Icon(Icons.density_small, size: 21),
                initialValue: density,
                itemBuilder: (_) => [
                  for (final option in const [
                    ('compact', 'Compact'),
                    ('comfortable', 'Comfortable'),
                    ('spacious', 'Spacious'),
                  ])
                    CheckedPopupMenuItem(
                      value: option.$1,
                      checked: density == option.$1,
                      child: Text(option.$2),
                    ),
                ],
                onSelected: (value) {
                  if (service.preview) {
                    setState(() => previewDensity = value);
                  } else {
                    run(() => service.settings(listDensity: value));
                  }
                },
              ),
              IconButton(
                tooltip: kind == 'grocery' ? 'Add Groceries' : 'Add To do',
                onPressed: () => itemEditor(kind),
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          Expanded(child: body),
        ],
      ),
    );
  }

  Widget inkPanel() {
    final c = BoardColors.of(context);
    return card(
      color: c.raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Scribble pad',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: 'Add note',
                onPressed: () => itemEditor('note'),
                icon: const Icon(Icons.note_add_outlined),
              ),
              IconButton(
                tooltip: 'Open scribble pad',
                onPressed: openInk,
                icon: const Icon(Icons.open_in_full),
              ),
            ],
          ),
          Expanded(
            child: GestureDetector(
              onTap: openInk,
              child: LayoutBuilder(
                builder: (ctx, size) => SizedBox.expand(
                  child: board.strokes.isEmpty
                      ? Center(
                          child: service.preview
                              ? Text(
                                  'Remember library books',
                                  style: TextStyle(
                                    fontSize: 23,
                                    color: c.ink,
                                    fontStyle: FontStyle.italic,
                                  ),
                                )
                              : Text(
                                  'A place for a quick thought\nTap to write',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: c.muted,
                                    fontSize: 17,
                                    height: 1.6,
                                  ),
                                ),
                        )
                      : CustomPaint(
                          painter: InkPainter(board.strokes, const [], c.ink),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget empty(String title, String action, VoidCallback onTap) => Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: BoardColors.of(context).muted,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.add, size: 20),
            label: Text(action),
          ),
        ],
      ),
    ),
  );
  Widget listPage(String kind) => Row(
    children: [
      Expanded(child: itemsPanel(kind)),
      const SizedBox(width: 12),
      Expanded(child: itemsPanel('grocery')),
      const SizedBox(width: 12),
      Expanded(child: notesPage()),
    ],
  );
  Widget notesPage() {
    final c = BoardColors.of(context);
    final notes = board.items.where((e) => e.kind == 'note').toList();
    return card(
      key: const ValueKey('notes-panel'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleRow('Notes', () => itemEditor('note'), label: 'Add'),
          Expanded(
            child: notes.isEmpty
                ? empty(
                    'A home for loose thoughts',
                    'Add a note',
                    () => itemEditor('note'),
                  )
                : Scrollbar(
                    child: ListView.separated(
                      key: const ValueKey('notes-list'),
                      itemCount: notes.length,
                      separatorBuilder: (_, _) => const Divider(height: 18),
                      itemBuilder: (ctx, i) {
                        final note = notes[i];
                        final lines = note.title.split('\n');
                        return InkWell(
                          onTap: () => itemEditor('note', existing: note),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.sticky_note_2_outlined,
                                  color: c.amber,
                                  size: 23,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        lines.first,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                          height: 1.35,
                                        ),
                                      ),
                                      if (lines.length > 1)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 5,
                                          ),
                                          child: Text(
                                            lines.skip(1).join('\n'),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              height: 1.4,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget calendarPage() => LayoutBuilder(
    builder: (context, size) {
      final month = MonthCalendar(
        board: board,
        selected: focus,
        today: now,
        onSelect: (day) => setState(() => focus = day),
      );
      if (size.maxHeight > size.maxWidth) {
        return Column(
          children: [
            Expanded(flex: 3, child: month),
            const SizedBox(height: 12),
            Expanded(flex: 2, child: todayPanel()),
          ],
        );
      }
      return Row(
        children: [
          Expanded(flex: 6, child: month),
          const SizedBox(width: 12),
          Expanded(flex: 4, child: todayPanel()),
        ],
      );
    },
  );
  Widget plannerPage() => Row(
    children: [
      Expanded(flex: 4, child: todayPanel()),
      const SizedBox(width: 12),
      Expanded(flex: 6, child: weekPanel()),
    ],
  );
  Future<void> eventEditor({Appointment? existing, String? prefill}) async {
    if (service.preview) {
      notice(
        'Sample appointments are read-only. Leave preview to add real records.',
      );
      return;
    }
    final title = TextEditingController(text: existing?.title ?? prefill ?? '');
    final detail = TextEditingController(text: existing?.detail ?? '');
    DateTime date = existing == null ? focus : DateTime.parse(existing.date);
    int? start = existing?.start, end = existing?.end;
    bool allDay = existing != null && existing.start == null, saving = false;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          insetPadding: const EdgeInsets.all(24),
          title: Text(
            existing == null ? 'New appointment' : 'Edit appointment',
          ),
          content: SizedBox(
            width: 720,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: title,
                    autofocus: prefill == null && existing == null,
                    maxLines: 2,
                    minLines: 1,
                    maxLength: 300,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: const InputDecoration(
                      labelText: 'What’s happening?',
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(dayLabel(date)),
                    onPressed: saving
                        ? null
                        : () async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            final picked = await showDatePicker(
                              context: ctx,
                              initialDate: date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime(2100),
                            );
                            if (picked != null && ctx.mounted) {
                              update(() => date = picked);
                            }
                          },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('All day'),
                    value: allDay,
                    onChanged: saving ? null : (v) => update(() => allDay = v),
                  ),
                  if (!allDay)
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.schedule),
                          label: Text(
                            start == null
                                ? 'Choose start time'
                                : minuteLabel(start),
                          ),
                          onPressed: () async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: start == null
                                  ? const TimeOfDay(hour: 9, minute: 0)
                                  : TimeOfDay(
                                      hour: start! ~/ 60,
                                      minute: start! % 60,
                                    ),
                            );
                            if (t != null && ctx.mounted) {
                              update(() => start = t.hour * 60 + t.minute);
                            }
                          },
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.schedule),
                          label: Text(
                            end == null ? 'Choose end time' : minuteLabel(end),
                          ),
                          onPressed: () async {
                            FocusManager.instance.primaryFocus?.unfocus();
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: end == null
                                  ? const TimeOfDay(hour: 10, minute: 0)
                                  : TimeOfDay(
                                      hour: end! ~/ 60,
                                      minute: end! % 60,
                                    ),
                            );
                            if (t != null && ctx.mounted) {
                              update(() => end = t.hour * 60 + t.minute);
                            }
                          },
                        ),
                      ],
                    ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: detail,
                    maxLines: 3,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: const InputDecoration(
                      labelText: 'Details or location (optional)',
                    ),
                  ),
                  if (error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(ctx).colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (await confirm('Delete this appointment?') &&
                            ctx.mounted) {
                          try {
                            await service.delete(existing.id);
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            if (ctx.mounted) update(() => error = e.toString());
                          }
                        }
                      },
                child: const Text('Delete'),
              ),
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      if (!allDay && (start == null || end == null)) {
                        update(
                          () => error =
                              'Choose both start and end times, or select All day.',
                        );
                        return;
                      }
                      update(() => saving = true);
                      try {
                        await service.saveEvent(
                          id: existing?.id,
                          title: title.text,
                          date: date,
                          start: allDay ? null : start,
                          end: allDay ? null : end,
                          detail: detail.text,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          update(() {
                            saving = false;
                            error = e.toString().replaceFirst(
                              'Invalid argument(s): ',
                              '',
                            );
                          });
                        }
                      }
                    },
              child: Text(saving ? 'Saving…' : 'Save appointment'),
            ),
          ],
        ),
      ),
    );
    // Controllers are disposed after dialog exit animation has released its fields.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    title.dispose();
    detail.dispose();
  }

  Future<bool> confirm(String text) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(text),
          content: const Text(
            'You can undo the last saved change from Settings while this app session stays open.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete'),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> itemEditor(
    String kind, {
    BoardItem? existing,
    String? prefill,
  }) async {
    if (service.preview) {
      notice('Leave sample preview to change your real lists.');
      return;
    }
    final name = kind == 'grocery'
        ? 'grocery item'
        : kind == 'note'
        ? 'note'
        : 'task';
    final text = TextEditingController(text: existing?.title ?? prefill ?? '');
    bool saving = false;
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          insetPadding: const EdgeInsets.all(24),
          title: Text('${existing == null ? 'New' : 'Edit'} $name'),
          content: SizedBox(
            width: 720,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: text,
                    autofocus: true,
                    minLines: kind == 'note' ? 6 : 3,
                    maxLines: kind == 'note' ? 12 : 5,
                    maxLength: 2000,
                    style: const TextStyle(fontSize: 22, height: 1.5),
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    decoration: InputDecoration(
                      labelText: kind == 'note'
                          ? 'Your note'
                          : 'What needs doing?',
                      hintText: kind == 'grocery'
                          ? 'Milk, bread, or something else'
                          : null,
                    ),
                  ),
                  if (error != null)
                    Text(
                      error!,
                      style: TextStyle(color: Theme.of(ctx).colorScheme.error),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            if (existing != null)
              TextButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (await confirm('Delete this $name?') &&
                            ctx.mounted) {
                          try {
                            await service.delete(existing.id);
                            if (ctx.mounted) Navigator.pop(ctx);
                          } catch (e) {
                            if (ctx.mounted) update(() => error = e.toString());
                          }
                        }
                      },
                child: const Text('Delete'),
              ),
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      update(() => saving = true);
                      try {
                        await service.saveItem(
                          kind,
                          text.text,
                          id: existing?.id,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          update(() {
                            saving = false;
                            error = e.toString().replaceFirst(
                              'Invalid argument(s): ',
                              '',
                            );
                          });
                        }
                      }
                    },
              child: Text(saving ? 'Saving…' : 'Save $name'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    text.dispose();
  }

  Future<void> groceryEditor(String text) async {
    final lines = TextEditingController(text: text);
    String? error;
    bool saving = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) => AlertDialog(
          title: const Text('Review grocery items'),
          content: SizedBox(
            width: 650,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Put each item on its own line. Nothing is added until you save.',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: lines,
                    minLines: 5,
                    maxLines: 12,
                    style: const TextStyle(fontSize: 22),
                    decoration: const InputDecoration(
                      labelText: 'One item per line',
                    ),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                  ),
                  if (error != null) Text(error!),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      FocusManager.instance.primaryFocus?.unfocus();
                      update(() => saving = true);
                      try {
                        await service.addGroceries(
                          lines.text
                              .split('\n')
                              .where((s) => s.trim().isNotEmpty)
                              .toList(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          update(() {
                            saving = false;
                            error = e.toString();
                          });
                        }
                      }
                    },
              child: const Text('Add items'),
            ),
          ],
        ),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));
    lines.dispose();
  }

  Future<void> settings() async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AnimatedBuilder(
        animation: service,
        builder: (ctx, _) => AlertDialog(
          insetPadding: const EdgeInsets.all(24),
          title: const Text('HomeBoard Next'),
          content: SizedBox(
            width: 720,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Your board, on this display',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Version 0.1.25 · Flutter · separate from HomeBoard\nAppointments, lists, notes and ink are saved locally.',
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(ctx).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AppUpdatesPage(service: service),
                      ),
                    ),
                    icon: const Icon(Icons.system_update_outlined),
                    label: const Text('App updates'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: service.preview
                        ? null
                        : () => Navigator.of(ctx).push(
                            MaterialPageRoute<void>(
                              builder: (_) => BackupsPage(service: service),
                            ),
                          ),
                    icon: const Icon(Icons.backup_outlined),
                    label: const Text('Backups'),
                  ),
                  const SizedBox(height: 20),
                  const Text('Appearance'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final option in [
                        ('night', 'Nightboard'),
                        ('light', 'Modern light'),
                        ('buckeye', 'Buckeye'),
                      ])
                        ChoiceChip(
                          label: Text(option.$2),
                          selected: service.data.palette == option.$1,
                          onSelected: service.preview
                              ? null
                              : (_) => run(
                                  () => service.settings(palette: option.$1),
                                ),
                        ),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Preview a sample board'),
                    subtitle: const Text(
                      'Fictional records, read-only. Your records stay separate.',
                    ),
                    value: service.preview,
                    onChanged: (v) => service.setPreview(v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Filled sample week'),
                    subtitle: const Text(
                      'Hourly 7 AM–8 PM every day, plus all-day plans. '
                      '24 groceries, 24 tasks and 10 notes. Fictional, read-only.',
                    ),
                    value: service.filledPreview,
                    onChanged: (v) => service.setPreview(true, filled: v),
                  ),
                  OutlinedButton.icon(
                    onPressed: service.preview ? null : () => showAiSetup(ctx),
                    icon: const Icon(Icons.key_outlined),
                    label: const Text('Handwriting AI'),
                  ),
                  OutlinedButton.icon(
                    onPressed: service.canUndo ? () => run(service.undo) : null,
                    icon: const Icon(Icons.undo),
                    label: const Text('Undo last saved change'),
                  ),
                  const Divider(height: 32),
                  OutlinedButton.icon(
                    onPressed: service.preview
                        ? null
                        : () async {
                            final portrait =
                                MediaQuery.sizeOf(context).height >
                                MediaQuery.sizeOf(context).width;
                            final apply = await showDialog<bool>(
                              context: ctx,
                              builder: (c) => AlertDialog(
                                title: const Text(
                                  'Apply the latest dashboard layout?',
                                ),
                                content: const Text(
                                  'This replaces panel positions for the current orientation only. Your records and the other orientation stay as they are.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(c, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(c, true),
                                    child: const Text('Apply layout'),
                                  ),
                                ],
                              ),
                            );
                            if (apply == true) {
                              await run(
                                () => service.saveLayout(
                                  portrait,
                                  defaultLayout(portrait),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.dashboard_customize_outlined),
                    label: const Text(
                      'Apply latest layout for this orientation',
                    ),
                  ),
                  const Divider(height: 32),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.view_compact_outlined),
                    label: const Text('Use content-focused layout'),
                    onPressed: service.preview ? null : applyCompactLayout,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Device',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    'To open automatically after boot, choose HomeBoard Next as your Home app in Android settings after testing. This app will not choose itself.',
                  ),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      OutlinedButton(
                        onPressed: () => deviceSettings('general'),
                        child: const Text('Android settings'),
                      ),
                      OutlinedButton(
                        onPressed: () => deviceSettings('home'),
                        child: const Text('Choose Home app'),
                      ),
                      OutlinedButton(
                        onPressed: () => deviceSettings('developer'),
                        child: const Text('Developer options'),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  const Text(
                    'Phone access',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                  ),
                  const Text(
                    'No network listener is running. Future phone access will use the same validated board operations, with explicit secure pairing.',
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'OpenRouter smart ink review is optional and uses your personal encrypted key. Calendar sync and voice commands are not connected in this separate app. Existing HomeBoard settings remain there.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> deviceSettings(String page) => run(
    () => AndroidBoardRepository.channel.invokeMethod<void>('settings', {
      'page': page,
    }),
  );
}
