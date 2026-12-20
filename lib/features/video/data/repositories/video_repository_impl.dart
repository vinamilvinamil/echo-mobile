import '../../domain/entities/video_job.dart';
import '../../domain/repositories/video_repository.dart';
import '../datasources/video_remote_datasource.dart';
import '../models/video_job_model.dart';

class VideoRepositoryImpl implements VideoRepository {
  VideoRepositoryImpl(this._remote);
  final VideoRemoteDataSource _remote;

  @override
  Future<AddResult> addToLibrary(String url) async =>
      VideoJobModel.addResultFromJson(await _remote.addToLibrary(url));

  @override
  Future<JobStatus> getJob(String jobId) async =>
      VideoJobModel.jobFromJson(await _remote.getJob(jobId));

  @override
  Future<void> retryJob(String jobId) => _remote.retryJob(jobId);

  @override
  Future<int> addManualTranscript(String userVideoId, String content) async =>
      (await _remote.addManualTranscript(userVideoId, content))['sentences'] as int;
}
