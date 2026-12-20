import '../../domain/entities/practice.dart';
import '../../domain/repositories/practice_repository.dart';
import '../datasources/practice_remote_datasource.dart';
import '../models/practice_model.dart';

class PracticeRepositoryImpl implements PracticeRepository {
  PracticeRepositoryImpl(this._remote);
  final PracticeRemoteDataSource _remote;

  @override
  Future<PracticeData> load(String userVideoId) async {
    final uv = await _remote.userVideo(userVideoId);
    final sents = await _remote.sentences(userVideoId);
    return PracticeModel.fromJson(uv, sents);
  }

  @override
  Future<void> saveProgress(String userVideoId, {required int lastIdx, required int progressPct}) =>
      _remote.patchProgress(userVideoId, lastIdx: lastIdx, progressPct: progressPct);
}
