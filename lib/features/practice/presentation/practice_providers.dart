import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../di/providers.dart';
import '../domain/entities/practice.dart';

final practiceProvider = FutureProvider.autoDispose.family<PracticeData, String>(
  (ref, uvId) => ref.watch(getPracticeUseCaseProvider)(uvId),
);

