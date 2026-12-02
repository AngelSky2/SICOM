import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../tts/domain/usecases/tts_usecases.dart';
import '../../domain/entities/sign_entry.dart';

Future<void> showSignDetailSheet(BuildContext context, SignEntry sign) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _SignDetailSheet(sign: sign),
  );
}

class _SignDetailSheet extends StatefulWidget {
  const _SignDetailSheet({required this.sign});
  final SignEntry sign;

  @override
  State<_SignDetailSheet> createState() => _SignDetailSheetState();
}

class _SignDetailSheetState extends State<_SignDetailSheet> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.sign.videoAsset)
      ..setLooping(true)
      ..initialize().then((_) {
        if (mounted) {
          setState(() => _isInitialized = true);
          _controller.play();
        }
      }).catchError((_) {
        if (mounted) {
          setState(() => _hasError = true);
        }
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sign = widget.sign;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: AppColors.brandGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.sign_language_rounded, size: 38, color: Colors.white),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sign.title, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Chip(
                        label: Text(sign.category),
                        visualDensity: VisualDensity.compact,
                        side: BorderSide.none,
                        backgroundColor: AppColors.surfaceLight,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Escuchar',
                  onPressed: () => sl<SpeakTextUseCase>()(sign.title),
                  icon: const Icon(Icons.volume_up_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(sign.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
            Text('Cómo hacerla', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            for (var i = 0; i < sign.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppColors.primary,
                      child: Text('${i + 1}', style: const TextStyle(fontSize: 12, color: Colors.white)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(sign.steps[i], style: theme.textTheme.bodyLarge)),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Container(
                height: 200,
                width: double.infinity,
                color: AppColors.surfaceLight,
                child: _hasError
                    ? Center(
                        child: Text(
                          'No se pudo cargar ${sign.videoAsset}',
                          style: theme.textTheme.bodyMedium,
                        ),
                      )
                    : _isInitialized
                        ? GestureDetector(
                            onTap: () {
                              setState(() {
                                _controller.value.isPlaying
                                    ? _controller.pause()
                                    : _controller.play();
                              });
                            },
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: SizedBox(
                                width: _controller.value.size.width,
                                height: _controller.value.size.height,
                                child: VideoPlayer(_controller),
                              ),
                            ),
                          )
                        : const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
