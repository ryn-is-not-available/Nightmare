import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/local/streak_repository.dart';

class StreakWidget extends StatefulWidget {
  const StreakWidget({super.key});

  @override
  State<StreakWidget> createState() => _StreakWidgetState();
}

class _StreakWidgetState extends State<StreakWidget>
    with SingleTickerProviderStateMixin {
  int  _streak = 0;
  late final AnimationController _pulseCtrl;
  late final Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();

    // Subtle pulse on the fire emoji
    _pulseCtrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _loadStreak();
  }

  Future<void> _loadStreak() async {
    final streak = StreakRepository().currentStreak;
    if (mounted) setState(() => _streak = streak);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  String get _streakMessage {
    if (_streak == 0) return 'Start your nightmare streak tonight.';
    if (_streak == 1) return 'Day 1 of your nightmare streak.';
    if (_streak < 7)  return 'Day $_streak of your nightmare streak.';
    if (_streak < 30) return 'Day $_streak — you are deep in the dark.';
    return 'Day $_streak — there is no turning back now.';
  }

  @override
  Widget build(BuildContext context) {
    if (_streak == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical:   10,
      ),
      decoration: BoxDecoration(
        color:  AppColors.bloodRed.withOpacity(0.06),
        border: Border.all(
          color: AppColors.bloodRed.withOpacity(0.25),
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [

          // ── Pulsing fire emoji ──────────────────────────────────────────
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (_, __) => Transform.scale(
              scale: _pulseAnim.value,
              child: const Text(
                '🔥',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ── Streak text ─────────────────────────────────────────────────
          Flexible(
            child: Text(
              _streakMessage,
              style: GoogleFonts.inter(
                fontSize:      11,
                fontWeight:    FontWeight.w400,
                letterSpacing: 0.3,
                color:         AppColors.mutedText,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // ── Day count badge ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color:        AppColors.bloodRed.withOpacity(0.15),
              borderRadius: BorderRadius.circular(2),
              border:       Border.all(
                color: AppColors.bloodRed.withOpacity(0.4),
                width: 0.5,
              ),
            ),
            child: Text(
              '$_streak',
              style: GoogleFonts.cinzel(
                fontSize:   11,
                fontWeight: FontWeight.w700,
                color:      AppColors.bloodRed,
              ),
            ),
          ),
        ],
      ),
    );
  }
}