import '../entities/practice.dart';

abstract interface class PracticeRepository {
  Future<PracticeData> load(String userVideoId);
  Future<void> saveProgress(String userVideoId, {required int lastIdx, required int progressPct});
}
