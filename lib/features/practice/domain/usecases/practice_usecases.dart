import '../../../../core/usecase/usecase.dart';
import '../entities/practice.dart';
import '../repositories/practice_repository.dart';

class GetPracticeUseCase extends UseCase<PracticeData, String> {
  const GetPracticeUseCase(this._repo);
  final PracticeRepository _repo;
  @override
  Future<PracticeData> call(String userVideoId) => _repo.load(userVideoId);
}

class SaveProgressParams {
  const SaveProgressParams(this.userVideoId, this.lastIdx, this.progressPct);
  final String userVideoId;
  final int lastIdx;
  final int progressPct;
}

class SaveProgressUseCase extends UseCase<void, SaveProgressParams> {
  const SaveProgressUseCase(this._repo);
  final PracticeRepository _repo;
  @override
  Future<void> call(SaveProgressParams p) =>
      _repo.saveProgress(p.userVideoId, lastIdx: p.lastIdx, progressPct: p.progressPct);
}
