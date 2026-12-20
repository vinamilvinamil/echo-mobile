import '../../../../core/usecase/usecase.dart';
import '../entities/progress_summary.dart';
import '../repositories/progress_repository.dart';

class GetProgressUseCase extends UseCase<ProgressSummary, NoParams> {
  const GetProgressUseCase(this._repo);
  final ProgressRepository _repo;
  @override
  Future<ProgressSummary> call(NoParams _) => _repo.summary();
}
