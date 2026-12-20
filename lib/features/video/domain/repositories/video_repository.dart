import '../entities/video_job.dart';

abstract interface class VideoRepository {
  Future<AddResult> addToLibrary(String url);
  Future<JobStatus> getJob(String jobId);
  Future<void> retryJob(String jobId);
}
