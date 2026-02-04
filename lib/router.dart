import "package:go_router/go_router.dart";
import "package:music_player/pages/home.dart";
import "package:music_player/pages/music.dart";

final router = GoRouter(
  routes: <RouteBase>[
    GoRoute(path: '/', builder: (context, state) => HomePage()),
    // GoRoute(path: '/music', builder: (context, state) => MusicPage()),
  ],
);
