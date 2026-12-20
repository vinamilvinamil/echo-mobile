class LibraryItem {
  const LibraryItem({
    required this.userVideoId,
    required this.title,
    required this.channel,
    required this.thumbnailUrl,
    required this.level,
    required this.status,
    required this.progressPct,
  });
  final String userVideoId;
  final String title;
  final String channel;
  final String? thumbnailUrl;
  final String level;
  final String status;
  final int progressPct;
}
