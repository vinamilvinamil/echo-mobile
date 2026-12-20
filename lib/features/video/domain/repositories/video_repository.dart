import '../entities/video_job.dart';

abstract interface class VideoRepository {
  Future<AddResult> addToLibrary(String url);
  Future<JobStatus> getJob(String jobId);
  Future<void> retryJob(String jobId);
  /// Trả về số câu đã tách từ SRT.
  Future<int> addManualTranscript(String userVideoId, String content);
}
