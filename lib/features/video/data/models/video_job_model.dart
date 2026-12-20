import '../../domain/entities/video_job.dart';

class VideoJobModel {
  static AddResult addResultFromJson(Map<String, dynamic> j) => AddResult(
        userVideoId: j['user_video_id'] as String,
        jobId: j['job_id'] as String?,
        status: j['status'] as String?
      );

  static JobStatus jobFromJson(Map<String, dynamic> j) {
    final err = j['error'] as Map<String, dynamic>?;
    return JobStatus(
      jobId: j['job_id'] as String,
      status: j['status'] as String,
      userVideoId: j['user_video_id'] as String?,
      steps: (j['steps'] as List)
          .cast<Map<String, dynamic>>()
          .map((s) => JobStep(key: s['key'] as String, status: s['status'] as String))
          .toList(),
      errorCode: err?['code'] as String?,
      errorMessage: err?['message'] as String?,
      retryable: err?['retryable'] == true,
    );
  }
}
