import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/room_provider.dart';
import '../theme/app_theme.dart';
import '../utils/translations.dart';
import 'beat_visualizer.dart';
import 'glass_card.dart';
import 'track_item.dart';

class SongCard extends StatelessWidget {
  final SongModel song;
  final int index;
  final bool isExpanded;
  final bool isPlaying;
  final VoidCallback onHeaderTap;

  const SongCard({
    super.key,
    required this.song,
    required this.index,
    required this.isExpanded,
    required this.isPlaying,
    required this.onHeaderTap,
  });

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return '';
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '⏱️ $mins:$secs';
  }

  Future<void> _pickAudioFile(BuildContext context, RoomProvider provider) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['wav', 'mp3', 'flac', 'm4a', 'aac', 'ogg'],
    );

    if (result != null && result.files.single.path != null) {
      final file = result.files.single;
      provider.addTrackToSong(song.id, file.name, file.path!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoomProvider>();
    final lang = provider.currentLang;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 16),
      borderColor: isPlaying
          ? AppTheme.accentGreen.withOpacity(0.5)
          : (isExpanded ? Colors.white24 : AppTheme.glassBorder),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          InkWell(
            onTap: onHeaderTap,
            child: Row(
              children: [
                Text(
                  '${index + 1}. ',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.accentCyan,
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          song.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textMain,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (song.maxDuration > Duration.zero)
                        Text(
                          _formatDuration(song.maxDuration),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      if (isPlaying) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.accentGreen.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.accentGreen, width: 0.8),
                          ),
                          child: const Text(
                            '🔊 PLAYING',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accentGreen,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Play / Pause Button
                if (song.tracks.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isPlaying ? AppTheme.danger : AppTheme.accentGreen,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.play_arrow,
                      size: 16,
                      color: isPlaying ? Colors.white : Colors.black,
                    ),
                    label: Text(
                      isPlaying
                          ? I18n.get('pause', lang: lang)
                          : I18n.get('play_all', lang: lang),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isPlaying ? Colors.white : Colors.black,
                      ),
                    ),
                    onPressed: () {
                      provider.togglePlayPause(song);
                    },
                  ),
              ],
            ),
          ),

          // BPM and Tap Controls
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                I18n.get('bpm_label', lang: lang),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted,
                ),
              ),
              const SizedBox(width: 8),
              // Decrement BPM
              _BpmStepButton(
                icon: Icons.remove,
                onPressed: () => provider.updateBpm(song.id, song.bpm - 1),
              ),
              Container(
                width: 48,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  '${song.bpm}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textMain,
                  ),
                ),
              ),
              // Increment BPM
              _BpmStepButton(
                icon: Icons.add,
                onPressed: () => provider.updateBpm(song.id, song.bpm + 1),
              ),
              const SizedBox(width: 8),
              // Tap Tempo Button
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.accentCyan,
                  side: const BorderSide(color: AppTheme.accentCyan, width: 0.8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () => provider.tapTempo(song.id),
                child: Text(
                  I18n.get('tap', lang: lang),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),

          // Expanded Content: Tracks & Dropzone
          if (isExpanded) ...[
            const SizedBox(height: 14),
            // Track Items
            ...song.tracks.map((track) {
              return TrackItem(
                track: track,
                isHost: provider.isHost,
                onVolumeChanged: (vol) => provider.setTrackVolume(track, vol),
                onToggleMute: () => provider.toggleTrackMute(track),
                onRemove: () => provider.removeTrack(song.id, track.id),
                onSeek: (pct) => provider.seek(song, pct),
              );
            }),

            // Host: Add Track Zone
            if (provider.isHost) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => _pickAudioFile(context, provider),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF161922),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.accentCyan.withOpacity(0.3),
                      style: BorderStyle.solid,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add, size: 16, color: AppTheme.accentCyan),
                      const SizedBox(width: 6),
                      Text(
                        I18n.get('add_track', lang: lang),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.accentCyan,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 12),
            // 8-Step Beat Visualizer
            BeatVisualizer(
              currentBeat: isPlaying ? provider.currentBeat : -1,
              onSyncDownbeat: () {
                // Downbeat sync
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _BpmStepButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const _BpmStepButton({required this.icon, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFF222631),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: Colors.white10),
        ),
        child: Icon(icon, size: 14, color: AppTheme.textMain),
      ),
    );
  }
}
