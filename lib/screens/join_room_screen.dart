import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/room_provider.dart';
import '../theme/app_theme.dart';
import '../utils/translations.dart';
import '../widgets/glass_card.dart';
import 'player_lobby_screen.dart';

class JoinRoomScreen extends StatefulWidget {
  const JoinRoomScreen({super.key});

  @override
  State<JoinRoomScreen> createState() => _JoinRoomScreenState();
}

class _JoinRoomScreenState extends State<JoinRoomScreen> {
  final _userNameController = TextEditingController();
  final _roomIdController = TextEditingController();
  final _hostIpController = TextEditingController(text: '127.0.0.1');
  String _selectedRole = 'Vocal';
  bool _isConnecting = false;

  final List<String> _roles = [
    'Vocal',
    'Lead Guitar',
    'Rhythm Guitar',
    'Bass',
    'Drum',
    'Keyboard',
    'Other',
  ];

  @override
  void dispose() {
    _userNameController.dispose();
    _roomIdController.dispose();
    _hostIpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoomProvider>();
    final lang = provider.currentLang;
    final bool canSubmit = _userNameController.text.trim().isNotEmpty &&
        _roomIdController.text.trim().isNotEmpty &&
        !_isConnecting;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textMain),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          I18n.get('join_room', lang: lang),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  I18n.get('join_room', lang: lang),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),

                // Name Field
                Text(
                  I18n.get('your_name', lang: lang),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _userNameController,
                  decoration: InputDecoration(
                    hintText: I18n.get('name_placeholder', lang: lang),
                    hintStyle: const TextStyle(color: AppTheme.textSubtle, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF131720),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.white10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.accentGreen),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // Role Dropdown
                Text(
                  I18n.get('your_role', lang: lang),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131720),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedRole,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF181C26),
                      items: _roles.map((r) {
                        return DropdownMenuItem(
                          value: r,
                          child: Text(
                            r,
                            style: const TextStyle(color: AppTheme.textMain, fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedRole = val);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Room ID Field
                const Text(
                  'Room ID',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _roomIdController,
                  decoration: InputDecoration(
                    hintText: I18n.get('room_id_placeholder', lang: lang),
                    hintStyle: const TextStyle(color: AppTheme.textSubtle, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF131720),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.white10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.accentGreen),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // Optional Host IP (for direct Wi-Fi local rehearsal P2P)
                const Text(
                  'Host IP (Wi-Fi Lokal)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _hostIpController,
                  decoration: InputDecoration(
                    hintText: 'Misal: 192.168.1.100',
                    hintStyle: const TextStyle(color: AppTheme.textSubtle, fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF131720),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.white10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppTheme.accentGreen),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
                const SizedBox(height: 28),

                // Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.textMuted,
                          side: const BorderSide(color: Colors.white10),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(I18n.get('back', lang: lang)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.accentGreen,
                          foregroundColor: Colors.black,
                          disabledBackgroundColor: const Color(0xFF222834),
                          disabledForegroundColor: Colors.white24,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: canSubmit
                            ? () async {
                                setState(() => _isConnecting = true);
                                await provider.joinRoom(
                                  roomId: _roomIdController.text.trim(),
                                  userName: _userNameController.text.trim(),
                                  role: _selectedRole,
                                  hostIp: _hostIpController.text.trim(),
                                );
                                setState(() => _isConnecting = false);
                                if (context.mounted) {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (_) => const PlayerLobbyScreen(),
                                    ),
                                  );
                                }
                              }
                            : null,
                        child: _isConnecting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.black,
                                ),
                              )
                            : Text(
                                I18n.get('connect', lang: lang),
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
