import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../features/auth/data/datasources/auth_remote_datasource.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/auth_usecases.dart';
import '../features/auth/presentation/session_notifier.dart';
import '../features/home/data/datasources/home_remote_datasource.dart';
import '../features/home/data/repositories/home_repository_impl.dart';
import '../features/home/domain/repositories/home_repository.dart';
import '../features/home/domain/usecases/get_home.dart';
import '../features/library/data/datasources/library_remote_datasource.dart';
import '../features/library/data/repositories/library_repository_impl.dart';
import '../features/library/domain/repositories/library_repository.dart';
import '../features/library/domain/usecases/get_library.dart';
import '../features/practice/data/datasources/practice_remote_datasource.dart';
import '../features/practice/data/repositories/practice_repository_impl.dart';
import '../features/practice/domain/repositories/practice_repository.dart';
import '../features/practice/domain/usecases/practice_usecases.dart';
import '../features/video/data/datasources/video_remote_datasource.dart';
import '../features/video/data/repositories/video_repository_impl.dart';
import '../features/video/domain/repositories/video_repository.dart';
import '../features/video/domain/usecases/video_usecases.dart';
import '../features/video/domain/usecases/manual_transcript_usecase.dart';
import '../features/attempt/data/datasources/attempt_remote_datasource.dart';
import '../features/attempt/data/repositories/attempt_repository_impl.dart';
import '../features/attempt/domain/repositories/attempt_repository.dart';
import '../features/attempt/domain/usecases/attempt_usecases.dart';
import '../features/progress/data/datasources/progress_remote_datasource.dart';
import '../features/progress/data/repositories/progress_repository_impl.dart';
import '../features/progress/domain/repositories/progress_repository.dart';
import '../features/progress/domain/usecases/get_progress.dart';
import '../features/review/data/datasources/review_remote_datasource.dart';
import '../features/review/data/repositories/review_repository_impl.dart';
import '../features/review/domain/repositories/review_repository.dart';
import '../features/review/domain/usecases/review_usecases.dart';
import '../features/vocabulary/data/datasources/vocabulary_remote_datasource.dart';
import '../features/vocabulary/data/repositories/vocabulary_repository_impl.dart';
import '../features/vocabulary/domain/repositories/vocabulary_repository.dart';
import '../features/vocabulary/domain/usecases/vocabulary_usecases.dart';

// ---- Hạ tầng ----
final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(
      ref.read(tokenStorageProvider),
      // Khi refresh token hết hạn, phiên bị hủy và router đưa người dùng về màn đăng nhập.
      onSessionExpired: () => ref.read(sessionProvider.notifier).expire(),
    ));

// ---- Auth ----
final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepositoryImpl(
          AuthRemoteDataSource(ref.read(apiClientProvider)),
          ref.read(tokenStorageProvider),
        ));

final loginUseCaseProvider =
    Provider((ref) => LoginUseCase(ref.read(authRepositoryProvider)));
final registerUseCaseProvider =
    Provider((ref) => RegisterUseCase(ref.read(authRepositoryProvider)));
final logoutUseCaseProvider =
    Provider((ref) => LogoutUseCase(ref.read(authRepositoryProvider)));
final hasSessionUseCaseProvider =
    Provider((ref) => HasSessionUseCase(ref.read(authRepositoryProvider)));

// ---- Home ----
final homeRepositoryProvider = Provider<HomeRepository>((ref) =>
    HomeRepositoryImpl(HomeRemoteDataSource(ref.read(apiClientProvider))));

final getHomeUseCaseProvider =
    Provider((ref) => GetHomeUseCase(ref.read(homeRepositoryProvider)));

// ---- Library ----
final libraryRepositoryProvider = Provider<LibraryRepository>((ref) =>
    LibraryRepositoryImpl(
        LibraryRemoteDataSource(ref.read(apiClientProvider))));

final getLibraryUseCaseProvider =
    Provider((ref) => GetLibraryUseCase(ref.read(libraryRepositoryProvider)));

// ---- Video (thêm link, theo dõi xử lý) ----
final videoRepositoryProvider = Provider<VideoRepository>((ref) =>
    VideoRepositoryImpl(VideoRemoteDataSource(ref.read(apiClientProvider))));

