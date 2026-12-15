import 'package:get/get.dart';

import '../models/recording_model.dart';

class RecordingsController extends GetxController {
  final recordings = <RecordingModel>[].obs;
  final query = ''.obs;
  final isSearching = false.obs;
  final isSelecting = false.obs;
  final selectedIds = <String>{}.obs;

  List<RecordingModel> get filtered {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return recordings;
    return recordings.where((r) => r.title.toLowerCase().contains(q)).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _loadMock();
  }

  void _loadMock() {
    recordings.assignAll(const [
      RecordingModel(
        id: '1',
        title: 'Voice 006',
        subtitle: 'ឥឡូវនេះ',
        duration: Duration(seconds: 6),
        status: UploadStatus.uploaded,
      ),
      RecordingModel(
        id: '2',
        title: 'Street 1986',
        subtitle: 'ថ្ងៃនេះ, ម៉ោង 4:04 ល្ងាច',
        duration: Duration(seconds: 6),
      ),
      RecordingModel(
        id: '3',
        title: 'Street 1986',
        subtitle: 'ម្សិលមិញ',
        duration: Duration(seconds: 4),
      ),
      RecordingModel(
        id: '4',
        title: 'New Recording',
        subtitle: 'ថ្ងៃទី 22 ខែវិច្ឆិកា',
        duration: Duration(seconds: 3),
      ),
    ]);
  }

  // ---- Search ----
  void toggleSearch() {
    isSearching.toggle();
    if (!isSearching.value) query.value = '';
  }

  void onSearchChanged(String value) => query.value = value;

  // ---- Select mode ----
  void toggleSelectMode() {
    isSelecting.toggle();
    if (!isSelecting.value) selectedIds.clear();
  }

  void toggleSelected(String id) {
    selectedIds.contains(id) ? selectedIds.remove(id) : selectedIds.add(id);
  }

  void deleteSelected() {
    recordings.removeWhere((r) => selectedIds.contains(r.id));
    toggleSelectMode();
  }

  // ---- Actions ----
  void deleteRecording(String id) => recordings.removeWhere((r) => r.id == id);

  bool renameRecording(String id, String title) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return false;

    final index = recordings.indexWhere((recording) => recording.id == id);
    if (index == -1) return false;

    recordings[index] = recordings[index].copyWith(title: trimmedTitle);
    return true;
  }

  void onUploadTap() {
    Get.snackbar(
      'Upload',
      'No audio file is selected.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void onRecordTap() => Get.toNamed('/record');

  /// Called by the record screen when the user stops recording.
  RecordingModel addRecording(Duration duration, {required String audioPath}) {
    final recording = RecordingModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: 'New Recording',
      subtitle: 'ឥឡូវនេះ',
      duration: duration,
      audioPath: audioPath,
    );
    recordings.insert(0, recording);
    return recording;
  }

  void onItemTap(RecordingModel item) {
    if (isSelecting.value) {
      toggleSelected(item.id);
    } else {
      Get.snackbar(
        item.title,
        '${item.durationLabel} - ${item.subtitle}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
