import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/room_provider.dart';
import '../theme/app_theme.dart';
import '../utils/translations.dart';
import '../widgets/now_playing_banner.dart';
import '../widgets/song_card.dart';
import 'intro_screen.dart';

class PlayerLobbyScreen extends StatelessWidget {
  const PlayerLobbyScreen({super.key});

  String _formatTotalDuration(List<SongModel> songs) {
    Duration total = Duration.zero;
    for (final s in songs) {
      total += s.maxDuration;
    }
    final mins = total.inMinutes.remainder(60).toString().padLeft(2, '0');
    final secs = total.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '⏱️ ${songs.length} Lagu • Total: $mins:$secs';
  }

  void _showAddSongDialog(BuildContext context, RoomProvider provider) {
    final titleController = TextEditingController();
    final lang = provider.currentLang;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF161922),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text(
            I18n.get('prompt_song', lang: lang),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          content: TextField(
            controller: titleController,
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Misal: Song 1 / Intro',
              hintStyle: const TextStyle(color: AppTheme.textSubtle, fontSize: 13),
              filled: true,
              fillColor: const Color(0xFF10131A),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Colors.white10),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppTheme.accentGreen),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(I18n.get('back', lang: lang), style: const TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentGreen,
                foregroundColor: Colors.black,
              ),
              onPressed: () {
                final text = titleController.text.trim();
                if (text.isNotEmpty) {
                  provider.addSong(text);
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ],
        );
      },
    );
  }

  void _confirmLeaveRoom(BuildContext context, RoomProvider provider) {
    final lang = provider.currentLang;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF161922),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          I18n.get('leave_confirm', lang: lang),
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(I18n.get('back', lang: lang), style: const TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              provider.leaveRoom();
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const IntroScreen()),
              );
            },
            child: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoomProvider>();
    final lang = provider.currentLang;
    final room = provider.room;
    final currentUser = provider.currentUser;

    // Listen for floating toast notifications
    final toastMsg = provider.lastToastMessage;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                // Top Header Panel
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  decoration: const BoxDecoration(
                    color: Color(0xFF12151D),
                    border: Border(
                      bottom: BorderSide(color: Colors.white10, width: 1),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: Band Name, Welcome, Badges
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              room.bandName.isNotEmpty ? room.bandName : 'Band Sequencer Pro',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              I18n.get(
                                provider.isHost ? 'welcome_host' : 'welcome_client',
                                lang: lang,
                                params: {'name': currentUser?.name ?? ''},
                              ),
                              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            // Badges: Role & Room ID
                            Row(
                              children: [
                                // Role Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: provider.isHost
                                        ? AppTheme.accentGreen.withOpacity(0.18)
                                        : AppTheme.accentCyan.withOpacity(0.18),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: provider.isHost ? AppTheme.accentGreen : AppTheme.accentCyan,
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    provider.isHost ? 'Host' : 'Member',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: provider.isHost ? AppTheme.accentGreen : AppTheme.accentCyan,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Room ID Badge with Copy
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: room.roomId));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(I18n.get('copied', lang: lang)),
                                        duration: const Duration(seconds: 2),
                                        backgroundColor: AppTheme.accentGreen,
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E2430),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.white10),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'ID: ${room.roomId}',
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.accentCyan,
                                            fontFamily: 'monospace',
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(Icons.copy, size: 10, color: AppTheme.textMuted),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Right: Connected User Count & Exit Button
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1F2C),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.people, size: 16, color: AppTheme.textMuted),
                                const SizedBox(width: 4),
                                Text(
                                  '${room.members.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textMain,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.logout, size: 20, color: AppTheme.danger),
                            onPressed: () => _confirmLeaveRoom(context, provider),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Members List Row (Horizontal Scroll)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  color: const Color(0xFF0F1219),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: room.members.map((m) {
                        final isMe = m.id == currentUser?.id;
                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B26),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isMe ? AppTheme.accentGreen.withOpacity(0.5) : Colors.white10,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${m.name}${isMe ? ' (You)' : ''}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textMain,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentCyan.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  m.role,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.accentCyan,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // Main Setlist Body
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // Client Waiting Message
                      if (!provider.isHost && room.songs.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 20),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF161A24),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.accentCyan.withOpacity(0.3)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppTheme.accentCyan,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  I18n.get('waiting_host', lang: lang),
                                  style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // Setlist Header: Title, Total Duration, Add Song
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                I18n.get('setlist', lang: lang),
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatTotalDuration(room.songs),
                                style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                          if (provider.isHost)
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF222836),
                                foregroundColor: AppTheme.textMain,
                                side: const BorderSide(color: Colors.white12),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: () => _showAddSongDialog(context, provider),
                              child: Text(
                                I18n.get('add_song', lang: lang),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Floating "Now Playing" Banner
                      NowPlayingBanner(
                        onJumpToPlaying: () {
                          if (provider.currentlyPlayingSongId != null) {
                            provider.activeSongId = provider.currentlyPlayingSongId;
                            provider.notifyListeners();
                          }
                        },
                      ),

                      // Song Cards List
                      ...room.songs.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final song = entry.value;
                        final isExpanded = song.id == provider.activeSongId;
                        final isPlaying = song.id == provider.currentlyPlayingSongId;

                        return SongCard(
                          song: song,
                          index: idx,
                          isExpanded: isExpanded,
                          isPlaying: isPlaying,
                          onHeaderTap: () {
                            provider.activeSongId = isExpanded ? null : song.id;
                            provider.notifyListeners();
                          },
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),

            // Animated Toast Notification
            if (toastMsg != null)
              Positioned(
                bottom: 24,
                left: 20,
                right: 20,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 250),
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 15),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B202D),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: provider.lastToastType == 'play'
                            ? AppTheme.accentGreen
                            : AppTheme.danger,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          provider.lastToastType == 'play' ? Icons.play_arrow : Icons.pause,
                          color: provider.lastToastType == 'play'
                              ? AppTheme.accentGreen
                              : AppTheme.danger,
                          size: 18,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            toastMsg,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textMain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
