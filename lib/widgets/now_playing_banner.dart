import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/room_provider.dart';
import '../theme/app_theme.dart';
import '../utils/translations.dart';

class NowPlayingBanner extends StatelessWidget {
  final VoidCallback onJumpToPlaying;

  const NowPlayingBanner({super.key, required this.onJumpToPlaying});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoomProvider>();
    final playingId = provider.currentlyPlayingSongId;
    final activeId = provider.activeSongId;

    if (playingId == null || playingId == activeId) {
      return const SizedBox.shrink();
    }

    final playingSong = provider.room.songs.firstWhere(
      (s) => s.id == playingId,
      orElse: () => provider.room.songs.first,
    );

    final lang = provider.currentLang;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E2536),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accentCyan.withOpacity(0.4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentCyan.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Text('🔊', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${I18n.get('now_playing', lang: lang)} ${playingSong.title}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMain,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            onPressed: onJumpToPlaying,
            child: Text(
              I18n.get('jump_playing', lang: lang),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.accentCyan,
              ),
            ),
          ),
          const SizedBox(width: 4),
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(Icons.pause, size: 18, color: AppTheme.danger),
            onPressed: () {
              provider.audioManager.pauseSong(playingId);
              provider.notifyListeners();
            },
          ),
        ],
      ),
    );
  }
}
