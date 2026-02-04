import 'dart:typed_data';
import "package:music_player/logs/log.dart";
import 'package:content_resolver/content_resolver.dart';

final logger = Logs.logger;

class AlbumItem {
  final String id;
  final String title;
  final String artist;
  final String path;
  final String contentUri;
  final Duration duration;
  Uint8List? artByte;

  Future<void> loadImage(String uri) async {
    try {
      final Content content = await ContentResolver.resolveContent(uri);
      artByte = content.data;
      logger.i("Fetched content URI successfully");
    } catch (e) {
      logger.w("Error fetching content URI: $e");
    }
  }

  AlbumItem._({
    required this.id,
    required this.title,
    required this.artist,
    required this.path,
    required this.contentUri,
    required this.duration,
  }) {
    loadImage(contentUri);
  }

  AlbumItem.fromJson({required Map<Object?, Object?> jsonData})
    : this._(
        id: jsonData["id"] as String,
        title: jsonData["title"] as String,
        artist: jsonData["artist"] as String,
        path: jsonData["path"]! as String,
        contentUri: jsonData["artUri"] as String,
        duration: Duration(
          milliseconds: jsonData["duration"] != null
              ? jsonData["duration"] as int
              : 0,
        ),
      );
}

class Albums {
  static final List<AlbumItem> albumItems = [];

  static void addItem({required AlbumItem newAlbumItem}) {
    albumItems.add(newAlbumItem);
  }

  static List<AlbumItem> searchAlbumItems(String? searchChunk) {
    if (searchChunk == null || searchChunk.isEmpty) {
      return Albums.albumItems;
    }

    final query = searchChunk.toLowerCase();

    List<AlbumItem> searchResults = [];

    for (final item in Albums.albumItems) {
      final lowerTitle = item.title.toLowerCase();
      final lowerArtist = item.artist.toLowerCase();

      if (lowerTitle.contains(query) || lowerArtist.contains(query)) {
        searchResults.add(item);
      }
    }

    return searchResults;
  }

  static int? idToIndex(String id) {
    int? index = Albums.albumItems.indexWhere((item) {
      return item.id == id;
    });
    if (index == -1) return null;
    return index;
  }
}
