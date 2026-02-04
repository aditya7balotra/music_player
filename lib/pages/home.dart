// import 'package:content_resolver/content_resolver.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:music_player/pages/music.dart';
import 'package:music_player/services/albums.dart';
// import 'package:just_audio/just_audio.dart';
import 'package:music_player/services/audio_player.dart' as audio_player;
// import 'package:music_player/services/background_service.dart';
import 'package:provider/provider.dart';
import "package:on_audio_query_pluse/on_audio_query.dart";
import "package:audio_service/audio_service.dart" as audio_service;

class HomePage extends StatefulWidget {
  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  final sheetController = DraggableScrollableController();
  final controller = TextEditingController();
  bool expanded = false;

  List<AlbumItem> queues = Albums.albumItems;

  Future<void> showMusic() async {
    await showModalBottomSheet(
      // useRootNavigator: true,
      enableDrag: false,
      isScrollControlled: true,
      useSafeArea: true,

      context: context,
      builder: (_) {
        return MusicPage();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final audioHandler = context.read<audio_service.AudioHandler>();
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },

      child: Scaffold(
        resizeToAvoidBottomInset: false,
        appBar: AppBar(title: Text("My music library"), centerTitle: true),
        body: Container(
          padding: EdgeInsets.all(12),
          child: Column(
            spacing: 8,
            children: [
              TextField(
                onChanged: (query) {
                  String query = controller.text.toString();
                  queues = Albums.searchAlbumItems(query);
                  setState(() {});
                },
                controller: controller,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: "Looking for...",
                  suffixIcon: Icon(Icons.search),
                ),
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Track Queue",
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  StreamBuilder<bool?>(
                    stream: audio_player.AudioPlayer.shuffleStatusStream,
                    initialData: false,
                    builder: (_, snapshot) {
                      return IconButton(
                        onPressed: () {
                          audioHandler.setShuffleMode(
                            snapshot.data == true
                                ? audio_service.AudioServiceShuffleMode.none
                                : audio_service.AudioServiceShuffleMode.all,
                          );
                        },
                        icon: snapshot.data == true
                            ? Icon(Icons.shuffle_on, size: 28)
                            : Icon(Icons.shuffle, size: 28),
                      );
                    },
                  ),
                ],
              ),

              StreamBuilder(
                stream: audio_player.AudioPlayer.isPlayingStream,
                builder: (_, playingSnapShot) {
                  return StreamBuilder(
                    stream: audio_player.AudioPlayer.getCurrentIndexStream,
                    builder: (_, indexSnapShot) {
                      return Expanded(
                        child: ListView.builder(
                          itemCount: queues.length,
                          itemBuilder: (_, itemind) {
                            return InkWell(
                              onTap: () {
                                audioHandler.skipToQueueItem(
                                  Albums.idToIndex(queues[itemind].id)!,
                                );
                                audioHandler.play();
                              },
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: QueryArtworkWidget(
                                    id: int.parse(queues[itemind].id),
                                    type: ArtworkType.AUDIO,
                                    nullArtworkWidget: Icon(Icons.music_note),
                                  ),
                                ),
                                title: Text(
                                  queues[itemind].title,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                subtitle: Text(
                                  queues[itemind].artist,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                                trailing:
                                    (audio_player.AudioPlayer.getCurrentIndex ==
                                            itemind) &&
                                        (playingSnapShot.data ?? false)
                                    ? Lottie.asset(
                                        delegates: LottieDelegates(
                                          values: [
                                            ValueDelegate.color(
                                              ['**'], // wildcard → all layers
                                              value: Colors.white,
                                            ),
                                          ],
                                        ),
                                        "assets/playing.json",
                                        // fit: BoxFit.cover,
                                        repeat: true,
                                      )
                                    : null,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
              GestureDetector(
                onTap: () async {
                  await showMusic();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black,
                    border: BoxBorder.fromLTRB(
                      top: BorderSide(color: Colors.grey),
                    ),
                  ),

                  padding: EdgeInsets.only(right: 12, left: 12),

                  child: Row(
                    spacing: 12,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    // mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.music_note, color: Colors.white, size: 32),
                      Expanded(
                        child: StreamBuilder(
                          stream:
                              audio_player.AudioPlayer.getCurrentIndexStream,
                          builder: (_, currentIndexshot) {
                            return currentIndexshot.data != null
                                ? Column(
                                    // mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        Albums
                                            .albumItems[audio_player
                                                .AudioPlayer
                                                .getCurrentIndex]
                                            .title,
                                        style: TextStyle(color: Colors.white),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        Albums
                                            .albumItems[audio_player
                                                .AudioPlayer
                                                .getCurrentIndex]
                                            .artist,
                                        style: TextStyle(color: Colors.white),
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 1,
                                      ),
                                    ],
                                  )
                                : SizedBox();
                          },
                        ),
                      ),
                      StreamBuilder(
                        stream: audio_player.AudioPlayer.isPlayingStream,
                        builder: (_, playStatusSnapshot) {
                          if (playStatusSnapshot.data == true) {
                            return IconButton(
                              icon: Icon(Icons.pause, size: 32),
                              onPressed: () {
                                audioHandler.pause();
                              },
                            );
                          } else {
                            return IconButton(
                              icon: Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 32,
                              ),
                              onPressed: () {
                                audioHandler.play();
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  // : Text('looks like you need something else'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
