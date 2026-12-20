import '../../../../core/usecase/usecase.dart';
import '../entities/home_summary.dart';
import '../repositories/home_repository.dart';

class GetHomeUseCase extends UseCase<HomeSummary, NoParams> {
  const GetHomeUseCase(this._repo);
  final HomeRepository _repo;
  @override
  Future<HomeSummary> call(NoParams _) => _repo.getHome();
}
