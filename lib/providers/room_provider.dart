import 'dart:math';
import 'package:flutter/material.dart';
import '../models/room_model.dart';
import '../models/song_model.dart';
import '../models/track_model.dart';
import '../models/user_model.dart';
import '../services/audio_manager.dart';
import '../services/p2p_sync_service.dart';

class RoomProvider extends ChangeNotifier {
  final AudioManager audioManager = AudioManager();
  final P2PSyncService syncService = P2PSyncService();

  String currentLang = 'id';
  UserModel? currentUser;
  RoomModel room = RoomModel(roomId: '', bandName: '');
  
  String? activeSongId;
  int currentBeat = 0;
  bool isSyncing = false;
  String? lastToastMessage;
  String? lastToastType; // 'play' or 'pause'

  // Tap tempo state: map of songId -> List<DateTime>
  final Map<String, List<DateTime>> _tapTimes = {};

  RoomProvider() {
    audioManager.onBeatTick = (beat) {
      currentBeat = beat;
      notifyListeners();
    };

    audioManager.onProgressTick = (songId) {
      notifyListeners();
    };

    syncService.onMessageReceived = _handleNetworkMessage;
  }

  void setLanguage(String lang) {
    currentLang = lang;
    notifyListeners();
  }

  bool get isHost => currentUser?.isHost ?? false;
  String? get currentlyPlayingSongId => audioManager.currentlyPlayingSongId;

  // --- Host Room Creation ---
  Future<void> createRoom({
    required String bandName,
    required String userName,
    required String role,
  }) async {
    final generatedRoomId = (10000000 + Random().nextInt(90000000)).toString();
    currentUser = UserModel(
      id: 'host_${DateTime.now().millisecondsSinceEpoch}',
      name: userName,
      role: role,
      isHost: true,
    );

    room = RoomModel(
      roomId: generatedRoomId,
      bandName: bandName,
      members: [currentUser!],
      songs: [],
    );

    try {
      await syncService.startHostServer();
    } catch (e) {
      debugPrint('Local socket server start note: $e');
    }

    notifyListeners();
  }

  // --- Client Room Join ---
  Future<void> joinRoom({
    required String roomId,
    required String userName,
    required String role,
    String hostIp = '127.0.0.1',
  }) async {
    currentUser = UserModel(
      id: 'member_${DateTime.now().millisecondsSinceEpoch}',
      name: userName,
      role: role,
      isHost: false,
    );

    room = RoomModel(
      roomId: roomId,
      bandName: 'Band Session',
      members: [currentUser!],
      songs: [],
    );

    try {
      await syncService.connectToHost(hostIp);
      syncService.broadcast('CLIENT_HELLO', currentUser!.toJson());
    } catch (e) {
      debugPrint('Failed to connect to host: $e');
    }

    notifyListeners();
  }

  // --- Network Event Handling ---
  void _handleNetworkMessage(SyncMessage msg) {
    switch (msg.type) {
      case 'CLIENT_HELLO':
        if (isHost && msg.payload is Map<String, dynamic>) {
          final newUser = UserModel.fromJson(msg.payload);
          room.members.removeWhere((m) => m.id == newUser.id);
          room.members.add(newUser);
          syncService.broadcast('INIT_STATE', room.toJson());
          syncService.broadcast('MEMBERS_UPDATE', room.members.map((m) => m.toJson()).toList());
          showToast('${newUser.name} (${newUser.role}) bergabung ke room!', 'play');
          notifyListeners();
        }
        break;

      case 'INIT_STATE':
        if (!isHost && msg.payload is Map<String, dynamic>) {
          room = RoomModel.fromJson(msg.payload);
          if (room.songs.isNotEmpty) {
            activeSongId = room.songs.first.id;
          }
          notifyListeners();
        }
        break;

      case 'MEMBERS_UPDATE':
        if (msg.payload is List) {
          room.members = (msg.payload as List)
              .map((m) => UserModel.fromJson(m as Map<String, dynamic>))
              .toList();
          notifyListeners();
        }
        break;

      case 'ADD_SONG':
        if (msg.payload is Map<String, dynamic>) {
          final song = SongModel.fromJson(msg.payload);
          room.songs.add(song);
          activeSongId = song.id;
          notifyListeners();
        }
        break;

      case 'ADD_TRACK':
        if (msg.payload is Map<String, dynamic>) {
          final songId = msg.payload['songId'] as String;
          final trackData = msg.payload['track'] as Map<String, dynamic>;
          final song = room.songs.firstWhere((s) => s.id == songId);
          song.tracks.add(TrackModel.fromJson(trackData));
          notifyListeners();
        }
        break;

      case 'REMOVE_TRACK':
        if (msg.payload is Map<String, dynamic>) {
          final songId = msg.payload['songId'] as String;
          final trackId = msg.payload['trackId'] as String;
          final song = room.songs.firstWhere((s) => s.id == songId);
          song.tracks.removeWhere((t) => t.id == trackId);
          notifyListeners();
        }
        break;

      case 'SYNC_BPM':
        if (msg.payload is Map<String, dynamic>) {
          final songId = msg.payload['songId'] as String;
          final bpm = msg.payload['bpm'] as int;
          final song = room.songs.firstWhere((s) => s.id == songId);
          song.bpm = bpm;
          audioManager.updateBpm(song, bpm);
          notifyListeners();
        }
        break;

      case 'PLAY':
        if (msg.payload is Map<String, dynamic>) {
          final songId = msg.payload['songId'] as String;
          final song = room.songs.firstWhere((s) => s.id == songId);
          activeSongId = songId;
          audioManager.playSong(song);
          final userName = msg.payload['userName'] ?? 'Member';
          final userRole = msg.payload['userRole'] ?? '';
          showToast('$userName ($userRole) memulai sesi', 'play');
          notifyListeners();
        }
        break;

      case 'PAUSE':
        if (msg.payload is Map<String, dynamic>) {
          final songId = msg.payload['songId'] as String;
          audioManager.pauseSong(songId);
          final userName = msg.payload['userName'] ?? 'Member';
          final userRole = msg.payload['userRole'] ?? '';
          showToast('$userName ($userRole) menjeda sesi', 'pause');
          notifyListeners();
        }
        break;

      case 'SEEK':
        if (msg.payload is Map<String, dynamic>) {
          final songId = msg.payload['songId'] as String;
          final seconds = (msg.payload['time'] as num).toDouble();
          final song = room.songs.firstWhere((s) => s.id == songId);
          audioManager.seek(song, Duration(milliseconds: (seconds * 1000).toInt()));
          notifyListeners();
        }
        break;
    }
  }

