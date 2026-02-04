import "package:just_audio/just_audio.dart" as audioPlayerService;
import "package:music_player/services/albums.dart";
import "package:music_player/logs/log.dart";
import "package:audio_service/audio_service.dart";
import "package:music_player/services/mediaQuery.dart";
import "package:music_player/services/shared_preferences.dart";

final logger = Logs.logger;

class AudioPlayer {
  AudioPlayer() {
    audioPlayer.currentIndexStream.listen((index) {
      if (index == null) return;
      MediaItem item = playlist[index].tag as MediaItem;
      String id = item.id;
      setAudioId(id);
    });

    defaults();
  }

  Future<void> defaults() async {
    await setLoop(true);
    await shuffle(false);
  }

  static List<audioPlayerService.UriAudioSource> playlist = [];
  static final _audioPlayer = audioPlayerService.AudioPlayer();
  static get getCurrentIndex => _audioPlayer.currentIndex;
  static final getCurrentIndexStream = _audioPlayer.currentIndexStream;
  static get isPlaying => _audioPlayer.playing;
  static final isPlayingStream = _audioPlayer.playingStream;

  bool _isPlaylistLoaded = false;
  bool get isPlaylistLoaded => _isPlaylistLoaded;
  static Stream<bool> get shuffleStatusStream =>
      _audioPlayer.shuffleModeEnabledStream;
  Stream<Duration?> get getTotalDurationStream => _audioPlayer.durationStream;
  static Stream<Duration> get getCurrentPositionStream =>
      _audioPlayer.positionStream;
  static Stream<audioPlayerService.LoopMode> get loopStatus =>
      _audioPlayer.loopModeStream;

  set isPlaylistLoaded(bool newStatus) {
    logger.i("Playlist loading status: $newStatus");
    _isPlaylistLoaded = newStatus;
  }

  audioPlayerService.AudioPlayer get audioPlayer => _audioPlayer;

  Future<bool> loadPlaylist() async {
    logger.i("Loading playlist...");
    await AudioQuery.fetchSongs();

    if (AudioQuery.audioLoaded) {
      playlist = <audioPlayerService.UriAudioSource>[
        for (AlbumItem item in Albums.albumItems)
          audioPlayerService.AudioSource.uri(
            Uri.parse(item.path),
            tag: MediaItem(
              id: item.id,
              title: item.title,
              artist: item.artist,
              artUri: Uri.parse(item.contentUri),
              duration: item.duration,
            ),
          ),
      ];

      await _audioPlayer.setAudioSources(
        playlist,
        initialIndex: getAudioId() == null
            ? null
            : Albums.idToIndex(getAudioId()!),
        initialPosition: Duration.zero,
      );
      isPlaylistLoaded = true;
      logger.i("Playlist initialized");
      return true;
    } else {
      logger.i("Playlist initialisation failed");
      return false;
    }
  }

  Future<void> play() async {
    await _audioPlayer.play();
    logger.i("Play: ${_audioPlayer.currentIndex}");
  }

  Future<void> pause() async {
    await _audioPlayer.pause();
    logger.i("Pause: ${_audioPlayer.currentIndex}");
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    logger.i("Service stopped");
  }

  Future<void> setSpeed(double speedFactor) async {
    await _audioPlayer.setSpeed(speedFactor);
    logger.i("Update speed: $speedFactor");
  }

  Future<void> setLoop(bool doLoop) async {
    await audioPlayer.setLoopMode(
      doLoop
          ? audioPlayerService.LoopMode.all
          : audioPlayerService.LoopMode.off,
    );
    logger.i("Loop mode: $doLoop");
  }

  Future<void> playNextAlbum() async {
    logger.i("Play next from: ${_audioPlayer.currentIndex}");
    await _audioPlayer.seekToNext();
    logger.i("Play next to: ${_audioPlayer.currentIndex}");
  }

  Future<void> playPreviousAlbum() async {
    logger.i("Play previous from: ${_audioPlayer.currentIndex}");
    await _audioPlayer.seekToPrevious();
    logger.i("Play previous to: ${_audioPlayer.currentIndex}");
  }

  Future<void> playByIndex(int index) async {
    await _audioPlayer.seek(Duration(seconds: 0), index: index);
    logger.i("Play index: $index");
  }

  Future<void> seek(Duration newDuration) async {
    logger.i("Seeking from ${_audioPlayer.position}");
    await _audioPlayer.seek(newDuration);
    logger.i("Seeking to ${_audioPlayer.position}");
  }

  Future<void> shuffle(bool enable) async {
    if (enable) {
      _audioPlayer.shuffle();
      logger.i("albums shuffled");
    }

    _audioPlayer.setShuffleModeEnabled(enable);
    logger.i("Shuffle mode: $enable");
  }

  Future<void> seekForward(Duration step) async {
    logger.i("Seek forward from: ${_audioPlayer.position}");
    await seek(_audioPlayer.position + step);
    logger.i("Seek forward to: ${_audioPlayer.position}");
  }

  Future<void> seekBackward(Duration step) async {
    logger.i("Seek backward form: ${_audioPlayer.position}");
    await seek(_audioPlayer.position - step);
    logger.i("Seek backward to: ${_audioPlayer.position}");
  }
}
