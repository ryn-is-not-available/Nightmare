import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';

class SlideHook extends StatefulWidget {
  final VoidCallback onNext;
  const SlideHook({super.key, required this.onNext});

  @override
  State<SlideHook> createState() => _SlideHookState();
}

class _SlideHookState extends State<SlideHook>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1800),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onNext,
      child: Container(
        color: AppColors.void_black,
        child: FadeTransition(
          opacity: _fade,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Blood red small accent
                Container(
                  width:  40,
                  height: 1,
                  color:  AppColors.bloodRed,
                ),

                const SizedBox(height: 32),

                Text(
                  'Are you\nbrave\nenough?',
                  style: GoogleFonts.cinzel(
                    fontSize:   52,
                    fontWeight: FontWeight.w700,
                    height:     1.1,
                    color:      Colors.white,
                    letterSpacing: 1,
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  'Every night, something waits for you\n'
                  'in the dark. Most people look away.',
                  style: GoogleFonts.lora(
                    fontSize:   16,
                    fontWeight: FontWeight.w300,
                    height:     1.7,
                    color:      AppColors.mutedText,
                    fontStyle:  FontStyle.italic,
                  ),
                ),

                const SizedBox(height: 56),

                // Tap to continue hint
                Row(
                  children: [
                    Text(
                      'TAP TO CONTINUE',
                      style: GoogleFonts.inter(
                        fontSize:   9,
                        letterSpacing: 3,
                        color:      AppColors.dimText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward,
                      color: AppColors.dimText,
                      size:  12,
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