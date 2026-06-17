import 'package:flutter/material.dart';
import '../../app_theme.dart';

class AcademicHeader extends StatelessWidget {
  const AcademicHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [AppTheme.brightGold, AppTheme.richGold],
            ).createShader(bounds),
            child: const Text(
              '📚 المحتوى الأكاديمي',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اكتشف المصادر التعليمية والمحاضرات',
            style: TextStyle(
              fontSize: 15,
              color: AppTheme.offWhite.withOpacity(0.8),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
