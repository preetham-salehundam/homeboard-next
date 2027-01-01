import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'domain.dart';
import 'ink_review.dart';

/// Keep at least half-scale strokes in a single cloud image. Long pads remain
/// editable; users can select smaller regions rather than silently losing detail.
bool inkImageNeedsSelection(List<InkStroke> strokes) {
  if (strokes.isEmpty || strokes.any((s) => s.points.isEmpty)) return false;
  final box = strokes
      .map(strokeBounds)
      .reduce((a, b) => a.expandToInclude(b))
      .inflate(20);
  return math.max(box.width, box.height) > 3072;
}

/// Render only original strokes, never a screen capture or UI/private chrome.
Future<Uint8List> renderInkImage(List<InkStroke> strokes) async {
  if (strokes.isEmpty ||
      strokes.length > 2000 ||
      strokes.any(
        (s) =>
            s.points.isEmpty ||
            s.points.any((p) => !p.x.isFinite || !p.y.isFinite),
      )) {
    throw const FormatException('Select a smaller readable handwriting area.');
  }
  if (inkImageNeedsSelection(strokes)) {
    throw const FormatException(
      'This page is too long for one readable image. Use Select to read a smaller section. Your ink is kept.',
    );
  }
  final box = strokes
      .map(strokeBounds)
      .reduce((a, b) => a.expandToInclude(b))
      .inflate(20);
  final scale = math.min(2.0, 1536 / math.max(box.width, box.height));
  final width = math.max(1, (box.width * scale).ceil()).clamp(1, 1536).toInt();
  final height = math
      .max(1, (box.height * scale).ceil())
      .clamp(1, 1536)
      .toInt();
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);
  canvas.scale(scale);
  canvas.translate(-box.left, -box.top);
  final paint = ui.Paint()
    ..color = const ui.Color(0xFF101820)
    ..strokeWidth = 3
    ..strokeCap = ui.StrokeCap.round
    ..strokeJoin = ui.StrokeJoin.round
    ..style = ui.PaintingStyle.stroke;
  for (final stroke in strokes) {
    final first = stroke.points.first;
    if (stroke.points.length == 1) {
      canvas.drawCircle(
        ui.Offset(first.x, first.y),
        1.5,
        ui.Paint()..color = const ui.Color(0xFF101820),
      );
    } else {
      final path = ui.Path()..moveTo(first.x, first.y);
      for (final p in stroke.points.skip(1)) {
        path.lineTo(p.x, p.y);
      }
      canvas.drawPath(path, paint);
    }
  }
  final picture = recorder.endRecording();
  final image = await picture.toImage(width, height);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null || data.lengthInBytes > 3145728) {
      throw const FormatException('Choose a smaller handwriting region.');
    }
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
    picture.dispose();
  }
}

/// Strict envelope + source coverage; all times remain exactly model generated.
List<InkReviewEntry> readKimiImageDrafts(
  Map<String, dynamic> response,
  List<InkStroke> ink,
  DateTime now,
) {
  if (response.length != 2 ||
      !response.containsKey('passages') ||
      !response.containsKey('items') ||
      ink.isEmpty) {
    throw const FormatException(
      'Invalid image review response. Your ink and drafts are kept.',
    );
  }
  final passages = response['passages'];
  if (passages is! List || passages.isEmpty || passages.length > 32) {
    throw const FormatException('Invalid image passages.');
  }
  final ids = ink.map((s) => s.id).toList();
  if (ids.toSet().length != ids.length || ids.length > 2000) {
    throw const FormatException('Invalid source handwriting.');
  }
  final sources = <InkReviewEntry>[];
  int total = 0;
  for (int i = 0; i < passages.length; i++) {
    final p = passages[i];
    if (p is! Map ||
        p.length != 2 ||
        p['source_index'] is! int ||
        p['source_index'] != i ||
        p['text'] is! String ||
        (p['text'] as String).trim().isEmpty ||
        (p['text'] as String).length > 4000) {
      throw const FormatException(
        'Kimi returned invalid passage indexes or text.',
      );
    }
    final text = p['text'] as String;
    total += text.length;
    // Source identity is local. All rows retain the exact submitted batch ink.
    sources.add(InkReviewEntry(id: newId(), rawText: text, strokeIds: ids));
  }
  if (total > 8000) {
    throw const FormatException('Image review text is too large.');
  }
  final values = readCloudDrafts(
    {'items': response['items']},
    sources,
    schedulingNow: now,
    selectByDefault: true,
  );
  for (final e in values) {
    if ((e.kind == 'grocery' &&
            (e.groceries.isEmpty ||
                e.groceries.any((g) => g.trim().isEmpty))) ||
        (e.kind != 'grocery' && e.groceries.isNotEmpty)) {
      throw const FormatException('Kimi returned invalid grocery fields.');
    }
    if (e.kind != 'event' &&
        (e.date != null || e.start != null || e.end != null || e.allDay)) {
      throw const FormatException(
        'A non-appointment contains unsupported date/time fields.',
      );
    }
    if (e.allDay && (e.start != null || e.end != null)) {
      throw const FormatException(
        'All-day appointments cannot contain clock times.',
      );
    }
    if (e.start != null &&
        e.end != null &&
        (e.end! <= e.start! || e.start! >= 1440)) {
      throw const FormatException('Kimi returned an invalid time interval.');
    }
    final text = e.rawText.toLowerCase();
    final expectedDay = RegExp(r'\b(tomorrow|tmrw|tomo)\b').hasMatch(text)
        ? dayKey(DateTime(now.year, now.month, now.day + 1))
        : RegExp(r'\b(today|tonight)\b').hasMatch(text)
        ? dayKey(now)
        : null;
    if (e.date != null && expectedDay != null && e.date != expectedDay) {
      throw const FormatException(
        'The suggested date conflicts with the handwriting.',
      );
    }
    // Reject, never repair, a model end time inconsistent with an explicit range.
    if (e.end != null &&
        !RegExp(r'\bfor\b').hasMatch(text) &&
        RegExp(r'[-–—]|\b(to|until)\b').hasMatch(text)) {
      final literal = <int>{};
      for (final m in RegExp(
        r'\b(\d{1,2})(?::([0-5]\d))?\s*([ap])(?:\.?m\.?)?\b',
      ).allMatches(text)) {
        final h = int.parse(m[1]!);
        if (h >= 1 && h <= 12) {
          literal.add(
            (h % 12 + (m[3] == 'p' ? 12 : 0)) * 60 + int.parse(m[2] ?? '0'),
          );
        }
      }
      if (literal.length >= 2 && !literal.contains(e.end)) {
        throw const FormatException(
          'The suggested end time conflicts with the handwriting.',
        );
      }
    }
  }
  return values;
}
