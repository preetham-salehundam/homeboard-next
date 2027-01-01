import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'domain.dart';

// Fixed destinations only. The native bridge independently validates the ID;
// widgets never provide arbitrary URLs or Android intents.
const videoShortcuts = [
  ('youtube', 'YouTube', 'youtube.com'),
  ('youtube_tv', 'YouTube TV', 'tv.youtube.com'),
];

Future<void> showMediaShortcuts(BuildContext context) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final selected = await showDialog<String>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Media'),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Open in Firefox. Sign-in and playback stay in the browser.',
            ),
            const SizedBox(height: 20),
            for (final shortcut in videoShortcuts)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 80),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 12,
                    ),
                  ),
                  onPressed: () => Navigator.pop(dialog, shortcut.$1),
                  child: Row(
                    children: [
                      Icon(
                        shortcut.$1 == 'youtube'
                            ? Icons.smart_display_outlined
                            : Icons.live_tv_outlined,
                        size: 28,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shortcut.$2,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              shortcut.$3,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.open_in_new, size: 22),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog),
          child: const Text('Cancel'),
        ),
      ],
    ),
  );
  if (selected == null || !context.mounted) return;
  final title = videoShortcuts.firstWhere((s) => s.$1 == selected).$2;
  try {
    await AndroidBoardRepository.channel.invokeMethod<void>('openMedia', {
      'service': selected,
    });
  } catch (error) {
    if (!context.mounted) return;
    final message = error is PlatformException
        ? error.message ?? 'Firefox could not open this shortcut.'
        : 'The media launcher is unavailable. Your board is unchanged.';
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Could not open $title'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
