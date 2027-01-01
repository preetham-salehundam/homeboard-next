import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

String dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime midnight(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime monday(DateTime d) =>
    midnight(d).subtract(Duration(days: d.weekday - 1));
String newId() => List.generate(
  16,
  (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();
const weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];
const months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];
String dayLabel(DateTime d) =>
    '${weekdays[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
String clockLabel(DateTime d) =>
    '${d.hour % 12 == 0 ? 12 : d.hour % 12}:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
String minuteLabel(int? m) =>
    m == null ? 'All day' : clockLabel(DateTime(2000, 1, 1, m ~/ 60, m % 60));

class Appointment {
  final String id, title, date, detail;
  final int? start, end;
  const Appointment({
    required this.id,
    required this.title,
    required this.date,
    this.start,
    this.end,
    this.detail = '',
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'date': date,
    'start': start,
    'end': end,
    'detail': detail,
  };
  factory Appointment.fromJson(Map<String, dynamic> m) => Appointment(
    id: m['id'],
    title: m['title'],
    date: m['date'],
    start: m['start'],
    end: m['end'],
    detail: m['detail'] ?? '',
  );
}

class BoardItem {
  final String id, title, kind;
  final bool done;
  const BoardItem({
    required this.id,
    required this.title,
    required this.kind,
    this.done = false,
  });
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'kind': kind,
    'done': done,
  };
  factory BoardItem.fromJson(Map<String, dynamic> m) => BoardItem(
    id: m['id'],
    title: m['title'],
    kind: m['kind'],
    done: m['done'] ?? false,
  );
}

class InkPoint {
  final double x, y;
  final int t;
  const InkPoint(this.x, this.y, this.t);
  Map<String, dynamic> toJson() => {'x': x, 'y': y, 't': t};
  factory InkPoint.fromJson(Map<String, dynamic> m) =>
      InkPoint((m['x'] as num).toDouble(), (m['y'] as num).toDouble(), m['t']);
}

class InkStroke {
  final String id;
  final List<InkPoint> points;
  InkStroke(this.id, List<InkPoint> points)
    : points = List.unmodifiable(points);
  Map<String, dynamic> toJson() => {
    'id': id,
    'points': points.map((p) => p.toJson()).toList(),
  };
  factory InkStroke.fromJson(Map<String, dynamic> m) => InkStroke(
    m['id'],
    (m['points'] as List)
        .map((p) => InkPoint.fromJson(Map<String, dynamic>.from(p)))
        .toList(),
  );
}

class Placement {
  final String id;
  final int x, y, w, h;
  const Placement(this.id, this.x, this.y, this.w, this.h);
  bool overlaps(Placement b) =>
      x < b.x + b.w && x + w > b.x && y < b.y + b.h && y + h > b.y;
  bool get valid =>
      x >= 0 && y >= 0 && w >= 3 && h >= 3 && x + w <= 12 && y + h <= 12;
  Map<String, dynamic> toJson() => {'id': id, 'x': x, 'y': y, 'w': w, 'h': h};
  factory Placement.fromJson(Map<String, dynamic> m) =>
      Placement(m['id'], m['x'], m['y'], m['w'], m['h']);
}

List<Placement> defaultLayout(bool portrait) => portrait
    ? const [
        Placement('today', 0, 0, 6, 5),
        Placement('notes', 0, 5, 6, 3),
        Placement('ink', 0, 8, 6, 4),
        Placement('week', 6, 0, 6, 6),
        Placement('grocery', 6, 6, 6, 3),
        Placement('task', 6, 9, 6, 3),
      ]
    : const [
        Placement('today', 0, 0, 4, 6),
        Placement('notes', 0, 6, 4, 6),
        Placement('week', 4, 0, 5, 7),
        Placement('ink', 4, 7, 5, 5),
        Placement('grocery', 9, 0, 3, 6),
        Placement('task', 9, 6, 3, 6),
      ];
// Optional content-focused preset; only an explicit Settings action applies it.
List<Placement> compactLayout(bool portrait) => portrait
    ? const [
        Placement('today', 0, 0, 6, 3),
        Placement('notes', 0, 3, 6, 3),
        Placement('grocery', 0, 6, 6, 3),
        Placement('task', 0, 9, 6, 3),
        Placement('week', 6, 0, 6, 8),
        Placement('ink', 6, 8, 6, 4),
      ]
    : const [
        Placement('today', 0, 0, 4, 4),
        Placement('notes', 0, 4, 4, 3),
        Placement('ink', 0, 7, 4, 5),
        Placement('week', 4, 0, 5, 12),
        Placement('grocery', 9, 0, 3, 6),
        Placement('task', 9, 6, 3, 6),
      ];
// Both generations remain valid: saved custom layouts are never reset on upgrade.
bool layoutValid(List<Placement> p) {
  final ids = p.map((e) => e.id).toSet();
  const base = {'today', 'week', 'ink', 'grocery', 'task'};
  return (p.length == 5 || p.length == 6) &&
      ids.length == p.length &&
      ids.containsAll(base) &&
      (p.length == 5 || ids.contains('notes')) &&
      p.every((e) => e.valid) &&
      !p.any((a) => p.any((b) => a.id != b.id && a.overlaps(b)));
}

// Plan the entire move before commit. Other widgets keep their exact dimensions.
List<Placement>? planPlacement(List<Placement> layout, Placement moved) {
  if (!moved.valid) return null;
  final displaced = layout
      .where((p) => p.id != moved.id && p.overlaps(moved))
      .toList();
  final stable =
      layout
          .where((p) => p.id != moved.id && !displaced.any((b) => b.id == p.id))
          .toList()
        ..add(moved);
  int budget = 5000;
  bool place(int index) {
    if (index == displaced.length) return true;
    if (--budget < 0) return false;
    final old = displaced[index];
    final candidates = <Placement>[];
    for (int y = 0; y <= 12 - old.h; y++) {
      for (int x = 0; x <= 12 - old.w; x++) {
        candidates.add(Placement(old.id, x, y, old.w, old.h));
      }
    }
    candidates.sort(
      (a, b) => ((a.x - old.x).abs() + (a.y - old.y).abs()).compareTo(
        (b.x - old.x).abs() + (b.y - old.y).abs(),
      ),
    );
    for (final c in candidates) {
      if (!stable.any((b) => b.overlaps(c))) {
        stable.add(c);
        if (place(index + 1)) return true;
        stable.removeLast();
      }
    }
    return false;
  }

  if (!place(0)) return null;
  return layout.map((p) => stable.firstWhere((b) => b.id == p.id)).toList();
}

/// A local, reviewed proposal. Recognition and type suggestions never create records.
class InkReviewEntry {
  final String id, rawText, kind, title;
  final List<String> strokeIds, candidates, groceries, addedIds;
  final String? date;
  final int? start, end;
  final bool allDay, itemsReviewed, checked, archived;
  InkReviewEntry({
    required this.id,
    required this.rawText,
    required List<String> strokeIds,
    this.kind = 'unknown',
    this.title = '',
    List<String> candidates = const [],
    List<String> groceries = const [],
    List<String> addedIds = const [],
    this.date,
    this.start,
    this.end,
    this.allDay = false,
    this.itemsReviewed = false,
    this.checked = false,
    this.archived = false,
  }) : strokeIds = List.unmodifiable(strokeIds),
       candidates = List.unmodifiable(candidates),
       groceries = List.unmodifiable(groceries),
       addedIds = List.unmodifiable(addedIds);
  bool get added => addedIds.isNotEmpty;
  String? get problem {
    if (!['event', 'task', 'grocery', 'note'].contains(kind)) {
      return 'Choose a type';
    }
    if (title.trim().isEmpty) return 'Edit text';
    if (title.trim().length > (kind == 'event' ? 300 : 2000)) {
      return 'Shorten text';
    }
    if (kind == 'event') {
      final d = date == null ? null : DateTime.tryParse(date!);
      if (d == null || dayKey(d) != date || d.year < 2000 || d.year > 2100) {
        return 'Choose day';
      }
      if (!allDay) {
        if (start == null) return 'Choose time';
        if (end == null) return 'Choose duration';
        if (start! < 0 || start! >= 1440 || end! > 1440 || end! <= start!) {
          return 'Check times';
        }
      }
    }
    if (kind == 'grocery' &&
        (!itemsReviewed ||
            groceries.isEmpty ||
            groceries.length > 100 ||
            groceries.any((t) => t.trim().isEmpty || t.trim().length > 300))) {
      return 'Review items';
    }
    return null;
  }

  InkReviewEntry copy({
    String? rawText,
    String? kind,
    String? title,
    List<String>? groceries,
    List<String>? addedIds,
    String? date,
    int? start,
    int? end,
    bool? allDay,
    bool? itemsReviewed,
    bool? checked,
    bool? archived,
    bool clearDate = false,
    bool clearStart = false,
    bool clearEnd = false,
  }) => InkReviewEntry(
    id: id,
    rawText: rawText ?? this.rawText,
    strokeIds: strokeIds,
    kind: kind ?? this.kind,
    title: title ?? this.title,
    candidates: candidates,
    groceries: groceries ?? this.groceries,
    addedIds: addedIds ?? this.addedIds,
    date: clearDate ? null : date ?? this.date,
    start: clearStart ? null : start ?? this.start,
    end: clearEnd ? null : end ?? this.end,
    allDay: allDay ?? this.allDay,
    itemsReviewed: itemsReviewed ?? this.itemsReviewed,
    checked: checked ?? this.checked,
    archived: archived ?? this.archived,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'rawText': rawText,
    'strokeIds': strokeIds,
    'kind': kind,
    'title': title,
    'candidates': candidates,
    'groceries': groceries,
    'addedIds': addedIds,
    'date': date,
    'start': start,
    'end': end,
    'allDay': allDay,
    'itemsReviewed': itemsReviewed,
    'checked': checked,
    'archived': archived,
  };
  factory InkReviewEntry.fromJson(Map<String, dynamic> j) => InkReviewEntry(
    id: j['id'],
    rawText: j['rawText'],
    strokeIds: List<String>.from(j['strokeIds']),
    kind: j['kind'],
    title: j['title'],
    candidates: List<String>.from(j['candidates']),
    groceries: List<String>.from(j['groceries']),
    addedIds: List<String>.from(j['addedIds']),
    date: j['date'],
    start: j['start'],
    end: j['end'],
    allDay: j['allDay'],
    itemsReviewed: j['itemsReviewed'],
    checked: j['checked'],
    archived: j['archived'] ?? false,
  );
}

class BoardData {
  final int revision;
  final List<Appointment> events;
  final List<BoardItem> items;
  final List<InkStroke> strokes;
  final List<InkReviewEntry> inkReview;
  final List<String> photos;
  final String palette;
  final bool photoWall;
  final int photoIntervalSeconds;
  final String photoFit;
  final String listDensity;
  final Map<String, List<Placement>> layouts;
  BoardData({
    this.revision = 0,
    List<Appointment> events = const [],
    List<BoardItem> items = const [],
    List<InkStroke> strokes = const [],
    List<InkReviewEntry> inkReview = const [],
    List<String> photos = const [],
    this.palette = 'night',
    this.photoWall = false,
    this.photoIntervalSeconds = 30,
    this.photoFit = 'fit',
    this.listDensity = 'compact',
    Map<String, List<Placement>> layouts = const {},
  }) : events = List.unmodifiable(events),
       items = List.unmodifiable(items),
       strokes = List.unmodifiable(strokes),
       inkReview = List.unmodifiable(inkReview),
       photos = List.unmodifiable(photos),
       layouts = Map<String, List<Placement>>.unmodifiable(
         layouts.map((k, v) => MapEntry(k, List<Placement>.unmodifiable(v))),
       );
  BoardData copy({
    int? revision,
    List<Appointment>? events,
    List<BoardItem>? items,
    List<InkStroke>? strokes,
    List<InkReviewEntry>? inkReview,
    List<String>? photos,
    String? palette,
    bool? photoWall,
    int? photoIntervalSeconds,
    String? photoFit,
    String? listDensity,
    Map<String, List<Placement>>? layouts,
  }) => BoardData(
    revision: revision ?? this.revision,
    events: events ?? this.events,
    items: items ?? this.items,
    strokes: strokes ?? this.strokes,
    inkReview: inkReview ?? this.inkReview,
    photos: photos ?? this.photos,
    palette: palette ?? this.palette,
    photoWall: photoWall ?? this.photoWall,
    photoIntervalSeconds: photoIntervalSeconds ?? this.photoIntervalSeconds,
    photoFit: photoFit ?? this.photoFit,
    listDensity: listDensity ?? this.listDensity,
    layouts: layouts ?? this.layouts,
  );
  Map<String, dynamic> toJson() => {
    'schema': 1,
    'revision': revision,
    'events': events.map((e) => e.toJson()).toList(),
    'items': items.map((e) => e.toJson()).toList(),
    'strokes': strokes.map((e) => e.toJson()).toList(),
    'inkReview': inkReview.map((e) => e.toJson()).toList(),
    'photos': photos,
    'palette': palette,
    'photoWall': photoWall,
    'photoIntervalSeconds': photoIntervalSeconds,
    'photoFit': photoFit,
    'listDensity': listDensity,
    'layouts': layouts.map(
      (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
    ),
  };
  factory BoardData.decode(String s) {
    final m = jsonDecode(s) as Map<String, dynamic>;
    if (m['schema'] != 1) throw StateError('Unsupported data version.');
    return BoardData(
      revision: m['revision'],
      events: (m['events'] as List)
          .map((e) => Appointment.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      items: (m['items'] as List)
          .map((e) => BoardItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      strokes: (m['strokes'] as List)
          .map((e) => InkStroke.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      inkReview: (m['inkReview'] as List? ?? [])
          .map((e) => InkReviewEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      photos: List<String>.from(m['photos']),
      palette: m['palette'],
      photoWall: m['photoWall'] ?? false,
      photoIntervalSeconds: m['photoIntervalSeconds'] ?? 30,
      photoFit: m['photoFit'] ?? 'fit',
      listDensity: m['listDensity'] ?? 'compact',
      layouts: (m['layouts'] as Map).map(
        (k, v) => MapEntry(
          k as String,
          (v as List)
              .map((e) => Placement.fromJson(Map<String, dynamic>.from(e)))
              .toList(),
        ),
      ),
    );
  }
  List<Appointment> on(DateTime date) =>
      events.where((e) => e.date == dayKey(date)).toList()
        ..sort((a, b) => (a.start ?? -1).compareTo(b.start ?? -1));
}

abstract interface class BoardRepository {
  Future<BoardData> load();
  Future<void> save(BoardData value, int expectedRevision);
}

class AndroidBoardRepository implements BoardRepository {
  static const channel = MethodChannel('com.homeboard.flutter/device');
  @override
  Future<BoardData> load() async {
    final s = await channel.invokeMethod<String>('load');
    return s == null ? BoardData() : BoardData.decode(s);
  }

  @override
  Future<void> save(BoardData value, int expectedRevision) =>
      channel.invokeMethod('save', {
        'json': jsonEncode(value.toJson()),
        'expectedRevision': expectedRevision,
      });
}

// UI and future authenticated phone/API adapters must call this service, never write storage.
class BoardService extends ChangeNotifier {
  final BoardRepository repository;
  BoardData data = BoardData();
  BoardData? _undo;
  bool ready = false, busy = false, preview = false, filledPreview = false;
  String? error;
  BoardService(this.repository);
  Future<void> initialize() async {
    try {
      data = await repository.load();
      ready = true;
    } catch (_) {
      error =
          'Could not read the board. Existing data has been protected. Restart or restore a backup.';
    }
    notifyListeners();
  }

  void setPreview(bool value, {bool filled = false}) {
    preview = value;
    filledPreview = value && filled;
    notifyListeners();
  }

  Future<void> _commit(BoardData Function(BoardData) operation) async {
    if (!ready) throw StateError('The board could not be loaded.');
    if (preview) throw StateError('Leave sample preview to make changes.');
    if (busy) throw StateError('A save is still in progress. Try again.');
    busy = true;
    notifyListeners();
    try {
      final next = operation(data).copy(revision: data.revision + 1);
      await repository.save(next, data.revision);
      _undo = data;
      data = next;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  bool get canUndo => _undo != null && !busy && !preview;
  Future<void> restoreBackup(
    BoardData snapshot, {
    required int expectedRevision,
  }) => _commit((current) {
    if (current.revision != expectedRevision) {
      throw StateError(
        'The board changed. Review the backup again before restoring.',
      );
    }
    final checked = validateBackupData(jsonEncode(snapshot.toJson()));
    return checked.copy(photoWall: current.photoWall || checked.photoWall);
  });
  Future<void> undo() async {
    final old = _undo;
    if (old == null) return;
    await _commit((_) => old);
    _undo = null;
    notifyListeners();
  }

  Future<void> saveEvent({
    String? id,
    required String title,
    required DateTime date,
    int? start,
    int? end,
    String detail = '',
  }) => _commit((s) {
    final t = title.trim();
    if (t.isEmpty || t.length > 300) {
      throw ArgumentError('Enter an appointment title (up to 300 characters).');
    }
    if ((start == null) != (end == null) ||
        start != null && (start < 0 || end! > 1440 || end <= start)) {
      throw ArgumentError('End time must be after start time on the same day.');
    }
    if (id != null && !s.events.any((e) => e.id == id)) {
      throw StateError('This appointment no longer exists.');
    }
    final item = Appointment(
      id: id ?? newId(),
      title: t,
      date: dayKey(date),
      start: start,
      end: end,
      detail: detail.trim(),
    );
    return s.copy(events: [...s.events.where((e) => e.id != item.id), item]);
  });
  Future<void> saveItem(String kind, String title, {String? id}) =>
      _commit((s) {
        if (!['task', 'grocery', 'note'].contains(kind)) {
          throw ArgumentError('Unknown list type.');
        }
        final t = title.trim();
        if (t.isEmpty || t.length > 2000) {
          throw ArgumentError('Enter some text (up to 2,000 characters).');
        }
        if (id != null && !s.items.any((e) => e.id == id)) {
          throw StateError('This item no longer exists.');
        }
        final old = s.items.where((e) => e.id == id).firstOrNull;
        final item = BoardItem(
          id: id ?? newId(),
          kind: kind,
          title: t,
          done: old?.done ?? false,
        );
        return s.copy(items: [...s.items.where((e) => e.id != item.id), item]);
      });
  Future<void> addGroceries(List<String> titles) => _commit((s) {
    final values = titles.map((e) => e.trim()).toList();
    if (values.isEmpty ||
        values.any((e) => e.isEmpty || e.length > 300) ||
        values.length > 100) {
      throw ArgumentError('Review each grocery item before adding.');
    }
    return s.copy(
      items: [
        ...s.items,
        ...values.map((t) => BoardItem(id: newId(), title: t, kind: 'grocery')),
      ],
    );
  });
  Future<void> toggle(String id) => _commit(
    (s) => s.copy(
      items: s.items
          .map(
            (e) => e.id == id
                ? BoardItem(
                    id: e.id,
                    title: e.title,
                    kind: e.kind,
                    done: !e.done,
                  )
                : e,
          )
          .toList(),
    ),
  );
  Future<void> delete(String id) => _commit(
    (s) => s.copy(
      events: s.events.where((e) => e.id != id).toList(),
      items: s.items.where((e) => e.id != id).toList(),
    ),
  );
  Future<void> saveInk(List<InkStroke> strokes) => _commit((s) {
    final ids = strokes.map((e) => e.id).toSet();
    if (ids.length != strokes.length) {
      throw ArgumentError('Ink identities must be unique.');
    }
    final old = {for (final stroke in s.strokes) stroke.id: stroke};
    for (final stroke in strokes) {
      if (old.containsKey(stroke.id) &&
          jsonEncode(old[stroke.id]!.toJson()) != jsonEncode(stroke.toJson())) {
        throw ArgumentError('Keep original strokes immutable.');
      }
    }
    return s.copy(strokes: strokes);
  });
  Future<void> saveInkReview(List<InkReviewEntry> entries) => _commit((s) {
    if (entries.length > 1000 ||
        entries.map((e) => e.id).toSet().length != entries.length) {
      throw ArgumentError('Too many or duplicate review passages.');
    }
    final added = {for (final e in s.inkReview.where((e) => e.added)) e.id: e};
    for (final e in entries) {
      if (e.id.isEmpty ||
          (e.archived && !e.added) ||
          e.id.length > 128 ||
          e.title.length > 2000 ||
          !['event', 'task', 'grocery', 'note', 'unknown'].contains(e.kind) ||
          e.strokeIds.length > 2000 ||
          e.strokeIds.any((id) => id.isEmpty || id.length > 128) ||
          e.groceries.length > 100 ||
          e.groceries.any((t) => t.length > 300) ||
          e.strokeIds.isEmpty ||
          e.strokeIds.toSet().length != e.strokeIds.length ||
          e.rawText.length > 4000 ||
          e.candidates.length > 5 ||
          e.candidates.any((t) => t.length > 4000)) {
        throw ArgumentError('Invalid handwriting draft.');
      }
      if (e.added && !added.containsKey(e.id)) {
        throw ArgumentError('Only a reviewed save can mark a passage added.');
      }
      if (added.containsKey(e.id) &&
          jsonEncode(e.toJson()) != jsonEncode(added[e.id]!.toJson())) {
        throw StateError('This passage has already been added.');
      }
    }
    return s.copy(
      inkReview: [
        ...added.values,
        ...entries.where((e) => !added.containsKey(e.id)),
      ],
    );
  });
  Future<void> clearInkReview() => _commit(
    (s) => s.copy(
      inkReview: s.inkReview
          .where((e) => e.added)
          .map((e) => e.copy(archived: true))
          .toList(),
    ),
  );
  Future<int> commitInkReview(
    List<String> selectedIds, {
    bool acceptValidatedGroceries = false,
  }) async {
    int count = 0;
    await _commit((s) {
      final ids = selectedIds.toSet();
      if (ids.isEmpty || ids.length != selectedIds.length || ids.length > 100) {
        throw ArgumentError('Select up to 100 reviewed passages.');
      }
      final chosen = s.inkReview.where((e) => ids.contains(e.id)).toList();
      if (chosen.length != ids.length) {
        throw StateError('Review changed. Select the passages again.');
      }
      final inkIds = s.strokes.map((e) => e.id).toSet();
      for (final e in chosen) {
        if (e.added) throw StateError('This passage has already been added.');
        if (!e.strokeIds.every(inkIds.contains)) {
          throw StateError('Original ink changed. Review this passage again.');
        }
        final proposal = acceptValidatedGroceries && e.kind == 'grocery'
            ? e.copy(itemsReviewed: true)
            : e;
        if (proposal.problem != null) throw ArgumentError(proposal.problem!);
      }
      final events = [...s.events];
      final items = [...s.items];
      final completed = <String, InkReviewEntry>{};
      for (final e in chosen) {
        final recordIds = <String>[];
        if (e.kind == 'event') {
          final id = newId();
          recordIds.add(id);
          events.add(
            Appointment(
              id: id,
              title: e.title.trim(),
              date: e.date!,
              start: e.allDay ? null : e.start,
              end: e.allDay ? null : e.end,
            ),
          );
        } else {
          for (final title in e.kind == 'grocery' ? e.groceries : [e.title]) {
            final id = newId();
            recordIds.add(id);
            items.add(BoardItem(id: id, title: title.trim(), kind: e.kind));
          }
        }
        count += recordIds.length;
        completed[e.id] = e.copy(
          addedIds: recordIds,
          checked: false,
          itemsReviewed: acceptValidatedGroceries && e.kind == 'grocery'
              ? true
              : e.itemsReviewed,
        );
      }
      return s.copy(
        events: events,
        items: items,
        inkReview: s.inkReview.map((e) => completed[e.id] ?? e).toList(),
      );
    });
    return count;
  }

  Future<void> settings({
    String? palette,
    bool? photoWall,
    List<String>? photos,
    int? photoIntervalSeconds,
    String? photoFit,
    String? listDensity,
  }) => _commit((s) {
    if (photoIntervalSeconds != null &&
        ![0, 10, 30, 60, 300].contains(photoIntervalSeconds)) {
      throw ArgumentError('Choose a supported photo interval.');
    }
    if (photoFit != null && !['fit', 'fill'].contains(photoFit)) {
      throw ArgumentError('Choose Fit or Fill.');
    }
    if (listDensity != null &&
        !['compact', 'comfortable', 'spacious'].contains(listDensity)) {
      throw ArgumentError('Choose a supported list spacing.');
    }
    return s.copy(
      palette: palette,
      photoFit: photoFit,
      photoWall: photoWall,
      photos: photos,
      photoIntervalSeconds: photoIntervalSeconds,
      listDensity: listDensity,
    );
  });
  Future<void> saveLayout(bool portrait, List<Placement> layout) => _commit((
    s,
  ) {
    if (!layoutValid(layout)) throw ArgumentError('No room for this layout.');
    return s.copy(
      layouts: {...s.layouts, portrait ? 'portrait' : 'landscape': layout},
    );
  });
}

BoardData sampleBoard(DateTime now, {bool filled = false}) {
  if (filled) return filledSampleBoard(now);
  final mon = monday(now);
  final events = <Appointment>[];
  const entries = [
    ['Dentist', 'Piano lesson'],
    ['Soccer practice'],
    ['Lunch with Sam', 'Family dinner'],
    ['Car service', 'Walk with Alex'],
    ['School holiday'],
    ['Farmers market', 'Dinner with friends'],
    ['Plan next week'],
  ];
  for (int day = 0; day < 7; day++) {
    for (int i = 0; i < entries[day].length; i++) {
      final all = day == 4;
      final start = i == 0 ? 9 * 60 + day * 30 : 18 * 60;
      events.add(
        Appointment(
          id: 'sample-$day-$i',
          title: entries[day][i],
          date: dayKey(mon.add(Duration(days: day))),
          start: all ? null : start,
          end: all ? null : start + 60,
        ),
      );
    }
  }
  return BoardData(
    events: events,
    items: [
      for (final t in [
        'Milk',
        'Eggs',
        'Apples',
        'Bread',
        'Coffee',
        'Salad greens',
      ])
        BoardItem(id: 'sample-g-$t', title: t, kind: 'grocery'),
      for (final t in [
        'Book plumber',
        'Water plants',
        'Return parcel',
        'Check smoke alarms',
        'Order filters',
        'Plan meals',
      ])
        BoardItem(id: 'sample-t-$t', title: t, kind: 'task'),
      const BoardItem(
        id: 'sample-note',
        title: 'Weekend plans\nBring the picnic blanket.',
        kind: 'note',
      ),
      const BoardItem(
        id: 'sample-note-2',
        title: 'Guest Wi-Fi\nAsk Alex about the guest network.',
        kind: 'note',
      ),
      const BoardItem(
        id: 'sample-note-3',
        title: 'Around the house\nReplace the hallway bulb.',
        kind: 'note',
      ),
    ],
  );
}

// Deterministic fictional load preview; never written to BoardRepository.
BoardData filledSampleBoard(DateTime now) {
  final mon = monday(now);
  const activities = [
    'Morning walk',
    'School drop-off',
    'Project planning',
    'Dentist appointment',
    'Library visit',
    'Lunch with friends',
    'Work session',
    'Home maintenance',
    'Music lesson',
    'Soccer practice',
    'Pick up groceries',
    'Family dinner',
    'Read together',
    'Plan tomorrow',
  ];
  const groceries = [
    'Milk',
    'Eggs',
    'Apples',
    'Whole-grain bread',
    'Coffee',
    'Salad greens',
    'Bananas',
    'Greek yogurt',
    'Tomatoes',
    'Potatoes',
    'Brown rice',
    'Pasta',
    'Olive oil',
    'Cheddar cheese',
    'Carrots',
    'Avocados',
    'Frozen berries',
    'Oat milk — unsweetened, two cartons',
    'Peanut butter',
    'Lentils',
    'Dish soap',
    'Paper towels',
    'Laundry detergent',
    'Fresh basil',
  ];
  const tasks = [
    'Book plumber',
    'Water plants',
    'Return parcel',
    'Check smoke alarms',
    'Order filters',
    'Plan meals',
    'Take out recycling',
    'Fold laundry',
    'Renew library books',
    'Schedule car service',
    'Pay electricity bill',
    'Organize hallway cupboard',
    'Pick up prescription',
    'Clean fridge',
    'Mow the lawn',
    'Send birthday card',
    'Back up family photos',
    'Measure the dining room window for new curtains',
    'Sort donations',
    'Replace porch light',
    'Review school forms',
    'Book annual checkup',
    'Charge bike lights',
    'Prepare bags for Monday',
  ];
  const notes = [
    'Weekend plans\nBring the picnic blanket and refill water bottles before leaving.',
    'Guest Wi-Fi\nAsk Alex about the guest network.',
    'Around the house\nReplace the hallway bulb and check the loose shelf.',
    'School reminders\nLibrary books on Tuesday. Sports kit on Thursday.',
    'Meal ideas\nVegetable curry, baked pasta and homemade pizza.',
    'Garden plans\nPlant basil and mint near the kitchen window.',
    'Gift ideas\nA new sketchbook, a puzzle and a family museum visit.',
    'Trip checklist\nPack chargers, rain jackets, snacks and walking shoes.',
    'House projects\nMeasure the pantry shelves before buying storage boxes.',
    'Sunday reset\nCheck the coming week together and prepare school bags.',
  ];
  return BoardData(
    events: [
      for (int day = 0; day < 7; day++) ...[
        Appointment(
          id: 'filled-$day-all',
          title: 'Family plan',
          date: dayKey(mon.add(Duration(days: day))),
        ),
        for (int hour = 7; hour <= 20; hour++)
          Appointment(
            id: 'filled-$day-$hour',
            title: activities[(hour - 7 + day * 2) % activities.length],
            date: dayKey(mon.add(Duration(days: day))),
            start: hour * 60,
            end: hour * 60 + 45,
          ),
      ],
    ],
    items: [
      for (int i = 0; i < groceries.length; i++)
        BoardItem(
          id: 'filled-g-$i',
          title: groceries[i],
          kind: 'grocery',
          done: i % 7 == 2,
        ),
      for (int i = 0; i < tasks.length; i++)
        BoardItem(
          id: 'filled-t-$i',
          title: tasks[i],
          kind: 'task',
          done: i % 8 == 3,
        ),
      for (int i = 0; i < notes.length; i++)
        BoardItem(id: 'filled-n-$i', title: notes[i], kind: 'note'),
    ],
  );
}

BoardData validateBackupData(String json) {
  if (utf8.encode(json).length > 8000000) {
    throw const FormatException('Backup board is too large.');
  }
  final raw = jsonDecode(json);
  const keys = {
    'schema',
    'revision',
    'events',
    'items',
    'strokes',
    'inkReview',
    'photos',
    'palette',
    'photoWall',
    'photoIntervalSeconds',
    'photoFit',
    'listDensity',
    'layouts',
  };
  if (raw is! Map || raw.keys.any((k) => !keys.contains(k))) {
    throw const FormatException('Unexpected backup data.');
  }
  final board = BoardData.decode(json);
  bool id(String value) => value.isNotEmpty && value.length <= 128;
  if (board.revision < 0 ||
      !['night', 'light', 'buckeye'].contains(board.palette) ||
      !['fit', 'fill'].contains(board.photoFit) ||
      !['compact', 'comfortable', 'spacious'].contains(board.listDensity) ||
      ![0, 10, 30, 60, 300].contains(board.photoIntervalSeconds) ||
      board.events.length + board.items.length > 20000 ||
      board.strokes.length > 20000 ||
      board.inkReview.length > 1000 ||
      board.photos.length > 1000) {
    throw const FormatException('Unsupported backup settings or size.');
  }
  final records = <String>{};
  for (final e in board.events) {
    final date = DateTime.tryParse(e.date);
    if (!id(e.id) ||
        !records.add(e.id) ||
        e.title.trim().isEmpty ||
        e.title.length > 300 ||
        date == null ||
        dayKey(date) != e.date ||
        date.year < 2000 ||
        date.year > 2100 ||
        (e.start == null) != (e.end == null) ||
        e.start != null &&
            (e.start! < 0 || e.end! > 1440 || e.end! <= e.start!)) {
      throw const FormatException('Invalid backup appointment.');
    }
  }
  for (final e in board.items) {
    if (!id(e.id) ||
        !records.add(e.id) ||
        !['task', 'grocery', 'note'].contains(e.kind) ||
        e.title.trim().isEmpty ||
        e.title.length > 2000) {
      throw const FormatException('Invalid backup list or note.');
    }
  }
  final strokes = <String>{};
  int points = 0;
  for (final stroke in board.strokes) {
    if (!id(stroke.id) || !strokes.add(stroke.id)) {
      throw const FormatException('Duplicate backup strokes.');
    }
    for (final p in stroke.points) {
      if (++points > 250000 ||
          !p.x.isFinite ||
          !p.y.isFinite ||
          p.x.abs() > 1000000 ||
          p.y.abs() > 1000000 ||
          p.t < 0) {
        throw const FormatException('Invalid backup handwriting.');
      }
    }
  }
  final reviews = <String>{};
  for (final e in board.inkReview) {
    if ((e.archived && !e.added) ||
        !id(e.id) ||
        !reviews.add(e.id) ||
        e.rawText.length > 8000 ||
        e.title.length > 2000 ||
        !['unknown', 'event', 'task', 'grocery', 'note'].contains(e.kind) ||
        e.strokeIds.length > 2000 ||
        !e.strokeIds.every(id) ||
        e.groceries.length > 100 ||
        e.groceries.any((t) => t.length > 300) ||
        e.candidates.length > 5 ||
        e.candidates.any((t) => t.length > 8000) ||
        e.addedIds.length > 100 ||
        !e.addedIds.every(id)) {
      throw const FormatException('Invalid backup review draft.');
    }
    // Missing source ink/fields are preserved as pending drafts, never executed.
  }
  final photo = RegExp(
    r'^/data/(?:user/[0-9]+|data)/com\.homeboard\.homeboard_flutter/files/photos/[a-fA-F0-9-]+\.img$',
  );
  if (board.photos.any((p) => !photo.hasMatch(p)) ||
      board.photos.toSet().length != board.photos.length) {
    throw const FormatException('Invalid restored photo paths.');
  }
  for (final entry in board.layouts.entries) {
    if (!['portrait', 'landscape'].contains(entry.key) ||
        !layoutValid(entry.value)) {
      throw const FormatException('Invalid backup layout.');
    }
  }
  return board;
}