  // --- User Actions ---
  void addSong(String title) {
    final newSong = SongModel(
      id: 'song_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      bpm: 120,
      originalBpm: 120,
    );
    room.songs.add(newSong);
    activeSongId = newSong.id;
    syncService.broadcast('ADD_SONG', newSong.toJson());
    notifyListeners();
  }

  void addTrackToSong(String songId, String trackName, String filePath) {
    final track = TrackModel(
      id: 'track_${DateTime.now().millisecondsSinceEpoch}',
      name: trackName,
      filePath: filePath,
    );

    final song = room.songs.firstWhere((s) => s.id == songId);
    song.tracks.add(track);
    audioManager.prepareTrack(track);

    syncService.broadcast('ADD_TRACK', {
      'songId': songId,
      'track': track.toJson(),
    });

    notifyListeners();
  }

  void removeTrack(String songId, String trackId) {
    final song = room.songs.firstWhere((s) => s.id == songId);
    song.tracks.removeWhere((t) => t.id == trackId);
    syncService.broadcast('REMOVE_TRACK', {
      'songId': songId,
      'trackId': trackId,
    });
    notifyListeners();
  }

  void togglePlayPause(SongModel song) {
    final isPlaying = currentlyPlayingSongId == song.id;
    final payload = {
      'songId': song.id,
      'userName': currentUser?.name ?? 'Me',
      'userRole': currentUser?.role ?? 'Host',
      'serverTimestamp': DateTime.now().millisecondsSinceEpoch,
    };

    if (isPlaying) {
      audioManager.pauseSong(song.id);
      showToast('You (${currentUser?.role}) paused the session', 'pause');
      syncService.broadcast('PAUSE', payload);
    } else {
      activeSongId = song.id;
      audioManager.playSong(song);
      showToast('You (${currentUser?.role}) started the session', 'play');
      syncService.broadcast('PLAY', payload);
    }
    notifyListeners();
  }

  void updateBpm(String songId, int newBpm) {
    int clamped = newBpm.clamp(30, 300);
    final song = room.songs.firstWhere((s) => s.id == songId);
    song.bpm = clamped;
    audioManager.updateBpm(song, clamped);

    syncService.broadcast('SYNC_BPM', {
      'songId': songId,
      'bpm': clamped,
    });
    notifyListeners();
  }

  void tapTempo(String songId) {
    final now = DateTime.now();
    _tapTimes.putIfAbsent(songId, () => []);
    final times = _tapTimes[songId]!;

    if (times.isNotEmpty && now.difference(times.last).inSeconds > 2) {
      times.clear();
    }

    times.add(now);
    if (times.length > 4) {
      times.removeAt(0);
    }

    if (times.length >= 2) {
      int totalInterval = 0;
      for (int i = 1; i < times.length; i++) {
        totalInterval += times[i].difference(times[i - 1]).inMilliseconds;
      }
      final avgInterval = totalInterval / (times.length - 1);
      final calculatedBpm = (60000 / avgInterval).round();
      updateBpm(songId, calculatedBpm);
    }
  }

  void seek(SongModel song, double percent) {
    final totalDuration = song.maxDuration;
    if (totalDuration > Duration.zero) {
      final target = Duration(milliseconds: (totalDuration.inMilliseconds * percent).toInt());
      audioManager.seek(song, target);
      syncService.broadcast('SEEK', {
        'songId': song.id,
        'time': target.inMilliseconds / 1000.0,
      });
      notifyListeners();
    }
  }

  void setTrackVolume(TrackModel track, double volume) {
    audioManager.setTrackVolume(track, volume);
    notifyListeners();
  }

  void toggleTrackMute(TrackModel track) {
    audioManager.toggleMute(track);
    notifyListeners();
  }

  void showToast(String message, String type) {
    lastToastMessage = message;
    lastToastType = type;
    notifyListeners();

    Future.delayed(const Duration(seconds: 3), () {
      if (lastToastMessage == message) {
        lastToastMessage = null;
        lastToastType = null;
        notifyListeners();
      }
    });
  }

  void leaveRoom() {
    audioManager.pauseSong(currentlyPlayingSongId ?? '');
    syncService.disconnect();
    currentUser = null;
    room = RoomModel(roomId: '', bandName: '');
    activeSongId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    audioManager.dispose();
    syncService.disconnect();
    super.dispose();
  }
}
