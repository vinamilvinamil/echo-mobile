import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/providers.dart';
import '../domain/entities/attempt.dart';

/// Hỏi điểm mỗi 1,5 giây cho đến khi lần ghi được chấm xong.
final attemptStreamProvider = StreamProvider.autoDispose.family<Attempt, String>((ref, id) async* {
  final get = ref.watch(getAttemptUseCaseProvider);
  while (true) {
    final a = await get(id);
    yield a;
    if (a.isTerminal) break;
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }
});
