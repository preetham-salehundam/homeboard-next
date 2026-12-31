import 'dart:math' as math;
import 'dart:ui';
import 'domain.dart';

Rect strokeBounds(InkStroke stroke) {
  if (stroke.points.isEmpty) return Rect.zero;
  double l = stroke.points.first.x, r = l, t = stroke.points.first.y, b = t;
  for (final p in stroke.points) {
    l = math.min(l, p.x);
    r = math.max(r, p.x);
    t = math.min(t, p.y);
    b = math.max(b, p.y);
  }
  return Rect.fromLTRB(l, t, r, b);
}

/// Geometry proposes passages; users can split/combine incorrect boundaries.
List<List<InkStroke>> groupInk(List<InkStroke> strokes) {
  if (strokes.length > 2000) {
    throw StateError('Select a smaller area to review. All ink is kept.');
  }
  final values = strokes.where((s) => s.points.isNotEmpty).toList()
    ..sort((a, b) => strokeBounds(a).left.compareTo(strokeBounds(b).left));
  final boxes = values.map(strokeBounds).toList();
  final heights = boxes.map((b) => b.height).where((h) => h > 8).toList()
    ..sort();
  final h = heights.isEmpty
      ? 32.0
      : heights[heights.length ~/ 2].clamp(20.0, 120.0);
  final parents = List.generate(values.length, (i) => i);
  int root(int i) {
    while (parents[i] != i) {
      parents[i] = parents[parents[i]];
      i = parents[i];
    }
    return i;
  }

  final maxGap = math.max(70.0, h * 2.4);
  for (int i = 0; i < values.length; i++) {
    for (int j = i + 1; j < values.length; j++) {
      final a = boxes[i], b = boxes[j];
      if (b.left - a.right > maxGap) break;
      final overlap = math.min(a.bottom, b.bottom) - math.max(a.top, b.top);
      final smallHeight = math.max(1.0, math.min(a.height, b.height));
      final sameLine =
          overlap / smallHeight > .3 ||
          (a.center.dy - b.center.dy).abs() < h * .55;
      final dotOrCross =
          overlap > -h * .35 && a.inflate(h * .2).overlaps(b.inflate(h * .2));
      if (sameLine || dotOrCross) parents[root(j)] = root(i);
    }
  }
  final groups = <int, List<InkStroke>>{};
  for (int i = 0; i < values.length; i++) {
    groups.putIfAbsent(root(i), () => []).add(values[i]);
  }
  Rect bounds(List<InkStroke> s) =>
      s.map(strokeBounds).reduce((a, b) => a.expandToInclude(b));
  final result = groups.values.toList();
  result.sort((a, b) {
    final x = bounds(a), y = bounds(b);
    return (x.top - y.top).abs() > h * .6
        ? x.top.compareTo(y.top)
        : x.left.compareTo(y.left);
  });
  // Preserve original stroke timestamps/order within each recognized passage.
  for (final group in result) {
    group.sort((a, b) => a.points.first.t.compareTo(b.points.first.t));
  }
  return result;
}

const groceryWords = {
  'milk',
  'eggs',
  'bread',
  'apples',
  'bananas',
  'coffee',
  'rice',
  'pasta',
  'tomatoes',
  'potatoes',
  'cheese',
  'carrots',
  'avocados',
  'lentils',
  'butter',
  'yogurt',
  'onions',
  'oranges',
  'tea',
  'salt',
  'sugar',
  'flour',
  'beer',
  'drinks',
  'chips',
  'crisps',
  'snacks',
  'soda',
  'juice',
  'wine',
  'water',
};

