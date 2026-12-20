import '../../../../core/usecase/usecase.dart';
import '../entities/video_job.dart';
import '../repositories/video_repository.dart';

class AddVideoUseCase extends UseCase<AddResult, String> {
  const AddVideoUseCase(this._repo);
  final VideoRepository _repo;
  @override
  Future<AddResult> call(String url) => _repo.addToLibrary(url);
}

class GetJobUseCase extends UseCase<JobStatus, String> {
  const GetJobUseCase(this._repo);
  final VideoRepository _repo;
  @override
  Future<JobStatus> call(String jobId) => _repo.getJob(jobId);
}

class RetryJobUseCase extends UseCase<void, String> {
  const RetryJobUseCase(this._repo);
  final VideoRepository _repo;
  @override
  Future<void> call(String jobId) => _repo.retryJob(jobId);
}
