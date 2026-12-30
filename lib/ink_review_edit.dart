import 'package:flutter/material.dart';
import 'domain.dart';
import 'ink_review.dart';
import 'ai_setup.dart';

Future<InkReviewEntry?> editInkEntry(
  BuildContext context,
  InkReviewEntry entry,
) async {
  final raw = TextEditingController(text: entry.rawText);
  final title = TextEditingController(text: entry.title);
  final groceries = TextEditingController(text: entry.groceries.join('\n'));
  var kind = entry.kind;
  DateTime? date = entry.date == null ? null : DateTime.tryParse(entry.date!);
  int? start = entry.start, end = entry.end;
  var allDay = entry.allDay;
  bool processing = false;
  String? message;
  final result = await showDialog<InkReviewEntry>(
    context: context,
    builder: (dialog) => StatefulBuilder(
      builder: (dialog, update) {
        void apply(InkReviewEntry e) {
          kind = e.kind;
          title.text = e.title;
          date = e.date == null ? null : DateTime.tryParse(e.date!);
          start = e.start;
          end = e.end;
          allDay = e.allDay;
          groceries.text = e.groceries.join('\n');
        }

        return PopScope(
          canPop: !processing,
          child: AlertDialog(
            insetPadding: const EdgeInsets.all(20),
            title: const Text('Review passage'),
            content: SizedBox(
              width: 720,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: raw,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 4000,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      decoration: const InputDecoration(
                        labelText: 'Recognized text',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (entry.candidates.length > 1)
                      ExpansionTile(
                        title: const Text('Other readings'),
                        children: entry.candidates
                            .map(
                              (v) => ListTile(
                                title: Text(v),
                                onTap: processing
                                    ? null
                                    : () => update(() => raw.text = v),
                              ),
                            )
                            .toList(),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: processing
                            ? null
                            : () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                update(() => processing = true);
                                try {
                                  var draft = localInkDraft(
                                    raw.text,
                                    entry.strokeIds,
                                    DateTime.now(),
                                    id: entry.id,
                                  );
                                  final config = await aiStatus();
                                  if (!dialog.mounted) return;
                                  if (config['enabled'] == true &&
                                      config['configured'] == true) {
                                    final response = await reviewWithSuperVl(
                                      dialog,
                                      [raw.text],
                                      DateTime.now(),
                                    );
                                    if (response == null) return;
                                    final values = readCloudDrafts(response, [
                                      draft,
                                    ]);
                                    if (values.length != 1) {
                                      throw const FormatException(
                                        'Multiple thoughts: use Split in the review list.',
                                      );
                                    }
                                    draft = values.single;
                                  }
                                  if (dialog.mounted) {
                                    update(() {
                                      apply(draft);
                                      message =
                                          'Fields extracted. Check each value before using it.';
                                    });
                                  }
                                } catch (e) {
                                  if (dialog.mounted) {
                                    update(
                                      () => message = e is FormatException
                                          ? e.message
                                          : aiMessage(e),
                                    );
                                  }
                                } finally {
                                  if (dialog.mounted) {
                                    update(() => processing = false);
                                  }
                                }
                              },
                        icon: const Icon(Icons.auto_fix_high_outlined),
                        label: const Text('Extract fields'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      key: ValueKey(kind),
                      initialValue: kind,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Convert to',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'unknown',
                          child: Text('Choose a type'),
                        ),
                        DropdownMenuItem(
                          value: 'event',
                          child: Text('Appointment'),
                        ),
                        DropdownMenuItem(
                          value: 'grocery',
                          child: Text('Groceries'),
                        ),
                        DropdownMenuItem(value: 'task', child: Text('Task')),
                        DropdownMenuItem(value: 'note', child: Text('Note')),
                      ],
                      onChanged: processing
                          ? null
                          : (v) => update(() => kind = v!),
                    ),
                    const SizedBox(height: 16),
                    if (kind == 'grocery')
                      TextField(
                        controller: groceries,
                        minLines: 3,
                        maxLines: 8,
                        maxLength: 4000,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        decoration: const InputDecoration(
                          labelText: 'One grocery item per line',
                          helperText: 'Review the boundaries before saving.',
                          border: OutlineInputBorder(),
                        ),
                      )
                    else
                      TextField(
                        controller: title,
                        minLines: 1,
                        maxLines: 3,
                        maxLength: kind == 'event' ? 300 : 2000,
                        style: const TextStyle(fontSize: 22),
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) =>
                            FocusManager.instance.primaryFocus?.unfocus(),
                        decoration: InputDecoration(
                          labelText: kind == 'note' ? 'Note' : 'Title',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    if (kind == 'event') ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: processing
                            ? null
                            : () async {
                                FocusManager.instance.primaryFocus?.unfocus();
                                final picked = await showDatePicker(
                                  context: dialog,
                                  initialDate: date ?? DateTime.now(),
                                  firstDate: DateTime(2000),
                                  lastDate: DateTime(2100, 12, 31),
                                );
                                if (picked != null && dialog.mounted) {
                                  update(() => date = picked);
                                }
                              },
                        icon: const Icon(Icons.calendar_today_outlined),
                        label: Text(
                          date == null ? 'Choose day' : dayLabel(date!),
                        ),
                      ),
                      Wrap(
                        spacing: 12,
                        children: [
                          TextButton(
                            onPressed: () =>
                                update(() => date = midnight(DateTime.now())),
                            child: const Text('Today'),
                          ),
                          TextButton(
                            onPressed: () => update(
                              () => date = DateTime(
                                DateTime.now().year,
                                DateTime.now().month,
                                DateTime.now().day + 1,
                              ),
                            ),
                            child: const Text('Tomorrow'),
                          ),
                        ],
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('All day'),
                        value: allDay,
                        onChanged: processing
                            ? null
                            : (v) => update(() => allDay = v),
                      ),
                      if (!allDay)
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: processing
                                  ? null
                                  : () async {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      final t = await showTimePicker(
                                        context: dialog,
                                        initialTime: TimeOfDay(
                                          hour: (start ?? 540) ~/ 60,
                                          minute: (start ?? 540) % 60,
                                        ),
                                      );
                                      if (t != null && dialog.mounted) {
                                        update(
                                          () => start = t.hour * 60 + t.minute,
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.schedule),
                              label: Text(
                                start == null
                                    ? 'Choose start time'
                                    : minuteLabel(start),
                              ),
                            ),
                            OutlinedButton.icon(
                              onPressed: processing
                                  ? null
                                  : () async {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      final value =
                                          (end ?? (start ?? 540) + 60) % 1440;
                                      final t = await showTimePicker(
                                        context: dialog,
                                        initialTime: TimeOfDay(
                                          hour: value ~/ 60,
                                          minute: value % 60,
                                        ),
                                      );
                                      if (t != null && dialog.mounted) {
                                        update(
                                          () => end = t.hour * 60 + t.minute,
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.schedule),
                              label: Text(
                                end == null
                                    ? 'Choose end time'
                                    : end == 1440
                                    ? 'End of day'
                                    : minuteLabel(end),
                              ),
                            ),
                            PopupMenuButton<int>(
                              tooltip: 'Choose duration',
                              enabled: !processing && start != null,
                              itemBuilder: (_) => [
                                for (final n in [15, 30, 45, 60, 90, 120])
                                  PopupMenuItem(
                                    value: n,
                                    child: Text('$n minutes'),
                                  ),
                              ],
                              onSelected: (n) => update(() {
                                if (start! + n > 1440) {
                                  message =
                                      'End time must stay within this day.';
                                } else {
                                  end = start! + n;
                                  message = null;
                                }
                              }),
                              child: const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('Choose duration ▾'),
                              ),
                            ),
                          ],
                        ),
                    ],
                    if (processing) const LinearProgressIndicator(),
                    if (message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(message!),
                      ),
                    const SizedBox(height: 12),
                    const Text(
                      'These changes update the review draft. Nothing is added until Save selected.',
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: processing ? null : () => Navigator.pop(dialog),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: processing
                    ? null
                    : () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        final items = groceries.text
                            .split('\n')
                            .map((s) => s.trim())
                            .where((s) => s.isNotEmpty)
                            .toList();
                        Navigator.pop(
                          dialog,
                          entry.copy(
                            rawText: raw.text.trim(),
                            kind: kind,
                            title: kind == 'grocery'
                                ? items.join(', ')
                                : title.text.trim(),
                            date: date == null ? null : dayKey(date!),
                            clearDate: date == null,
                            start: start,
                            clearStart: start == null,
                            end: end,
                            clearEnd: end == null,
                            allDay: allDay,
                            groceries: items,
                            itemsReviewed: kind == 'grocery',
                          ),
                        );
                      },
                child: const Text('Use changes'),
              ),
            ],
          ),
        );
      },
    ),
  );
  await Future<void>.delayed(const Duration(milliseconds: 250));
  raw.dispose();
  title.dispose();
  groceries.dispose();
  return result;
}
