import "package:audio_video_progress_bar/audio_video_progress_bar.dart";
import "package:flutter/material.dart";
import "package:just_audio/just_audio.dart";
import "package:music_player/services/albums.dart";
import "package:on_audio_query_pluse/on_audio_query.dart";
import "package:provider/provider.dart";
import "package:audio_service/audio_service.dart" as audio_service;
import "package:music_player/services/audio_player.dart" as audio_player;

class MusicPage extends StatelessWidget {
  // final ScrollController controller;
  // MusicPage({required this.controller});

  @override
  Widget build(BuildContext context) {
    final audioHandler = context.read<audio_service.AudioHandler>();

    return Material(
      color: Colors.black,
      child: SingleChildScrollView(
        // physics:,
        // controller: controller,
        child: Container(
          height: MediaQuery.of(context).size.height,
          padding: EdgeInsets.all(12),

          child: StreamBuilder(
            stream: audio_player.AudioPlayer.getCurrentIndexStream,
            builder: (_, snapshot) {
              return Column(
                spacing: 12,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Container(
                    height: 400,
                    alignment: Alignment.center,
                    child: QueryArtworkWidget(
                      quality: 100,
                      artworkQuality: FilterQuality.high,
                      artworkHeight: 350,
                      artworkWidth: 350,
                      size: 1000,

                      id: int.parse(
                        Albums
                            .albumItems[audio_player
                                .AudioPlayer
                                .getCurrentIndex]
                            .id,
                      ),
                      type: ArtworkType.AUDIO,
                      nullArtworkWidget: Icon(Icons.music_note),
                    ),
                  ),
                  Row(
                    spacing: 32,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              Albums
                                  .albumItems[audio_player
                                      .AudioPlayer
                                      .getCurrentIndex]
                                  .title,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                            Text(
                              Albums
                                  .albumItems[audio_player
                                      .AudioPlayer
                                      .getCurrentIndex]
                                  .artist,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.favorite_border, size: 32),
                    ],
                  ),
                  StreamBuilder(
                    stream: audio_player.AudioPlayer.getCurrentPositionStream,
                    builder: (_, posSnapshot) {
                      return ProgressBar(
                        onSeek: (duration) async {
                          await audioHandler.seek(duration);
                        },

                        baseBarColor: Colors.black,
                        progressBarColor: Colors.grey,
                        thumbColor: Colors.white,
                        thumbRadius: 10,
                        thumbGlowColor: Colors.grey,
                        thumbGlowRadius: 13,
                        progress: posSnapshot.data ?? Duration(seconds: 0),
                        total: Albums
                            .albumItems[audio_player
                                .AudioPlayer
                                .getCurrentIndex]
                            .duration,
                      );
                    },
                  ),

                  Padding(
                    padding: EdgeInsetsGeometry.only(bottom: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        StreamBuilder(
                          stream: audio_player.AudioPlayer.shuffleStatusStream,
                          builder: (_, shuffleSnapshot) {
                            return shuffleSnapshot.data!
                                ? IconButton(
                                    icon: Icon(Icons.shuffle_on, size: 42),
                                    onPressed: () async {
                                      await audioHandler.setShuffleMode(
                                        shuffleSnapshot.data!
                                            ? audio_service
                                                  .AudioServiceShuffleMode
                                                  .none
                                            : audio_service
                                                  .AudioServiceShuffleMode
                                                  .all,
                                      );
                                    },
                                  )
                                : IconButton(
                                    icon: Icon(Icons.shuffle, size: 42),
                                    onPressed: () async {
                                      await audioHandler.setShuffleMode(
                                        shuffleSnapshot.data!
                                            ? audio_service
                                                  .AudioServiceShuffleMode
                                                  .none
                                            : audio_service
                                                  .AudioServiceShuffleMode
                                                  .all,
                                      );
                                    },
                                  );
                          },
                        ),

                        IconButton(
                          icon: Icon(Icons.skip_previous, size: 42),
                          onPressed: () async {
                            await audioHandler.skipToPrevious();
                          },
                        ),

                        StreamBuilder(
                          stream: audio_player.AudioPlayer.isPlayingStream,
                          builder: (_, playStream) {
                            return playStream.data!
                                ? IconButton(
                                    icon: Icon(Icons.pause, size: 42),
                                    onPressed: () async {
                                      await audioHandler.pause();
                                    },
                                  )
                                : IconButton(
                                    icon: Icon(Icons.play_arrow, size: 42),
                                    onPressed: () async {
                                      await audioHandler.play();
                                    },
                                  );
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.skip_next, size: 42),
                          onPressed: () async {
                            await audioHandler.skipToNext();
                          },
                        ),

                        StreamBuilder(
                          stream: audio_player.AudioPlayer.loopStatus,
                          builder: (_, loopSnapshot) {
                            return loopSnapshot.data == LoopMode.one
                                ? IconButton(
                                    icon: Icon(Icons.repeat_one, size: 42),

                                    onPressed: () async {
                                      await audioHandler.setRepeatMode(
                                        audio_service
                                            .AudioServiceRepeatMode
                                            .none,
                                      );
                                    },
                                  )
                                : IconButton(
                                    icon: Icon(Icons.repeat, size: 42),
                                    onPressed: () async {
                                      await audioHandler.setRepeatMode(
                                        audio_service
                                            .AudioServiceRepeatMode
                                            .one,
                                      );
                                    },
                                  );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
