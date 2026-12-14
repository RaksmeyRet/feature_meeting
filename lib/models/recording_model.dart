class RecordingModel {
  final String id;
  final String title;
  final String subtitle;
  final Duration duration;
  final bool isUploaded;

  const RecordingModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.isUploaded = false,
  });

  String get durationLabel =>
      '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';
}