final addVideoUseCaseProvider =
    Provider((ref) => AddVideoUseCase(ref.read(videoRepositoryProvider)));
final getJobUseCaseProvider =
    Provider((ref) => GetJobUseCase(ref.read(videoRepositoryProvider)));
final retryJobUseCaseProvider =
    Provider((ref) => RetryJobUseCase(ref.read(videoRepositoryProvider)));
final manualTranscriptUseCaseProvider = Provider(
    (ref) => AddManualTranscriptUseCase(ref.read(videoRepositoryProvider)));

// ---- Practice (luyện shadowing) ----
final practiceRepositoryProvider = Provider<PracticeRepository>((ref) =>
    PracticeRepositoryImpl(
        PracticeRemoteDataSource(ref.read(apiClientProvider))));

final getPracticeUseCaseProvider =
    Provider((ref) => GetPracticeUseCase(ref.read(practiceRepositoryProvider)));
final saveProgressUseCaseProvider = Provider(
    (ref) => SaveProgressUseCase(ref.read(practiceRepositoryProvider)));

// ---- Ghi âm và chấm điểm ----
final attemptRepositoryProvider = Provider<AttemptRepository>((ref) =>
    AttemptRepositoryImpl(
        AttemptRemoteDataSource(ref.read(apiClientProvider))));

final submitAttemptUseCaseProvider = Provider(
    (ref) => SubmitAttemptUseCase(ref.read(attemptRepositoryProvider)));
final submitMobileAttemptUseCaseProvider = Provider(
    (ref) => SubmitMobileAttemptUseCase(ref.read(attemptRepositoryProvider)));
final getAttemptUseCaseProvider =
    Provider((ref) => GetAttemptUseCase(ref.read(attemptRepositoryProvider)));

// ---- Tiến độ ----
final progressRepositoryProvider = Provider<ProgressRepository>((ref) =>
    ProgressRepositoryImpl(
        ProgressRemoteDataSource(ref.read(apiClientProvider))));

final getProgressUseCaseProvider =
    Provider((ref) => GetProgressUseCase(ref.read(progressRepositoryProvider)));

// ---- Từ vựng ----
final vocabularyRepositoryProvider = Provider<VocabularyRepository>((ref) =>
    VocabularyRepositoryImpl(
        VocabularyRemoteDataSource(ref.read(apiClientProvider))));

final listCategoriesUseCaseProvider = Provider(
    (ref) => ListCategoriesUseCase(ref.read(vocabularyRepositoryProvider)));
final createCategoryUseCaseProvider = Provider(
    (ref) => CreateCategoryUseCase(ref.read(vocabularyRepositoryProvider)));
final listItemsUseCaseProvider =
    Provider((ref) => ListItemsUseCase(ref.read(vocabularyRepositoryProvider)));
final lookupDictionaryUseCaseProvider = Provider(
    (ref) => LookupDictionaryUseCase(ref.read(vocabularyRepositoryProvider)));
final createItemUseCaseProvider = Provider(
    (ref) => CreateItemUseCase(ref.read(vocabularyRepositoryProvider)));
final deleteItemUseCaseProvider = Provider(
    (ref) => DeleteItemUseCase(ref.read(vocabularyRepositoryProvider)));

// ---- Ôn tập ----
final reviewRepositoryProvider = Provider<ReviewRepository>((ref) =>
    ReviewRepositoryImpl(ReviewRemoteDataSource(ref.read(apiClientProvider))));

final startReviewUseCaseProvider =
    Provider((ref) => StartReviewUseCase(ref.read(reviewRepositoryProvider)));
final saveReviewResultUseCaseProvider = Provider(
    (ref) => SaveReviewResultUseCase(ref.read(reviewRepositoryProvider)));
final getHintUseCaseProvider =
    Provider((ref) => GetHintUseCase(ref.read(reviewRepositoryProvider)));
final finishReviewUseCaseProvider =
    Provider((ref) => FinishReviewUseCase(ref.read(reviewRepositoryProvider)));
