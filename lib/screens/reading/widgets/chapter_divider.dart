import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ChapterDivider extends StatelessWidget {
  const ChapterDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(3, (i) => _dot(i)),
      ),
    );
  }

  Widget _dot(int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Container(
        width:  3,
        height: 3,
        decoration: const BoxDecoration(
          color: AppColors.bloodRed,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}