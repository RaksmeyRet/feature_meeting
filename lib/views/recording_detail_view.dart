import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/recordings_controller.dart';
import '../models/recording_model.dart';
import '../theme/app_colors.dart';

class RecordingDetailView extends StatefulWidget {
  const RecordingDetailView({super.key, required this.recording});

  final RecordingModel recording;

  @override
  State<RecordingDetailView> createState() => _RecordingDetailViewState();
}

class _RecordingDetailViewState extends State<RecordingDetailView> {
  int _selectedTab = 0;
  late String _title;
  late final TextEditingController _titleController;
  bool _isEditingTitle = false;

  @override
  void initState() {
    super.initState();
    _title = widget.recording.title;
    _titleController = TextEditingController(text: _title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recording = widget.recording;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: Get.back,
                  icon: const Icon(Icons.arrow_back_ios_new, size: 22),
                  color: AppColors.textPrimary,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 48,
                  ),
                ),
                const Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'ការសង្ខេបសំឡេង',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                _HeaderAction(
                  icon: Icons.edit_outlined,
                  onPressed: _toggleTitleEdit,
                ),
                const SizedBox(width: 8),
                _HeaderAction(
                  icon: Icons.ios_share_rounded,
                  onPressed: () => _showUnavailable('Share'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isEditingTitle)
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _titleController,
                      autofocus: true,
                      maxLength: 60,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _saveTitle(),
                      decoration: InputDecoration(
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: Color(0xFFBFC6D5),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: AppColors.navy,
                            width: 1.5,
                          ),
                        ),
                      ),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _saveTitle,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('រក្សាទុក'),
                    ),
                  ),
                ],
              )
            else
              Text(
                _title,
                style: const TextStyle(
                  fontSize: 30,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            const SizedBox(height: 6),
            Text(
              recording.subtitle,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            _PlaybackCard(
              duration: recording.duration,
              audioPath: recording.audioPath,
            ),
            const SizedBox(height: 18),
            _DetailTabs(
              selectedIndex: _selectedTab,
              onChanged: (index) => setState(() => _selectedTab = index),
            ),
            const SizedBox(height: 20),
            Text(
              _selectedTab == 0
                  ? 'សេចក្ដីសង្ខេប'
                  : _selectedTab == 1
                  ? 'អត្ថបទសន្ទនា'
                  : 'ជំពូកសំខាន់ៗ',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _DetailContent(selectedTab: _selectedTab),
          ],
        ),
      ),
    );
  }

  void _toggleTitleEdit() {
    setState(() {
      _isEditingTitle = !_isEditingTitle;
      if (_isEditingTitle) _titleController.text = _title;
    });
  }

  void _saveTitle() {
    final updatedTitle = _titleController.text.trim();
    final didRename = Get.find<RecordingsController>().renameRecording(
      widget.recording.id,
      updatedTitle,
    );
    if (!didRename) {
      Get.snackbar(
        'Invalid title',
        'Enter a title to save this recording.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() {
      _title = updatedTitle;
      _isEditingTitle = false;
    });
  }

  void _showUnavailable(String action) {
    Get.snackbar(
      action,
      '$action is not available yet.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.navy, size: 20),
        constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      ),
    );
  }
}

class _PlaybackCard extends StatefulWidget {
  const _PlaybackCard({required this.duration, required this.audioPath});

  final Duration duration;
  final String? audioPath;

  @override
  State<_PlaybackCard> createState() => _PlaybackCardState();
}

