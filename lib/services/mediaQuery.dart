import "package:flutter/services.dart";
import "package:music_player/logs/log.dart";
// import "package:permission_handler/permission_handler.dart";
import "package:music_player/services/permissions.dart";
import 'package:music_player/services/albums.dart';
// import "package:permission_handler/permission_handler.dart";

final logger = Logs.logger;

class AudioQuery {
  static bool audioLoaded = false;
  static int totalSongs = 0;

  static final _permissions = Permissions();

  AudioQuery();
  static const platform = MethodChannel('com.music_player.audio/query');

  static Future<void> fetchSongs() async {
    if (!(await _permissions.permissionsStatus)) {
      logger.i("Asking for permissions: audio and notification");
      await _permissions.askPermissions();
    }

    if (await _permissions.permissionsStatus) {
      logger.i("Fetching songs");
      try {
        // This will return a list of maps
        final List<dynamic> result = await platform.invokeMethod(
          'getAudioFiles',
        );

        totalSongs = result.length;

        for (Map<Object?, Object?> item in result) {
          Albums.addItem(newAlbumItem: AlbumItem.fromJson(jsonData: item));
        }

        audioLoaded = true;
        logger.i("Album prepared with $totalSongs albumitems");
      } on PlatformException catch (e) {
        logger.e(e.message);
      }
    } else {
      logger.i("Permission not granted. Cannot fetch music. :(");
    }
  }
}
