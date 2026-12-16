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
  final List<String> _participants = [
    'អ្នកចូលរួមទី 1',
    'អ្នកចូលរួមទី 2',
    'អ្នកចូលរួមទី 3',
  ];
  final List<_MeetingTask> _tasks = [
    const _MeetingTask(
      title: 'រៀបចំរបាយការណ៍សម្រាប់កិច្ចប្រជុំ',
      participantIndex: 0,
      dueDate: null,
    ),
    const _MeetingTask(
      title: 'ផ្ញើឯកសារពាក់ព័ន្ធទៅកាន់ក្រុម',
      participantIndex: 1,
      dueDate: null,
    ),
    const _MeetingTask(
      title: 'តាមដានកិច្ចការដែលបានព្រមព្រៀង',
      participantIndex: 2,
      dueDate: null,
    ),
  ];
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _participantController = TextEditingController();
  late String _title;
  late final TextEditingController _titleController;
  bool _isEditingTitle = false;
  bool _isAddingTask = false;
  bool _isQuickAddingTask = false;
  int? _editingTaskIndex;
  int? _editingParticipantIndex;
  int _selectedTaskParticipant = 0;
  DateTime? _taskDueDate;

  @override
  void initState() {
    super.initState();
    _title = widget.recording.title;
    _titleController = TextEditingController(text: _title);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _taskController.dispose();
    _participantController.dispose();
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
                Expanded(
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: Get.back,
                        icon: const Icon(Icons.arrow_back_ios_new, size: 22),
                        color: AppColors.textPrimary,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints.tightFor(
                          width: 32,
                          height: 48,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Flexible(
                        child: Text(
                          'ការសង្ខេបសំឡេង',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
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
                  fontWeight: FontWeight.normal,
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
              participantCount: _participants.length,
              onChanged: (index) => setState(() => _selectedTab = index),
            ),
            const SizedBox(height: 20),
            if (_selectedTab == 2)
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'កិច្ចការ',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: FilledButton.icon(
                      onPressed: _toggleTaskForm,
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('បន្ថែម'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        shape: const StadiumBorder(),
                      ),
                    ),
                  ),
                ],
              )
            else
              Text(
                _selectedTab == 0 ? 'សេចក្ដីសង្ខេប' : 'អត្ថបទសន្ទនា',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            const SizedBox(height: 12),
            _DetailContent(
              selectedTab: _selectedTab,
              participants: _participants,
              tasks: _tasks,
              isAddingTask: _isAddingTask,
              isCompactTaskForm:
                  _isQuickAddingTask || _editingTaskIndex != null,
              taskController: _taskController,
              selectedTaskParticipant: _selectedTaskParticipant,
              taskDueDate: _taskDueDate,
              isEditingTask: _editingTaskIndex != null,
              editingParticipantIndex: _editingParticipantIndex,
              participantController: _participantController,
              onTaskParticipantChanged: (index) {
                if (index != null) {
                  setState(() => _selectedTaskParticipant = index);
                }
              },
              onPickTaskDueDate: _pickTaskDueDate,
              onSaveTask: _saveTask,
              onCancelTask: _closeTaskForm,
              onEditParticipant: _editParticipant,
              onEditTask: _editTask,
              onCreateTaskForParticipant: _openTaskForParticipant,
              onSaveParticipant: _saveParticipant,
              onCancelParticipant: _cancelParticipantEdit,
              onAddParticipant: _addParticipant,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addParticipant() async {
    final name = await _showParticipantDialog(
      title: 'បន្ថែមអ្នកចូលរួម',
      initialName: 'អ្នកចូលរួមទី ${_participants.length + 1}',
      saveLabel: 'បង្កើត',
    );
    if (!mounted || name == null) return;
    setState(() {
      _participants.add(name);
      _selectedTaskParticipant = _participants.length - 1;
    });
  }

  Future<void> _pickTaskDueDate() async {
    final now = DateTime.now();
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _taskDueDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 10),
    );
    if (!mounted || selectedDate == null) return;
    setState(() => _taskDueDate = selectedDate);
  }

  void _toggleTaskForm() {
    if (_isAddingTask) {
      _closeTaskForm();
      return;
    }

    setState(() {
      _taskController.clear();
      _taskDueDate = null;
      _editingTaskIndex = null;
      _editingParticipantIndex = null;
      _participantController.clear();
      _isAddingTask = true;
      _isQuickAddingTask = true;
      _selectedTaskParticipant = 0;
    });
  }

  void _editTask(int index) {
    final task = _tasks[index];
    setState(() {
      _taskController.text = task.title;
      _taskDueDate = task.dueDate;
      _selectedTaskParticipant = task.participantIndex;
      _editingTaskIndex = index;
      _editingParticipantIndex = null;
      _participantController.clear();
      _isAddingTask = true;
      _isQuickAddingTask = false;
    });
  }

  void _openTaskForParticipant(int participantIndex) {
    final taskIndex = _tasks.indexWhere(
      (task) => task.participantIndex == participantIndex,
    );
    if (taskIndex >= 0) {
      _editTask(taskIndex);
      return;
    }

    setState(() {
      _taskController.clear();
      _taskDueDate = null;
      _selectedTaskParticipant = participantIndex;
      _editingTaskIndex = null;
      _editingParticipantIndex = null;
      _participantController.clear();
      _isAddingTask = true;
      _isQuickAddingTask = false;
    });
  }

  void _closeTaskForm() {
    setState(() {
      _taskController.clear();
      _taskDueDate = null;
      _editingTaskIndex = null;
      _editingParticipantIndex = null;
      _participantController.clear();
      _isAddingTask = false;
      _isQuickAddingTask = false;
    });
  }

  void _saveTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) {
      Get.snackbar(
        'កិច្ចការមិនត្រឹមត្រូវ',
        'សូមបញ្ចូលកិច្ចការ។',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    setState(() {
      final participantIndex = _isQuickAddingTask
          ? _participants.length
          : _selectedTaskParticipant;
      if (_isQuickAddingTask) {
        _participants.add('អ្នកចូលរួមទី ${participantIndex + 1}');
        _selectedTaskParticipant = participantIndex;
      }
      final task = _MeetingTask(
        title: title,
        participantIndex: participantIndex,
        dueDate: _taskDueDate,
      );
      final editingTaskIndex = _editingTaskIndex;
      if (editingTaskIndex == null) {
        _tasks.add(task);
      } else {
        _tasks[editingTaskIndex] = task;
      }
      _taskController.clear();
      _taskDueDate = null;
      _editingTaskIndex = null;
      _isAddingTask = false;
      _isQuickAddingTask = false;
    });
  }

  void _editParticipant(int index) {
    setState(() {
      _participantController.text = _participants[index];
      _editingParticipantIndex = index;
      _taskController.clear();
      _taskDueDate = null;
      _editingTaskIndex = null;
      _isAddingTask = false;
      _isQuickAddingTask = false;
    });
  }

  void _saveParticipant() {
    final name = _participantController.text.trim();
    if (name.isEmpty) {
      Get.snackbar(
        'ឈ្មោះមិនត្រឹមត្រូវ',
        'សូមបញ្ចូលឈ្មោះអ្នកចូលរួម។',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final index = _editingParticipantIndex;
    if (index == null) return;
    setState(() {
      _participants[index] = name;
      _participantController.clear();
      _editingParticipantIndex = null;
    });
  }

  void _cancelParticipantEdit() {
    setState(() {
      _participantController.clear();
      _editingParticipantIndex = null;
    });
  }

  Future<String?> _showParticipantDialog({
    required String title,
    required String initialName,
    required String saveLabel,
  }) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _ParticipantDialog(
        title: title,
        initialName: initialName,
        saveLabel: saveLabel,
      ),
    );

    final trimmedName = name?.trim();
    if (trimmedName == null) return null;
    if (trimmedName.isEmpty) {
      Get.snackbar(
        'ឈ្មោះមិនត្រឹមត្រូវ',
        'សូមបញ្ចូលឈ្មោះអ្នកចូលរួម។',
        snackPosition: SnackPosition.BOTTOM,
      );
      return null;
    }

    return trimmedName;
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
  const _DetailTabs({
    required this.selectedIndex,
    required this.participantCount,
    required this.onChanged,
  });

  final int selectedIndex;
  final int participantCount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = ['សង្ខេប', 'អត្ថបទសន្ទនា', 'ភារកិច្ច'];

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
                child: index == 2
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            labels[index],
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : AppColors.badgeBg,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$participantCount',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      )
                    : Text(
                        labels[index],
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? Colors.white
                              : AppColors.textPrimary,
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

class _MeetingTask {
  const _MeetingTask({
    required this.title,
    required this.participantIndex,
    required this.dueDate,
  });

  final String title;
  final int participantIndex;
  final DateTime? dueDate;
}

class _DetailContent extends StatelessWidget {
  const _DetailContent({
    required this.selectedTab,
    required this.participants,
    required this.tasks,
    required this.isAddingTask,
    required this.isCompactTaskForm,
    required this.taskController,
    required this.selectedTaskParticipant,
    required this.taskDueDate,
    required this.isEditingTask,
    required this.editingParticipantIndex,
    required this.participantController,
    required this.onTaskParticipantChanged,
    required this.onPickTaskDueDate,
    required this.onSaveTask,
    required this.onCancelTask,
    required this.onEditParticipant,
    required this.onEditTask,
    required this.onCreateTaskForParticipant,
    required this.onSaveParticipant,
    required this.onCancelParticipant,
    required this.onAddParticipant,
  });

  final int selectedTab;
  final List<String> participants;
  final List<_MeetingTask> tasks;
  final bool isAddingTask;
  final bool isCompactTaskForm;
  final TextEditingController taskController;
  final int selectedTaskParticipant;
  final DateTime? taskDueDate;
  final bool isEditingTask;
  final int? editingParticipantIndex;
  final TextEditingController participantController;
  final ValueChanged<int?> onTaskParticipantChanged;
  final VoidCallback onPickTaskDueDate;
  final VoidCallback onSaveTask;
  final VoidCallback onCancelTask;
  final ValueChanged<int> onEditParticipant;
  final ValueChanged<int> onEditTask;
  final ValueChanged<int> onCreateTaskForParticipant;
  final VoidCallback onSaveParticipant;
  final VoidCallback onCancelParticipant;
  final VoidCallback onAddParticipant;

  @override
  Widget build(BuildContext context) {
    if (selectedTab == 1) return const _TranscriptCard();
    if (selectedTab == 2) {
      return Column(
        children: [
          if (editingParticipantIndex != null) ...[
            _ParticipantEditCard(
              controller: participantController,
              onSave: onSaveParticipant,
              onCancel: onCancelParticipant,
            ),
            const SizedBox(height: 18),
          ],
          if (isAddingTask) ...[
            if (isCompactTaskForm)
              _QuickTaskEntryCard(
                controller: taskController,
                onSave: onSaveTask,
                onCancel: onCancelTask,
              )
            else
              _TaskEntryCard(
                participants: participants,
                controller: taskController,
                selectedParticipant: selectedTaskParticipant,
                dueDate: taskDueDate,
                isEditing: isEditingTask,
                onParticipantChanged: onTaskParticipantChanged,
                onPickDueDate: onPickTaskDueDate,
                onSave: onSaveTask,
                onCancel: onCancelTask,
                onAddParticipant: onAddParticipant,
              ),
            const SizedBox(height: 18),
          ],
          _ParticipantCard(
            participants: participants,
            tasks: tasks,
            onEditParticipant: onEditParticipant,
            onEditTask: onEditTask,
            onCreateTaskForParticipant: onCreateTaskForParticipant,
          ),
        ],
      );
    }

    const content =
        'ការថតនេះត្រូវបានរក្សាទុករួចរាល់។ សេចក្ដីសង្ខេប និងអត្ថបទសន្ទនានឹងបង្ហាញនៅទីនេះ បន្ទាប់ពីមានសេវាកម្មបម្លែងសំឡេង។';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
      child: selectedTab == 0
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.badgeBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.subject_rounded,
                        color: AppColors.navy,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'ចំណុចសំខាន់ៗនៃការថត',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.55,
                    fontWeight: FontWeight.normal,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            )
          : Text(
              content,
              style: const TextStyle(
                fontSize: 16,
                height: 1.55,
                fontWeight: FontWeight.normal,
                color: AppColors.textPrimary,
              ),
            ),
    );
  }
}

class _QuickTaskEntryCard extends StatelessWidget {
  const _QuickTaskEntryCard({
    required this.controller,
    required this.onSave,
    required this.onCancel,
  });

  final TextEditingController controller;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFB9D9FF), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            autofocus: true,
            minLines: 1,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'បញ្ចូលកិច្ចការថ្មី...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(fontSize: 17, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onCancel, child: const Text('បោះបង់')),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onSave,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: const StadiumBorder(),
                ),
                child: const Text('រក្សាទុក'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskEntryCard extends StatelessWidget {
  const _TaskEntryCard({
    required this.participants,
    required this.controller,
    required this.selectedParticipant,
    required this.dueDate,
    required this.isEditing,
    required this.onParticipantChanged,
    required this.onPickDueDate,
    required this.onSave,
    required this.onCancel,
    required this.onAddParticipant,
  });

  final List<String> participants;
  final TextEditingController controller;
  final int selectedParticipant;
  final DateTime? dueDate;
  final bool isEditing;
  final ValueChanged<int?> onParticipantChanged;
  final VoidCallback onPickDueDate;
  final VoidCallback onSave;
  final VoidCallback onCancel;
  final VoidCallback onAddParticipant;

  @override
  Widget build(BuildContext context) {
    final dateLabel = dueDate == null
        ? 'ការរង់ចំា'
        : '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB9D9FF), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            autofocus: true,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'បញ្ចូលកិច្ចការថ្មី...',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(fontSize: 17, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: selectedParticipant,
            decoration: InputDecoration(
              labelText: 'អ្នកចូលរួម',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            items: [
              for (var index = 0; index < participants.length; index++)
                DropdownMenuItem(
                  value: index,
                  child: Text(participants[index]),
                ),
            ],
            onChanged: onParticipantChanged,
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onAddParticipant,
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              label: const Text('បន្ថែមអ្នកចូលរួម'),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onPickDueDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(dateLabel),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ),
              TextButton(onPressed: onCancel, child: const Text('បោះបង់')),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onSave,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(isEditing ? 'រក្សាទុក' : 'បង្កើត'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParticipantEditCard extends StatelessWidget {
  const _ParticipantEditCard({
    required this.controller,
    required this.onSave,
    required this.onCancel,
  });

  final TextEditingController controller;
  final VoidCallback onSave;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB9D9FF), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onSave(),
            decoration: const InputDecoration(
              hintText: 'ឈ្មោះអ្នកចូលរួម',
              counterText: '',
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            style: const TextStyle(fontSize: 17, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: onCancel, child: const Text('បោះបង់')),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: onSave,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text('រក្សាទុក'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  const _ParticipantCard({
    required this.participants,
    required this.tasks,
    required this.onEditParticipant,
    required this.onEditTask,
    required this.onCreateTaskForParticipant,
  });

  final List<String> participants;
  final List<_MeetingTask> tasks;
  final ValueChanged<int> onEditParticipant;
  final ValueChanged<int> onEditTask;
  final ValueChanged<int> onCreateTaskForParticipant;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: Column(
        children: [
          for (var index = 0; index < participants.length; index++) ...[
            _ParticipantTaskRow(
              participant: participants[index],
              tasks: tasks,
              taskIndices: [
                for (var taskIndex = 0; taskIndex < tasks.length; taskIndex++)
                  if (tasks[taskIndex].participantIndex == index) taskIndex,
              ],
              onEditParticipant: () => onEditParticipant(index),
              onEditTask: onEditTask,
              onCreateTask: () => onCreateTaskForParticipant(index),
            ),
            if (index < participants.length - 1)
              const Divider(height: 1, thickness: 1, color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

class _ParticipantTaskRow extends StatelessWidget {
  const _ParticipantTaskRow({
    required this.participant,
    required this.tasks,
    required this.taskIndices,
    required this.onEditParticipant,
    required this.onEditTask,
    required this.onCreateTask,
  });

  final String participant;
  final List<_MeetingTask> tasks;
  final List<int> taskIndices;
  final VoidCallback onEditParticipant;
  final ValueChanged<int> onEditTask;
  final VoidCallback onCreateTask;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: InkWell(
                onTap: taskIndices.isEmpty
                    ? onCreateTask
                    : () => onEditTask(taskIndices.first),
                onLongPress: onEditParticipant,
                child: Text(
                  participant,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (taskIndices.isEmpty)
                    InkWell(
                      onTap: onCreateTask,
                      child: const Text(
                        'ចុចដើម្បីបន្ថែមកិច្ចការ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    for (
                      var index = 0;
                      index < taskIndices.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: 12),
                      InkWell(
                        onTap: () => onEditTask(taskIndices[index]),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tasks[taskIndices[index]].title,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.4,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tasks[taskIndices[index]].dueDate == null
                                  ? 'ការរង់ចំា'
                                  : '${tasks[taskIndices[index]].dueDate!.day}/${tasks[taskIndices[index]].dueDate!.month}/${tasks[taskIndices[index]].dueDate!.year}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantDialog extends StatefulWidget {
  const _ParticipantDialog({
    required this.title,
    required this.initialName,
    required this.saveLabel,
  });

  final String title;
  final String initialName;
  final String saveLabel;

  @override
  State<_ParticipantDialog> createState() => _ParticipantDialogState();
}

class _ParticipantDialogState extends State<_ParticipantDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 60,
        textInputAction: TextInputAction.done,
        onSubmitted: (value) => Navigator.of(context).pop(value),
        decoration: const InputDecoration(
          labelText: 'ឈ្មោះអ្នកចូលរួម',
          counterText: '',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('បោះបង់'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(widget.saveLabel),
        ),
      ],
    );
  }
}

class _TranscriptCard extends StatelessWidget {
  const _TranscriptCard();

  static const _segments = [
    _TranscriptSegment(
      time: '0:00',
      speaker: 'អ្នកចូលរួមទី១',
      text: 'សួស្តីអ្នកទាំងអស់គ្នា។ ថ្ងៃនេះយើងនឹងពិភាក្សាអំពីគម្រោងថ្មី។',
    ),
    _TranscriptSegment(
      time: '0:25',
      speaker: 'អ្នកចូលរួមទី២',
      text: 'យើងនឹងពិនិត្យផែនការ និងកំណត់ពេលវេលាសម្រាប់ការងារ។',
    ),
    _TranscriptSegment(
      time: '0:48',
      speaker: 'អ្នកចូលរួមទី៣',
      text: 'សូមអរគុណសម្រាប់ការចូលរួម និងការផ្តល់យោបល់របស់អ្នកទាំងអស់គ្នា។',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: Column(
        children: [
          for (var index = 0; index < _segments.length; index++) ...[
            _TranscriptRow(segment: _segments[index]),
            if (index < _segments.length - 1)
              const Divider(height: 1, thickness: 1, color: AppColors.divider),
          ],
        ],
      ),
    );
  }
}

class _TranscriptSegment {
  const _TranscriptSegment({
    required this.time,
    required this.speaker,
    required this.text,
  });

  final String time;
  final String speaker;
  final String text;
}

class _TranscriptRow extends StatelessWidget {
  const _TranscriptRow({required this.segment});

  final _TranscriptSegment segment;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              segment.time,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.navy,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  segment.speaker,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  segment.text,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    fontWeight: FontWeight.w300,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
