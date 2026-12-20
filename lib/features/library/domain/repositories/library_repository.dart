import '../entities/library_item.dart';

abstract interface class LibraryRepository {
  Future<List<LibraryItem>> list({int limit = 50, int offset = 0});
}
