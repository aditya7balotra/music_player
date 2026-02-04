import "package:flutter/material.dart";
import "package:music_player/router.dart";
import "package:music_player/services/background_service.dart" as background;
import "package:audio_service/audio_service.dart";
import "package:music_player/services/shared_preferences.dart";
import "package:provider/provider.dart";
import "package:music_player/theme/app_theme.dart";

void main() async {
  final AudioHandler audioHandler = await inititals();
  runApp(Provider<AudioHandler>.value(value: audioHandler, child: MyApp()));
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(routerConfig: router, theme: AppTheme.theme);
  }
}

Future<AudioHandler> inititals() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initPrefs();

  final audioHandler = await AudioService.init(
    builder: () => background.AudioHandler(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'com.mycompany.myapp.channel.audio',
      androidNotificationChannelName: 'Music playback',
    ),
  );

  return audioHandler;
}
