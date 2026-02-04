import "package:audio_service/audio_service.dart";
import "package:music_player/services/audio_player.dart";
import "package:just_audio/just_audio.dart" as just_audio;
// import "package:music_player/services/permissions.dart";
import "package:music_player/logs/log.dart";

final logger = Logs.logger;

const STEP_FORWARD_BACKWARD = Duration(seconds: 10);

class AudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  final audioPlayer = AudioPlayer();
  AudioHandler() {
    audioPlayer.loadPlaylist();
    print("moved on");
    print("==================================");

    audioPlayer.audioPlayer.shuffleModeEnabledStream.listen((shuffle) {
      playbackState.add(
        playbackState.value.copyWith(
          shuffleMode: <bool, AudioServiceShuffleMode>{
            true: AudioServiceShuffleMode.all,
            false: AudioServiceShuffleMode.none,
          }[audioPlayer.audioPlayer.shuffleModeEnabled]!,
          controls: <MediaControl>[
            MediaControl.skipToPrevious,
            if (audioPlayer.audioPlayer.playing)
              MediaControl.pause
            else
              MediaControl.play,
            MediaControl.skipToNext,

            MediaControl.custom(
              androidIcon: "drawable/ic_sleep",
              label: "shuffle",
              name: "shuffle",
            ),

            MediaControl.custom(
              androidIcon: audioPlayer.audioPlayer.shuffleModeEnabled
                  ? "drawable/ic_shuffle_on"
                  : "drawable/ic_shuffle_off",
              label: audioPlayer.audioPlayer.shuffleModeEnabled
                  ? "Shuffle On"
                  : "Shuffle Off",
              name: "shuffle",
            ),
          ],
        ),
      );
    });

    audioPlayer.audioPlayer.playbackEventStream.listen((
      just_audio.PlaybackEvent event,
    ) {
      playbackState.add(
        playbackState.value.copyWith(
          processingState: _mapProcessingState(
            audioPlayer.audioPlayer.processingState,
          ),
          controls: [
            MediaControl.skipToPrevious,
            if (audioPlayer.audioPlayer.playing)
              MediaControl.pause
            else
              MediaControl.play,
            MediaControl.skipToNext,

            MediaControl.custom(
              androidIcon: "drawable/ic_sleep",
              label: "shuffle",
              name: "shuffle",
            ),

            MediaControl.custom(
              androidIcon: audioPlayer.audioPlayer.shuffleModeEnabled
                  ? "drawable/ic_shuffle_on"
                  : "drawable/ic_shuffle_off",
              label: audioPlayer.audioPlayer.shuffleModeEnabled
                  ? "Shuffle On"
                  : "Shuffle Off",
              name: "shuffle",
            ),
          ],
          queueIndex: event.currentIndex,
          systemActions: <MediaAction>{
            MediaAction.skipToNext,
            MediaAction.skipToPrevious,
            MediaAction.pause,
            MediaAction.play,
            MediaAction.stop,
            MediaAction.seek,
            MediaAction.seekForward,
            MediaAction.seekBackward,
            // MediaAction.playFromSearch,
            MediaAction.setRepeatMode,
            MediaAction.skipToQueueItem,
          },
          playing: audioPlayer.audioPlayer.playing,
          updatePosition: audioPlayer.audioPlayer.position,
          speed: audioPlayer.audioPlayer.speed,
          bufferedPosition: audioPlayer.audioPlayer.bufferedPosition,
        ),
      );
    });

    audioPlayer.audioPlayer.sequenceStateStream.listen((sequence) {
      final currentSource = sequence.currentSource;
      final item = currentSource?.tag == null
          ? null
          : currentSource!.tag as MediaItem;
      mediaItem.add(item);
    });
  }

  AudioProcessingState _mapProcessingState(just_audio.ProcessingState ps) {
    switch (ps) {
      case just_audio.ProcessingState.idle:
        return AudioProcessingState.idle;
      case just_audio.ProcessingState.loading:
        return AudioProcessingState.loading;
      case just_audio.ProcessingState.buffering:
        return AudioProcessingState.buffering;
      case just_audio.ProcessingState.ready:
        return AudioProcessingState.ready;
      case just_audio.ProcessingState.completed:
        return AudioProcessingState.completed;
      // default:
      //   return AudioProcessingState.idle;
    }
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    await audioPlayer.setLoop(
      repeatMode == AudioServiceRepeatMode.none ? true : false,
    );
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async =>
      await audioPlayer.shuffle(
        shuffleMode == AudioServiceShuffleMode.all ? true : false,
      );

  @override
  Future<void> skipToNext() async => await audioPlayer.playNextAlbum();

  @override
  Future<void> skipToPrevious() async => await audioPlayer.playPreviousAlbum();

  @override
  Future<void> play() async => await audioPlayer.play();

  @override
  Future<void> pause() async => await audioPlayer.pause();

  @override
  Future<void> stop() async => await audioPlayer.stop();

  @override
  Future<void> seek(Duration position) async {
    // logger.i("Seeking from ${audioPlayer.audioPlayer.position}");
    await audioPlayer.seek(position);
  }

  @override
  Future<void> skipToQueueItem(int index) async =>
      await audioPlayer.playByIndex(index);

  @override
  Future<void> seekForward(bool begin) async =>
      await audioPlayer.seekForward(STEP_FORWARD_BACKWARD);

  @override
  Future<void> seekBackward(bool begin) async =>
      await audioPlayer.seekBackward(STEP_FORWARD_BACKWARD);

  @override
  Future<void> customAction(String name, [Map<String, dynamic>? extras]) async {
    if (name == 'shuffle') {
      final enabled = !audioPlayer.audioPlayer.shuffleModeEnabled;

      if (enabled) {
        await audioPlayer.shuffle(true);
      } else {
        await audioPlayer.shuffle(false);
      }
    }
  }
}