class _PlaybackCardState extends State<_PlaybackCard> {
  late final AudioPlayer _player;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;
  StreamSubscription<void>? _completeSubscription;
  Duration _position = Duration.zero;
  Duration? _duration;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _duration = widget.duration;
    _positionSubscription = _player.onPositionChanged.listen((position) {
      if (mounted) setState(() => _position = position);
    });
    _durationSubscription = _player.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });
    _stateSubscription = _player.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _completeSubscription = _player.onPlayerComplete.listen((_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
      });
    });

    if (widget.audioPath != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_play());
      });
    }
  }

  @override
  void dispose() {
    unawaited(_positionSubscription?.cancel());
    unawaited(_durationSubscription?.cancel());
    unawaited(_stateSubscription?.cancel());
    unawaited(_completeSubscription?.cancel());
    unawaited(_player.dispose());
    super.dispose();
  }

  String _format(Duration value) =>
      '${value.inMinutes}:${(value.inSeconds % 60).toString().padLeft(2, '0')}';

  Duration get _totalDuration => _duration ?? widget.duration;

  double get _progress {
    if (_totalDuration.inMilliseconds <= 0) return 0;
    return (_position.inMilliseconds / _totalDuration.inMilliseconds).clamp(
      0.0,
      1.0,
    );
  }

  Future<void> _play() async {
    final path = widget.audioPath;
    if (path == null) {
      _showPlaybackError('This recording has no audio file.');
      return;
    }

    try {
      await _player.play(DeviceFileSource(path));
    } catch (error) {
      _showPlaybackError('$error');
    }
  }

  Future<void> _togglePlayback() async {
    try {
      if (_isPlaying) {
        await _player.pause();
      } else if (_position >= _totalDuration &&
          _totalDuration > Duration.zero) {
        await _player.seek(Duration.zero);
        await _play();
      } else if (_position > Duration.zero) {
        await _player.resume();
      } else {
        await _play();
      }
    } catch (error) {
      _showPlaybackError('$error');
    }
  }

  Future<void> _seekBy(Duration offset) async {
    if (widget.audioPath == null) {
      _showPlaybackError('This recording has no audio file.');
      return;
    }

    var target = _position + offset;
    if (target < Duration.zero) target = Duration.zero;
    if (target > _totalDuration) target = _totalDuration;
    try {
      await _player.seek(target);
    } catch (error) {
      _showPlaybackError('$error');
    }
  }

  void _showPlaybackError(String message) {
    Get.snackbar(
      'Playback unavailable',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _DetailWaveformPainter(progress: _progress),
              size: const Size(double.infinity, 120),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _format(_position),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                _format(_totalDuration),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () => _seekBy(const Duration(seconds: -10)),
                icon: const Icon(Icons.replay_10_rounded),
                color: const Color(0xFF687A95),
                iconSize: 30,
              ),
              const SizedBox(width: 14),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.navy.withValues(alpha: 0.16),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: IconButton(
                  onPressed: _togglePlayback,
                  icon: Icon(
                    _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  color: Colors.white,
                  iconSize: 34,
                ),
              ),
              const SizedBox(width: 14),
              IconButton(
                onPressed: () => _seekBy(const Duration(seconds: 10)),
                icon: const Icon(Icons.forward_10_rounded),
                color: const Color(0xFF687A95),
                iconSize: 30,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailWaveformPainter extends CustomPainter {
  const _DetailWaveformPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const values = <double>[
      .18,
      .34,
      .52,
      .78,
      .48,
      .66,
      .90,
      .60,
      .98,
      .73,
      .48,
      .82,
      .58,
      .92,
      .68,
      .47,
      .62,
      .83,
      .57,
      .70,
      .44,
      .60,
      .35,
      .50,
      .30,
      .42,
      .25,
      .34,
    ];
    final gap = size.width / values.length;
    final centerY = size.height / 2;
    final activePaint = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final inactivePaint = Paint()
      ..color = const Color(0xFFD8E1F0)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;

    for (var index = 0; index < values.length; index++) {
      final halfHeight = size.height * values[index] / 2;
      final x = gap * index + gap / 2;
      canvas.drawLine(
        Offset(x, centerY - halfHeight),
        Offset(x, centerY + halfHeight),
        index < values.length * progress ? activePaint : inactivePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DetailWaveformPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _DetailTabs extends StatelessWidget {
  const _DetailTabs({required this.selectedIndex, required this.onChanged});

  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = ['សង្ខេប', 'អត្ថបទសន្ទនា', 'ការកត់ចំណាំ'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD7DCE7)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: List.generate(labels.length, (index) {
          final selected = selectedIndex == index;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.navy : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({required this.selectedTab});

  final int selectedTab;

  @override
  Widget build(BuildContext context) {
    final content = switch (selectedTab) {
      1 => 'មិនទាន់មានអត្ថបទសន្ទនាសម្រាប់ការថតនេះទេ។',
      2 => 'មិនទាន់មានជំពូកសំខាន់ៗសម្រាប់ការថតនេះទេ។',
      _ =>
        'ការថតនេះត្រូវបានរក្សាទុករួចរាល់។ សេចក្ដីសង្ខេប និងអត្ថបទសន្ទនានឹងបង្ហាញនៅទីនេះ បន្ទាប់ពីមានសេវាកម្មបម្លែងសំឡេង។',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Text(
        content,
        style: const TextStyle(
          fontSize: 16,
          height: 1.55,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
