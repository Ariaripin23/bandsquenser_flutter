import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../models/user_model.dart';

enum SyncEventType {
  clientHello,
  initState,
  membersUpdate,
  addSong,
  addTrack,
  removeTrack,
  syncBpm,
  syncOffset,
  seek,
  play,
  pause,
  clockSync,
}

class SyncMessage {
  final String type;
  final dynamic payload;

  SyncMessage({required this.type, required this.payload});

  Map<String, dynamic> toJson() => {'type': type, 'payload': payload};

  factory SyncMessage.fromJson(Map<String, dynamic> json) => SyncMessage(
        type: json['type'] as String,
        payload: json['payload'],
      );
}

class P2PSyncService {
  ServerSocket? _server;
  final List<Socket> _clientSockets = [];
  Socket? _hostSocket;
  bool _isHost = false;

  Function(SyncMessage message)? onMessageReceived;
  Function(UserModel user)? onUserConnected;
  Function(String userId)? onUserDisconnected;
  Function(String error)? onError;

  bool get isHost => _isHost;
  bool get isConnected => _isHost ? (_server != null) : (_hostSocket != null);

  // Host: Start Local Server
  Future<String> startHostServer({int port = 8888}) async {
    _isHost = true;
    _server = await ServerSocket.bind(InternetAddress.anyIPv4, port);

    // Get device local IP
    String localIp = '127.0.0.1';
    final interfaces = await NetworkInterface.list();
    for (var interface in interfaces) {
      for (var addr in interface.addresses) {
        if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
          localIp = addr.address;
          break;
        }
      }
    }

    _server!.listen((socket) {
      _clientSockets.add(socket);

      socket.listen(
        (data) {
          _handleIncomingData(data, sender: socket);
        },
        onError: (e) {
          _clientSockets.remove(socket);
          onError?.call(e.toString());
        },
        onDone: () {
          _clientSockets.remove(socket);
        },
      );
    });

    return localIp;
  }

  // Client: Connect to Host
  Future<void> connectToHost(String hostAddress, {int port = 8888}) async {
    _isHost = false;
    _hostSocket = await Socket.connect(hostAddress, port, timeout: const Duration(seconds: 10));

    _hostSocket!.listen(
      (data) {
        _handleIncomingData(data);
      },
      onError: (e) {
        onError?.call('Koneksi terputus: $e');
        disconnect();
      },
      onDone: () {
        disconnect();
      },
    );
  }

  void _handleIncomingData(List<int> bytes, {Socket? sender}) {
    try {
      final text = utf8.decode(bytes);
      // Data might contain multiple JSON messages split by newline
      final lines = text.split('\n');
      for (final line in lines) {
        if (line.trim().isEmpty) continue;
        final json = jsonDecode(line);
        final message = SyncMessage.fromJson(json);

        // If Host received from a client, broadcast to all other clients
        if (_isHost && sender != null) {
          _broadcastToClients(line, exclude: sender);
        }

        onMessageReceived?.call(message);
      }
    } catch (e) {
      // JSON decode error or partial chunk
    }
  }

  void broadcast(String type, dynamic payload) {
    final msg = SyncMessage(type: type, payload: payload);
    final jsonStr = '${jsonEncode(msg.toJson())}\n';
    final bytes = utf8.encode(jsonStr);

    if (_isHost) {
      _broadcastToClients(jsonStr);
    } else {
      _hostSocket?.add(bytes);
    }
  }

  void _broadcastToClients(String jsonStr, {Socket? exclude}) {
    final bytes = utf8.encode(jsonStr.endsWith('\n') ? jsonStr : '$jsonStr\n');
    for (final client in _clientSockets) {
      if (client != exclude) {
        try {
          client.add(bytes);
        } catch (_) {}
      }
    }
  }

  void disconnect() {
    if (_isHost) {
      for (final socket in _clientSockets) {
        socket.destroy();
      }
      _clientSockets.clear();
      _server?.close();
      _server = null;
    } else {
      _hostSocket?.destroy();
      _hostSocket = null;
    }
    _isHost = false;
  }
}
