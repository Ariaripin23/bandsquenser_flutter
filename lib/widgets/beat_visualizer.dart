import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BeatVisualizer extends StatelessWidget {
  final int currentBeat;
  final VoidCallback? onSyncDownbeat;

  const BeatVisualizer({
    super.key,
    required this.currentBeat,
    this.onSyncDownbeat,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onSyncDownbeat,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF0C0E14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.white.withOpacity(0.06),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(8, (index) {
            final bool isActive = index == currentBeat;
            final bool isDownbeat = index == 0 || index == 4;

            return Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 60),
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                height: isActive ? 18 : 12,
                decoration: BoxDecoration(
                  color: isActive
                      ? (isDownbeat ? AppTheme.accentGreen : AppTheme.accentCyan)
                      : (isDownbeat ? const Color(0xFF1E293B) : const Color(0xFF131822)),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: (isDownbeat ? AppTheme.accentGreen : AppTheme.accentCyan)
                                .withOpacity(0.8),
                            blurRadius: 10,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