/// Small deterministic fallback, not an offline LLM. Cloud suggestions are separate.
InkReviewEntry localInkDraft(
  String raw,
  List<String> source,
  DateTime now, {
  String? id,
  List<String> candidates = const [],
}) {
  final original = raw.trim();
  var title = original;
  final lower = original.toLowerCase();
  int? start, end;
  final spans = <(int, int)>[];
  final times =
      RegExp(
            r'(\d{1,2})(?::([0-5]\d))?\s*([ap])\.?m\.?\b',
            caseSensitive: false,
          )
          .allMatches(original)
          .where(
            (m) =>
                m.start == 0 || !RegExp(r'\d').hasMatch(original[m.start - 1]),
          )
          .toList();
  final minutes = <int>[];
  for (final m in times) {
    final hour = int.parse(m[1]!);
    if (hour < 1 || hour > 12) continue;
    minutes.add(
      (hour % 12 + (m[3]!.toLowerCase() == 'p' ? 12 : 0)) * 60 +
          int.parse(m[2] ?? '0'),
    );
    spans.add((m.start, m.end));
  }
  if (minutes.isEmpty) {
    final m = RegExp(r'\b([01]?\d|2[0-3]):([0-5]\d)\b').firstMatch(original);
    if (m != null && (int.parse(m[1]!) > 12 || m[1]!.startsWith('0'))) {
      minutes.add(int.parse(m[1]!) * 60 + int.parse(m[2]!));
      spans.add((m.start, m.end));
    }
  }
  if (minutes.length <= 2) {
    start = minutes.firstOrNull;
    end = minutes.length == 2 ? minutes[1] : null;
  }
  DateTime? date;
  final allDayMatch = RegExp(
    r'\ball[ -]day\b',
    caseSensitive: false,
  ).firstMatch(original);
  final relative = RegExp(
    r'\b(today|tomorrow|tonight)\b',
    caseSensitive: false,
  ).firstMatch(original);
  if (relative != null) {
    date = DateTime(
      now.year,
      now.month,
      now.day + (relative[1]!.toLowerCase() == 'tomorrow' ? 1 : 0),
    );
    spans.add((relative.start, relative.end));
  }
  final iso = RegExp(r'\b20\d\d-\d{2}-\d{2}\b').firstMatch(original);
  if (iso != null) {
    final d = DateTime.tryParse(iso[0]!);
    if (d != null && dayKey(d) == iso[0]) {
      date = d;
      spans.add((iso.start, iso.end));
    }
  }
  final weekday = RegExp(
    r'\b(monday|tuesday|wednesday|thursday|friday|saturday|sunday)\b',
    caseSensitive: false,
  ).firstMatch(original);
  if (date == null &&
      weekday != null &&
      !RegExp(
        r'\bnext\s+',
        caseSensitive: false,
      ).hasMatch(original.substring(0, weekday.start))) {
    final target =
        weekdays.indexWhere(
          (w) => w.toLowerCase() == weekday[0]!.toLowerCase(),
        ) +
        1;
    date = DateTime(
      now.year,
      now.month,
      now.day + (target - now.weekday + 7) % 7,
    );
    spans.add((weekday.start, weekday.end));
  }
  if (allDayMatch != null) spans.add((allDayMatch.start, allDayMatch.end));
  spans.sort((a, b) => b.$1.compareTo(a.$1));
  for (final span in spans) {
    title = title.replaceRange(span.$1, span.$2, ' ');
  }
  title = title
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(
        RegExp(
          r'^(at|on|from)\s+|\s+(at|on|from|to|until)$',
          caseSensitive: false,
        ),
        '',
      )
      .trim()
      .replaceAll(RegExp(r'^[\s,\-–]+|[\s,\-–]+$'), '');
  var kind = 'note';
  final explicitGroceries = RegExp(
    r'^(groceries|grocery list|shopping list)\s*:?\s*',
    caseSensitive: false,
  );
  var groceryText = original.replaceFirst(explicitGroceries, '');
  var groceries = groceryText
      .split(RegExp(r'[,;\n]'))
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .toList();
  if (groceries.length == 1 &&
      ![
        'oat milk',
        'greek yogurt',
        'olive oil',
        'peanut butter',
        'soft drinks',
        'potato chips',
        'sparkling water',
        'orange juice',
      ].contains(groceryText.toLowerCase())) {
    final words = groceryText.toLowerCase().split(RegExp(r'\s+'));
    if (words.length > 1 && words.every(groceryWords.contains)) {
      groceries = groceryText.split(RegExp(r'\s+'));
    }
  }
  if (original.isEmpty) {
    kind = 'unknown';
  } else if (RegExp(r'\b(every|weekly|daily|recurring)\b').hasMatch(lower) ||
      minutes.length > 2) {
    kind = 'unknown';
    title = original;
    date = null;
    start = null;
    end = null;
  } else if (start != null || date != null || allDayMatch != null) {
    kind = 'event';
  } else if (explicitGroceries.hasMatch(original) ||
      (groceries.isNotEmpty &&
          groceries.every(
            (g) =>
                groceryWords.contains(g.toLowerCase()) ||
                [
                  'oat milk',
                  'greek yogurt',
                  'olive oil',
                  'peanut butter',
                  'soft drinks',
                  'potato chips',
                  'sparkling water',
                  'orange juice',
                ].contains(g.toLowerCase()),
          ))) {
    kind = 'grocery';
    title = groceryText;
  } else if (RegExp(
    r'^(call|book|water|return|check|order|plan|take|fold|renew|schedule|pay|organize|pick up|clean|mow|send|measure|sort|replace|review|charge|prepare|buy)\b',
  ).hasMatch(lower)) {
    kind = 'task';
    title = original;
  }
  if (kind != 'event' && kind != 'grocery') title = original;
  return InkReviewEntry(
    id: id ?? newId(),
    rawText: original,
    strokeIds: source,
    kind: kind,
    title: title,
    candidates: candidates,
    date: date == null ? null : dayKey(date),
    start: start,
    end: end,
    allDay: allDayMatch != null,
    groceries: groceries,
  );
}

