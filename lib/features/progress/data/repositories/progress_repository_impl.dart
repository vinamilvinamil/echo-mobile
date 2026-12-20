import '../../domain/entities/progress_summary.dart';
import '../../domain/repositories/progress_repository.dart';
import '../datasources/progress_remote_datasource.dart';
import '../models/progress_model.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  ProgressRepositoryImpl(this._remote);
  final ProgressRemoteDataSource _remote;

  @override
  Future<ProgressSummary> summary({int rangeDays = 30}) async =>
      ProgressModel.fromJson(await _remote.summary(rangeDays));
}
