class TrackModel {
  final String id;
  final String name;
  final String? filePath;
  final String? remoteUrl;
  double volume;
  bool isMuted;
  Duration duration;
  Duration position;

  TrackModel({
    required this.id,
    required this.name,
    this.filePath,
    this.remoteUrl,
    this.volume = 1.0,
    this.isMuted = false,
    this.duration = Duration.zero,
    this.position = Duration.zero,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'filePath': filePath,
    'remoteUrl': remoteUrl,
    'volume': volume,
    'isMuted': isMuted,
  };

  factory TrackModel.fromJson(Map<String, dynamic> json) => TrackModel(
    id: json['id'] as String,
    name: json['name'] as String,
    filePath: json['filePath'] as String?,
    remoteUrl: json['remoteUrl'] as String?,
    volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
    isMuted: json['isMuted'] as bool? ?? false,
  );
}
