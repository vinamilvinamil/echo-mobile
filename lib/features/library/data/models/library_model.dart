import '../../domain/entities/library_item.dart';

class LibraryModel {
  static LibraryItem fromJson(Map<String, dynamic> j) {
    final v = (j['video'] as Map<String, dynamic>?) ?? const {};
    return LibraryItem(
      userVideoId: j['user_video_id'] as String,
      title: (v['title'] ?? 'Video') as String,
      channel: (v['channel'] ?? '') as String,
      thumbnailUrl: v['thumbnail_url'] as String?,
      level: (v['level'] ?? '') as String,
      status: j['status'] as String,
      progressPct: (j['progress_pct'] as num).toInt(),
    );
  }
}
