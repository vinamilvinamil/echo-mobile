import '../../domain/entities/library_item.dart';
import '../../domain/repositories/library_repository.dart';
import '../datasources/library_remote_datasource.dart';
import '../models/library_model.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  LibraryRepositoryImpl(this._remote);
  final LibraryRemoteDataSource _remote;

  @override
  Future<List<LibraryItem>> list({int limit = 50, int offset = 0}) async {
    final r = await _remote.fetch(limit: limit, offset: offset);
    return (r['items'] as List).cast<Map<String, dynamic>>().map(LibraryModel.fromJson).toList();
  }
}
