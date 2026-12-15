enum UploadStatus { idle, uploading, uploaded, failed }

class RecordingModel {
  final String id;
  final String title;
  final String subtitle;
  final Duration duration;
  final String? audioPath;
  final UploadStatus status;
  final double progress; // 0.0 - 1.0

  const RecordingModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.duration,
    this.audioPath,
    this.status = UploadStatus.idle,
    this.progress = 0,
  });

  bool get isUploaded => status == UploadStatus.uploaded;

  String get durationLabel =>
      '${duration.inMinutes}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}';

  RecordingModel copyWith({
    String? title,
    String? subtitle,
    String? audioPath,
    UploadStatus? status,
    double? progress,
  }) {
    return RecordingModel(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      duration: duration,
      audioPath: audioPath ?? this.audioPath,
      status: status ?? this.status,
      progress: progress ?? this.progress,
    );
  }
}
