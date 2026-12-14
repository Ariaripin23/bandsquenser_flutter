import 'track_model.dart';

class SongModel {
  final String id;
  String title;
  int bpm;
  int originalBpm;
  double offset;
  List<TrackModel> tracks;

  SongModel({
    required this.id,
    required this.title,
    this.bpm = 120,
    this.originalBpm = 120,
    this.offset = 0.0,
    List<TrackModel>? tracks,
  }) : tracks = tracks ?? [];

  Duration get maxDuration {
    Duration max = Duration.zero;
    for (final track in tracks) {
      if (track.duration > max) {
        max = track.duration;
      }
    }
    return max;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'bpm': bpm,
    'originalBpm': originalBpm,
    'offset': offset,
    'tracks': tracks.map((t) => t.toJson()).toList(),
  };

  factory SongModel.fromJson(Map<String, dynamic> json) => SongModel(
    id: json['id'] as String,
    title: json['title'] as String,
    bpm: json['bpm'] as int? ?? 120,
    originalBpm: json['originalBpm'] as int? ?? 120,
    offset: (json['offset'] as num?)?.toDouble() ?? 0.0,
    tracks: (json['tracks'] as List<dynamic>?)
            ?.map((t) => TrackModel.fromJson(t as Map<String, dynamic>))
            .toList() ??
        [],
  );
}
