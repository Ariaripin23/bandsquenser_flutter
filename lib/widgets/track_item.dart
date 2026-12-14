import 'package:flutter/material.dart';
import '../models/track_model.dart';
import '../theme/app_theme.dart';

class TrackItem extends StatelessWidget {
  final TrackModel track;
  final bool isHost;
  final ValueChanged<double> onVolumeChanged;
  final VoidCallback onToggleMute;
  final VoidCallback? onRemove;
  final ValueChanged<double>? onSeek;

  const TrackItem({
    super.key,
    required this.track,
    this.isHost = false,
    required this.onVolumeChanged,
    required this.onToggleMute,
    this.onRemove,
    this.onSeek,
  });

  String _formatDuration(Duration d) {
    final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final progress = (track.duration > Duration.zero)
        ? (track.position.inMilliseconds / track.duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF131620),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: track.isMuted
              ? AppTheme.danger.withOpacity(0.3)
              : Colors.white.withOpacity(0.06),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Track Name & Timing
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  track.name,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: track.isMuted ? AppTheme.textSubtle : AppTheme.textMain,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${_formatDuration(track.position)} / ${_formatDuration(track.duration)}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textMuted,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Middle: Interactive Progress Bar
          GestureDetector(
            onHorizontalDragUpdate: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null && onSeek != null) {
                final localX = details.localPosition.dx;
                final pct = (localX / box.size.width).clamp(0.0, 1.0);
                onSeek!(pct);
              }
            },
            onTapDown: (details) {
              final box = context.findRenderObject() as RenderBox?;
              if (box != null && onSeek != null) {
                final localX = details.localPosition.dx;
                final pct = (localX / box.size.width).clamp(0.0, 1.0);
                onSeek!(pct);
              }
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                height: 5,
                color: Colors.white10,
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: track.isMuted
                            ? [Colors.grey, Colors.blueGrey]
                            : [AppTheme.accentCyan, AppTheme.accentGreen],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Bottom Row: Volume Slider, Mute Button, Remove Track
          Row(
            children: [
              Icon(
                track.isMuted ? Icons.volume_off : Icons.volume_up,
                size: 16,
                color: track.isMuted ? AppTheme.danger : AppTheme.textMuted,
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
                  ),
                  child: Slider(
                    value: track.isMuted ? 0.0 : track.volume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (val) {
                      onVolumeChanged(val);
                    },
                  ),
                ),
              ),
              // Mute Button
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  track.isMuted ? Icons.mic_off : Icons.mic,
                  size: 18,
                  color: track.isMuted ? AppTheme.danger : AppTheme.textMuted,
                ),
                onPressed: onToggleMute,
              ),
              if (isHost && onRemove != null) ...[
                const SizedBox(width: 8),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.close, size: 16, color: AppTheme.danger),
                  onPressed: onRemove,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
