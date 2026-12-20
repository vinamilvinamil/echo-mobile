import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/error/app_exception.dart';
import '../../../di/providers.dart';
import '../domain/entities/video_job.dart';

/// Thêm link vào thư viện. Thành công trả về user_video_id và job_id để chuyển sang màn xử lý.
final addVideoControllerProvider =
    NotifierProvider.autoDispose<AddVideoController, AsyncValue<AddResult?>>(AddVideoController.new);

class AddVideoController extends AutoDisposeNotifier<AsyncValue<AddResult?>> {
  @override
  AsyncValue<AddResult?> build() => const AsyncData(null);

  Future<void> submit(String url) async {
    state = const AsyncLoading();
    try {
      final r = await ref.read(addVideoUseCaseProvider)(url);
      state = AsyncData(r);
    } on AppException catch (e, st) {
      state = AsyncError(e.message, st);
    }
  }
}

/// Hỏi trạng thái job mỗi 1.5 giây cho đến khi xong hoặc lỗi.
final jobStatusProvider = StreamProvider.autoDispose.family<JobStatus, String>((ref, jobId) async* {
  final getJob = ref.watch(getJobUseCaseProvider);
  while (true) {
    final status = await getJob(jobId);
    yield status;
    if (status.isTerminal) break;
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }
});
