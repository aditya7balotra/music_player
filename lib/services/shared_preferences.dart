import "package:shared_preferences/shared_preferences.dart";
import "package:music_player/logs/log.dart";

final logger = Logs.logger;

late final SharedPreferences prefs;

Future<void> initPrefs() async {
  prefs = await SharedPreferences.getInstance();
}

Future<void> setAudioId(String id) async {
  await prefs.setString("id", id);
  logger.i("Set id pref : $id");
}

String? getAudioId() {
  String? id = prefs.getString("id");
  logger.i("Get id prefs: $id");
  return id;
}
