import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/providers.dart';
import '../domain/usecases/practice_usecases.dart';
import '../domain/entities/practice.dart';

final practiceProvider = FutureProvider.autoDispose.family<PracticeData, String>(
  (ref, uvId) => ref.watch(getPracticeUseCaseProvider)(uvId),
);


/// Tham số lưu tiến độ: câu hiện tại và phần trăm đã đi qua.
SaveProgressParams progressParams(String uvId, int index, int total) => SaveProgressParams(
      uvId,
      index,
      total == 0 ? 0 : ((index + 1) * 100 ~/ total),
    );
