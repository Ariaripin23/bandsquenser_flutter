import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import '../models/song_model.dart';
import '../models/track_model.dart';

class AudioManager {
  // Map of trackId -> AudioPlayer
  final Map<String, AudioPlayer> _players = {};

  String? _currentlyPlayingSongId;
  String? get currentlyPlayingSongId => _currentlyPlayingSongId;

  Timer? _beatTimer;
  int _currentBeat = 0;
  int get currentBeat => _currentBeat;

  // Callbacks
  Function(int beat)? onBeatTick;
  Function(String songId)? onProgressTick;
  Function(String songId)? onSongEnded;

  AudioPlayer _getOrCreatePlayer(TrackModel track) {
    if (!_players.containsKey(track.id)) {
      final player = AudioPlayer();
      player.setReleaseMode(ReleaseMode.stop);

      player.onDurationChanged.listen((dur) {
        track.duration = dur;
      });

      player.onPositionChanged.listen((pos) {
        track.position = pos;
      });

      player.onPlayerComplete.listen((_) {
        // Handle completion
      });

      _players[track.id] = player;
    }
    return _players[track.id]!;
  }

  Future<void> prepareTrack(TrackModel track) async {
    final player = _getOrCreatePlayer(track);
    if (track.filePath != null) {
      await player.setSourceDeviceFile(track.filePath!);
    } else if (track.remoteUrl != null) {
      await player.setSourceUrl(track.remoteUrl!);
    }
    await player.setVolume(track.isMuted ? 0.0 : track.volume);
  }

  Future<void> playSong(SongModel song, {Duration startPosition = Duration.zero}) async {
    // If another song was playing, pause it first
    if (_currentlyPlayingSongId != null && _currentlyPlayingSongId != song.id) {
      await pauseSong(_currentlyPlayingSongId!);
    }

    _currentlyPlayingSongId = song.id;
    final double playbackRate = song.bpm / (song.originalBpm > 0 ? song.originalBpm : 120);

    for (final track in song.tracks) {
      final player = _getOrCreatePlayer(track);
      
      // Load source if not ready
      if (track.filePath != null) {
        await player.setSourceDeviceFile(track.filePath!);
      } else if (track.remoteUrl != null) {
        await player.setSourceUrl(track.remoteUrl!);
      }

      await player.setVolume(track.isMuted ? 0.0 : track.volume);
      await player.setPlaybackRate(playbackRate);
      if (startPosition > Duration.zero) {
        await player.seek(startPosition);
      }
      await player.resume();
    }

    _startBeatSync(song);
  }

  Future<void> pauseSong(String songId) async {
    _beatTimer?.cancel();
    _beatTimer = null;

    if (_currentlyPlayingSongId == songId) {
      _currentlyPlayingSongId = null;
    }

    for (final player in _players.values) {
      await player.pause();
    }

    _currentBeat = 0;
    onBeatTick?.call(_currentBeat);
  }

  Future<void> seek(SongModel song, Duration targetPosition) async {
    for (final track in song.tracks) {
      final player = _players[track.id];
      if (player != null) {
        await player.seek(targetPosition);
        track.position = targetPosition;
      }
    }
    onProgressTick?.call(song.id);
  }

  Future<void> setTrackVolume(TrackModel track, double volume) async {
    track.volume = volume;
    final player = _players[track.id];
    if (player != null) {
      await player.setVolume(track.isMuted ? 0.0 : volume);
    }
  }

  Future<void> toggleMute(TrackModel track) async {
    track.isMuted = !track.isMuted;
    final player = _players[track.id];
    if (player != null) {
      await player.setVolume(track.isMuted ? 0.0 : track.volume);
    }
  }

  Future<void> updateBpm(SongModel song, int newBpm) async {
    song.bpm = newBpm;
    final double playbackRate = song.bpm / (song.originalBpm > 0 ? song.originalBpm : 120);
    for (final track in song.tracks) {
      final player = _players[track.id];
      if (player != null) {
        await player.setPlaybackRate(playbackRate);
      }
    }
  }

  void _startBeatSync(SongModel song) {
    _beatTimer?.cancel();
    
    // Smooth 50ms interval matching original app.js
    _beatTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_currentlyPlayingSongId != song.id) {
        timer.cancel();
        return;
      }

      Duration maxPosition = Duration.zero;
      for (final track in song.tracks) {
        if (track.position > maxPosition) {
          maxPosition = track.position;
        }
      }

      final double origBpm = song.originalBpm > 0 ? song.originalBpm.toDouble() : 120.0;
      final double offset = song.offset;
      double secondsElapsed = (maxPosition.inMilliseconds / 1000.0) - offset;
      if (secondsElapsed < 0) secondsElapsed = 0;

      // 1 minute = origBpm beats => 1 second = origBpm / 60 beats
      final int totalBeats = (secondsElapsed * (origBpm / 60.0)).floor();
      final int newBeat = totalBeats % 8; // 8-step beat visualizer

      if (newBeat != _currentBeat) {
        _currentBeat = newBeat;
        onBeatTick?.call(_currentBeat);
      }

      onProgressTick?.call(song.id);
    });
  }

  void dispose() {
    _beatTimer?.cancel();
    for (final player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }
}
