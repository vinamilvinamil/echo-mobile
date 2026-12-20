import '../../../../core/usecase/usecase.dart';
import '../repositories/video_repository.dart';

class ManualTranscriptParams {
  const ManualTranscriptParams(this.userVideoId, this.content);
  final String userVideoId;
  final String content; // nội dung SRT
}

class AddManualTranscriptUseCase extends UseCase<int, ManualTranscriptParams> {
  const AddManualTranscriptUseCase(this._repo);
  final VideoRepository _repo;
  @override
  Future<int> call(ManualTranscriptParams p) => _repo.addManualTranscript(p.userVideoId, p.content);
}
