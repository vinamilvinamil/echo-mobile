import '../../../../core/usecase/usecase.dart';
import '../entities/library_item.dart';
import '../repositories/library_repository.dart';

class GetLibraryUseCase extends UseCase<List<LibraryItem>, NoParams> {
  const GetLibraryUseCase(this._repo);
  final LibraryRepository _repo;
  @override
  Future<List<LibraryItem>> call(NoParams _) => _repo.list();
}
