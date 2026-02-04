import "package:flutter/material.dart";
import "package:on_audio_query_pluse/on_audio_query.dart";
import "package:music_player/services/albums.dart";
import "package:music_player/services/audio_player.dart" as audio_player;

class RotatingIcon extends StatefulWidget {
  const RotatingIcon({super.key});

  @override
  State<RotatingIcon> createState() => _RotatingIconState();
}

class _RotatingIconState extends State<RotatingIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // speed
    )..repeat(); // 🔁 infinite rotation
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, child) {
        return Transform.rotate(
          angle: _controller.value * 2 * 3.1415926535, // 0 → 2π
          child: child,
        );
      },
      child: QueryArtworkWidget(
        id: int.parse(
          Albums.albumItems[audio_player.AudioPlayer.getCurrentIndex].id,
        ),
        type: ArtworkType.AUDIO,

        nullArtworkWidget: Icon(Icons.music_note),
      ),
    );
  }
}