/// Strict typed boundary: source references come from our request, IDs from our app.
List<InkReviewEntry> readCloudDrafts(
  Map<String, dynamic> response,
  List<InkReviewEntry> source, {
  DateTime? schedulingNow,
  bool selectByDefault = false,
}) {
  if (response.length != 1 || !response.containsKey('items')) {
    throw const FormatException('Unexpected AI response fields.');
  }
  final items = response['items'];
  if (items is! List || items.isEmpty || items.length > 64) {
    throw const FormatException('Invalid AI item list.');
  }
  final result = <InkReviewEntry>[];
  final represented = <int>{};
  for (final value in items) {
    if (value is! Map) throw const FormatException('Invalid AI item.');
    final j = Map<String, dynamic>.from(value);
    const keys = {
      'source_index',
      'kind',
      'title',
      'date',
      'start',
      'end',
      'all_day',
      'groceries',
    };
    if (j.length != keys.length || !keys.every(j.containsKey)) {
      throw const FormatException('Unexpected AI item fields.');
    }
    final index = j['source_index'];
    if (index is! int ||
        index < 0 ||
        index >= source.length ||
        j['title'] is! String ||
        (j['title'] as String).length > 2000 ||
        !['event', 'task', 'grocery', 'note', 'unknown'].contains(j['kind']) ||
        j['all_day'] is! bool ||
        j['groceries'] is! List ||
        !(j['groceries'] as List).every(
          (g) => g is String && g.length <= 300,
        ) ||
        (j['groceries'] as List).length > 100) {
      throw const FormatException('AI returned invalid fields.');
    }
    for (final key in ['start', 'end']) {
      if (j[key] != null && (j[key] is! int || j[key] < 0 || j[key] > 1440)) {
        throw const FormatException('AI returned an invalid time.');
      }
    }
    if (j['date'] != null) {
      if (j['date'] is! String) throw const FormatException('Invalid date.');
      final d = DateTime.tryParse(j['date']);
      if (d == null ||
          dayKey(d) != j['date'] ||
          d.year < 2000 ||
          d.year > 2100) {
        throw const FormatException('Invalid date.');
      }
    }
    final original = source[index];
    final text = original.rawText.toLowerCase();
    final explicitDate = RegExp(
      r'\b(today|tomorrow|tmrw|tomo|tonight|mon(?:day)?|tue(?:sday)?|wed(?:nesday)?|thu(?:rsday)?|fri(?:day)?|sat(?:urday)?|sun(?:day)?|next|weekend|jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\b|\d+[/-]\d+',
    ).hasMatch(text);
    final explicitTime = RegExp(
      r'\d\s*(?:[ap](?:\.?m\.?)?\b|:\d)|\b(one|two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|noon|midnight|morning|evening|o.clock)\b',
    ).hasMatch(text);
    final explicitEnd = RegExp(
      r'\b(to|until|for|hour|hours|minute|minutes|mins)\b|\d\s*[ap](?:m)?\s*[-–]',
    ).hasMatch(text);
    final scheduled =
        schedulingNow != null &&
        j['kind'] == 'event' &&
        j['all_day'] == false &&
        j['start'] is int;
    final defaultDateAllowed = scheduled && !explicitDate && explicitTime;
    final defaultEndAllowed = scheduled && !explicitEnd;
    if ((j['date'] != null && !explicitDate && !defaultDateAllowed) ||
        (j['start'] != null && !explicitTime) ||
        (j['end'] != null && !explicitEnd && !defaultEndAllowed) ||
        (j['all_day'] == true && !RegExp(r'\ball[ -]day\b').hasMatch(text))) {
      throw const FormatException(
        'AI filled an unstated field. Local drafts are kept for review.',
      );
    }
    if (defaultDateAllowed) {
      final now = schedulingNow;
      final expected = dayKey(
        DateTime(
          now.year,
          now.month,
          now.day + (j['start'] < now.hour * 60 + now.minute ? 1 : 0),
        ),
      );
      if (j['date'] != expected) {
        throw const FormatException(
          'The suggested default day is not the next occurrence of the written time.',
        );
      }
    }
    if (defaultEndAllowed) {
      final expected = j['start'] + 60;
      if ((expected <= 1440 && j['end'] != expected) ||
          (expected > 1440 && j['end'] != null)) {
        throw const FormatException(
          'The suggested default duration must be 60 minutes, within the same day.',
        );
      }
    }
    // An offset describes the local zone; it must never shift a literal time.
    // With several clauses, each proposed start must still occur in the source.
    final literalTimes = <int>{};
    for (final m in RegExp(
      r'\b(\d{1,2})(?::([0-5]\d))?\s*([ap])(?:\.?m\.?)?\b',
    ).allMatches(text)) {
      final hour = int.parse(m[1]!);
      if (hour >= 1 && hour <= 12) {
        literalTimes.add(
          (hour % 12 + (m[3] == 'p' ? 12 : 0)) * 60 + int.parse(m[2] ?? '0'),
        );
      }
    }
    for (final m in RegExp(
      r'\b([01]?\d|2[0-3]):([0-5]\d)\b(?!\s*[ap])',
    ).allMatches(text)) {
      final hour = int.parse(m[1]!);
      if (hour > 12 || m[1]!.startsWith('0')) {
        literalTimes.add(hour * 60 + int.parse(m[2]!));
      }
    }
    if (j['start'] != null &&
        literalTimes.isNotEmpty &&
        !literalTimes.contains(j['start'])) {
      throw FormatException(
        'Passage ${index + 1}: The suggested time does not match the recognized text. Correct the text or enter the time manually.',
      );
    }
    final durations = RegExp(
      r'\bfor\s+(\d+(?:\.\d+)?)\s*(hours?|hrs?|h|minutes?|mins?|m)\b',
    ).allMatches(text).toList();
    if (durations.length == 1 && j['start'] is int && j['end'] is int) {
      final d = durations.single;
      final minutes = double.parse(d[1]!) * (d[2]!.startsWith('h') ? 60 : 1);
      if ((minutes - (j['end'] - j['start'])).abs() > 0.000001) {
        throw FormatException(
          'Passage ${index + 1}: The suggested end time does not match the stated duration. Correct the text or enter the duration manually.',
        );
      }
    }
    represented.add(index);
    result.add(
      InkReviewEntry(
        id: newId(),
        rawText: original.rawText,
        strokeIds: original.strokeIds,
        candidates: original.candidates,
        checked: selectByDefault,
        kind: j['kind'],
        title: j['title'],
        date: j['date'],
        start: j['start'],
        end: j['end'],
        allDay: j['all_day'],
        groceries: List<String>.from(j['groceries']),
      ),
    );
  }
  if (represented.length != source.length) {
    throw const FormatException(
      'AI omitted a passage. Your local drafts are kept.',
    );
  }
  return result;
}
