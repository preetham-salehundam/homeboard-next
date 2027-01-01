import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'domain.dart';

class PhotoWall extends StatefulWidget {
  final BoardService service;
  const PhotoWall({super.key, required this.service});
  @override
  State<PhotoWall> createState() => _PhotoWallState();
}

class _PhotoWallState extends State<PhotoWall> {
  DateTime now = DateTime.now();
  int index = 0;
  Timer? clock, slideshow, idle;
  bool controls = false;
  bool wakeOnly = false;
  bool holdingControls = false;
  int? scheduledInterval, scheduledCount;
  bool importing = false;
  String? error;
  @override
  void initState() {
    super.initState();
    clock = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() => now = DateTime.now());
    });
    syncSlideshow();
  }

  @override
  void didUpdateWidget(covariant PhotoWall oldWidget) {
    super.didUpdateWidget(oldWidget);
    syncSlideshow();
  }

  void syncSlideshow({bool force = false}) {
    final seconds = widget.service.data.photoIntervalSeconds;
    final count = widget.service.data.photos.length;
    if (!force && seconds == scheduledInterval && count == scheduledCount) {
      return;
    }
    scheduledInterval = seconds;
    scheduledCount = count;
    slideshow?.cancel();
    if (seconds > 0 && count > 1) {
      slideshow = Timer.periodic(Duration(seconds: seconds), (_) {
        if (mounted) {
          setState(
            () => index = (index + 1) % widget.service.data.photos.length,
          );
        }
      });
    }
  }

  void reveal() {
    if (!mounted) return;
    setState(() => controls = true);
    idle?.cancel();
    if (!holdingControls) {
      idle = Timer(const Duration(seconds: 8), () {
        if (mounted) setState(() => controls = false);
      });
    }
  }

  void performControl(VoidCallback action) {
    if (wakeOnly) return;
    reveal();
    action();
  }

  void advance() {
    setState(() => index = (index + 1) % widget.service.data.photos.length);
    syncSlideshow(force: true);
  }

  Future<void> interval(int seconds) async {
    try {
      await widget.service.settings(photoIntervalSeconds: seconds);
      if (mounted) setState(() => error = null);
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Could not save photo settings. Your previous setting is kept.',
        );
      }
    } finally {
      holdingControls = false;
      reveal();
    }
  }

  @override
  void dispose() {
    clock?.cancel();
    slideshow?.cancel();
    idle?.cancel();
    super.dispose();
  }

  Future<void> importPhotos() async {
    if (importing) return;
    holdingControls = true;
    idle?.cancel();
    reveal();
    setState(() => importing = true);
    try {
      final paths = await AndroidBoardRepository.channel
          .invokeListMethod<String>('photos');
      if (paths != null && paths.isNotEmpty) {
        await widget.service.settings(
          photos: [...widget.service.data.photos, ...paths],
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => error =
              'Could not import these photos. Choose up to 30 images, each under 30 MB.',
        );
      }
    } finally {
      holdingControls = false;
      if (mounted) {
        setState(() => importing = false);
        reveal();
      }
    }
  }

  Future<void> leave() async {
    holdingControls = true;
    idle?.cancel();
    reveal();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Return to your board?'),
        content: const Text(
          'Your appointments, lists and notes will become visible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Stay in Photo Wall'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Show board'),
          ),
        ],
      ),
    );
    holdingControls = false;
    reveal();
    if (result == true) {
      try {
        await widget.service.settings(photoWall: false);
      } catch (_) {
        if (mounted) {
          setState(
            () => error =
                'Could not save this change. Photo Wall remains active.',
          );
        }
      }
    }
  }

  ButtonStyle get photoButtonStyle => FilledButton.styleFrom(
    backgroundColor: const Color(0xFF10242E),
    foregroundColor: const Color(0xFFF2F0E8),
    minimumSize: const Size(48, 50),
  );

  @override
  Widget build(BuildContext context) {
    final photos = widget.service.data.photos;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xFF081820),
        body: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (_) {
            wakeOnly = !controls;
            reveal();
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (photos.isNotEmpty)
                Image.file(
                  key: ValueKey('photo-$index'),
                  File(photos[index % photos.length]),
                  fit: widget.service.data.photoFit == 'fill'
                      ? BoxFit.cover
                      : BoxFit.contain,
                  cacheWidth: 1920,

                  errorBuilder: (_, _, _) => const Center(
                    child: Text(
                      'This photo could not be opened. Add another photo.',
                    ),
                  ),
                ),
              if (photos.isEmpty)
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_library_outlined,
                        size: 70,
                        color: Color(0xFF8AD5BF),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Your photos belong here',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Choose photos from this display to start your Photo Wall.',
                        style: TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: importing ? null : importPhotos,
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: Text(importing ? 'Importing…' : 'Add photos'),
                      ),
                    ],
                  ),
                ),
              Positioned(
                left: 32,
                bottom: 32,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10242E),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          clockLabel(now),
                          style: const TextStyle(
                            fontSize: 50,
                            color: Color(0xFFF2F0E8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          dayLabel(now),
                          style: const TextStyle(
                            fontSize: 21,
                            color: Color(0xFFF2F0E8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 24,
                left: 24,
                right: 24,
                child: AnimatedOpacity(
                  key: const ValueKey('photo-controls'),
                  opacity: controls ? 1 : .32,
                  duration: const Duration(milliseconds: 180),
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        style: photoButtonStyle,
                        onPressed: importing
                            ? null
                            : () => performControl(importPhotos),
                        icon: const Icon(Icons.add_photo_alternate_outlined),
                        label: const Text('Add photos'),
                      ),
                      if (photos.length > 1)
                        FilledButton(
                          style: photoButtonStyle,
                          onPressed: () => performControl(advance),
                          child: const Text('Next photo'),
                        ),
                      PopupMenuButton<String>(
                        tooltip: 'Photo fitting',
                        enabled: controls && !importing && !widget.service.busy,
                        onOpened: () {
                          holdingControls = true;
                          idle?.cancel();
                          reveal();
                        },
                        onCanceled: () {
                          holdingControls = false;
                          reveal();
                        },
                        onSelected: (value) async {
                          try {
                            await widget.service.settings(photoFit: value);
                            if (mounted) setState(() => error = null);
                          } catch (_) {
                            if (mounted) {
                              setState(
                                () => error = 'Could not save photo fitting.',
                              );
                            }
                          } finally {
                            holdingControls = false;
                            reveal();
                          }
                        },
                        itemBuilder: (_) => [
                          for (final option in const [
                            ('fit', 'Fit · show entire photo'),
                            ('fill', 'Fill · crop edges'),
                          ])
                            CheckedPopupMenuItem<String>(
                              value: option.$1,
                              checked:
                                  widget.service.data.photoFit == option.$1,
                              child: Text(option.$2),
                            ),
                        ],
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 50),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10242E),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.fit_screen_outlined,
                                color: Color(0xFFF2F0E8),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.service.data.photoFit == 'fill'
                                    ? 'Fill screen'
                                    : 'Fit photo',
                                style: const TextStyle(
                                  color: Color(0xFFF2F0E8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<int>(
                        tooltip: 'Auto-rotate photos',
                        enabled: controls && !importing && !widget.service.busy,
                        onOpened: () {
                          holdingControls = true;
                          idle?.cancel();
                          reveal();
                        },
                        onCanceled: () {
                          holdingControls = false;
                          reveal();
                        },
                        onSelected: interval,
                        itemBuilder: (_) => [
                          for (final option in const [
                            (0, 'Off'),
                            (10, 'Every 10 seconds'),
                            (30, 'Every 30 seconds'),
                            (60, 'Every minute'),
                            (300, 'Every 5 minutes'),
                          ])
                            CheckedPopupMenuItem<int>(
                              value: option.$1,
                              checked:
                                  widget.service.data.photoIntervalSeconds ==
                                  option.$1,
                              child: Text(option.$2),
                            ),
                        ],
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 50),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10242E),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.service.data.photoIntervalSeconds == 0
                                    ? Icons.pause_circle_outline
                                    : Icons.slideshow_outlined,
                                color: const Color(0xFFF2F0E8),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                widget.service.data.photoIntervalSeconds == 0
                                    ? 'Auto-rotate: Off'
                                    : 'Auto-rotate: ${widget.service.data.photoIntervalSeconds} sec',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFFF2F0E8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      FilledButton.icon(
                        style: photoButtonStyle,
                        onPressed: () => performControl(leave),
                        icon: const Icon(Icons.lock_open_outlined),
                        label: const Text('Return to board'),
                      ),
                    ],
                  ),
                ),
              ),
              if (error != null)
                Positioned(
                  left: 24,
                  right: 24,
                  top: 100,
                  child: Container(
                    color: const Color(0xFF10242E),
                    padding: const EdgeInsets.all(16),
                    child: Text(error!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
