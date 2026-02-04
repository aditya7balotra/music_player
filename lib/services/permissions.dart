import "package:logger/logger.dart";
import "package:permission_handler/permission_handler.dart";
import "package:music_player/logs/log.dart";
import "package:device_info_plus/device_info_plus.dart";

final Logger logger = Logs.logger;

class Permissions {
  Future<bool> get permissionsStatus async {
    return ((await audioPermissionStatus == PermissionStatus.granted) &&
        (await notificatinoPermissionStatus == PermissionStatus.granted) &&
        (await photosPermissionStatus == PermissionStatus.granted));
  }

  Future<PermissionStatus> get photosPermissionStatus async {
    PermissionStatus status = await Permission.photos.status;
    logger.i("Photos Permission: $status");
    return status;
  }

  Future<PermissionStatus> get audioPermissionStatus async {
    PermissionStatus status = await Permission.audio.status;
    logger.i("Audio status: $status");
    return status;
  }

  Future<PermissionStatus> get notificatinoPermissionStatus async {
    PermissionStatus status = await Permission.notification.status;
    logger.i("Permission  status: $status");
    return status;
  }

  Future<void> requestImagePermission() async {
    logger.wtf("asking for photos");
    PermissionStatus status = await Permission.photos.status;
    if (status != PermissionStatus.granted) {
      status = await Permission.photos.request();
    }

    if (status.isGranted) {
      logger.i("Photos permission granted");
    } else if (status.isPermanentlyDenied) {
      logger.i("permission permanently denied, opening settings");
      openAppSettings();
    } else {
      logger.i("Permission denied");
    }
  }

  Future<void> requestNotificationPermission() async {
    PermissionStatus status = await notificatinoPermissionStatus;
    if (status != PermissionStatus.granted) {
      status = await Permission.notification.request();
    }

    if (status.isGranted) {
      logger.i("Notifcation permission granted");
    } else if (status.isPermanentlyDenied) {
      logger.i("permission permanently denied, opening settings");
      openAppSettings();
    } else {
      logger.i("Permission denied");
    }
  }

  Future<void> requestAudioPermission() async {
    PermissionStatus status = await audioPermissionStatus;
    if (status != PermissionStatus.granted) {
      final androidInfo = await DeviceInfoPlugin().androidInfo;

      logger.t(androidInfo);

      if (androidInfo.version.sdkInt >= 33) {
        // Android 13+ requires specific media permission
        status = await Permission.audio.request();
      } else {
        // Older Androids use general storage permission
        status = await Permission.storage.request();
      }

      if (status.isGranted) {
        logger.i("Permission granted");
      } else if (status.isPermanentlyDenied) {
        logger.i("permission denied");
        openAppSettings();
      } else {
        logger.i("Permission denied by user");
      }
    }
  }

  Future<void> askPermissions() async {
    await requestAudioPermission();
    await requestNotificationPermission();
    await requestImagePermission();
  }
}
