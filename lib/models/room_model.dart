import 'song_model.dart';
import 'user_model.dart';

class RoomModel {
  String roomId;
  String bandName;
  List<UserModel> members;
  List<SongModel> songs;

  RoomModel({
    required this.roomId,
    required this.bandName,
    List<UserModel>? members,
    List<SongModel>? songs,
  })  : members = members ?? [],
        songs = songs ?? [];

  Map<String, dynamic> toJson() => {
    'roomId': roomId,
    'bandName': bandName,
    'members': members.map((m) => m.toJson()).toList(),
    'songs': songs.map((s) => s.toJson()).toList(),
  };

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
    roomId: json['roomId'] as String? ?? '',
    bandName: json['bandName'] as String? ?? '',
    members: (json['members'] as List<dynamic>?)
            ?.map((m) => UserModel.fromJson(m as Map<String, dynamic>))
            .toList() ??
        [],
    songs: (json['songs'] as List<dynamic>?)
            ?.map((s) => SongModel.fromJson(s as Map<String, dynamic>))
            .toList() ??
        [],
  );
}
