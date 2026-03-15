import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/app_constants.dart';

/// Pulsing skeleton shown while Hive loads.
/// Pure AnimationController — no shimmer package dependency.
class LoadingShimmer extends StatefulWidget {
  const LoadingShimmer({super.key});

  @override
  State<LoadingShimmer> createState() => _LoadingShimmerState();
}

class _LoadingShimmerState extends State<LoadingShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double>   _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);

    _fade = Tween<double>(begin: 0.3, end: 0.7).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _fade,
      builder: (_, __) => Opacity(
        opacity: _fade.value,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.screenPadding,
          ),
          child: Column(
            children: [
              _SkeletonCard(),
              const SizedBox(height: 16),
              _SkeletonCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color:        AppColors.cardSurface,
        border:       Border.all(color: AppColors.cardBorder, width: 0.5),
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      padding: const EdgeInsets.all(AppConstants.cardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _bar(width: 80,  height: 9),
          const SizedBox(height: 20),
          _bar(width: 240, height: 22),
          const SizedBox(height: 10),
          _bar(width: 160, height: 14),
          const SizedBox(height: 24),
          _bar(width: double.infinity, height: 11),
          const SizedBox(height: 8),
          _bar(width: double.infinity, height: 11),
          const SizedBox(height: 8),
          _bar(width: 180, height: 11),
        ],
      ),
    );
  }

  Widget _bar({required double width, required double height}) {
    return Container(
      width:  width,
      height: height,
      decoration: BoxDecoration(
        color:        AppColors.ashGrey,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}