import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// كرت مصمم بحواف 3D ملونة
class AuthCard extends StatelessWidget {
  final Widget child;

  const AuthCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 1100, maxHeight: 650),
      margin: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.secondary.withValues(alpha: 0.3),
            AppTheme.primary.withValues(alpha: 0.2),
            AppTheme.accent.withValues(alpha: 0.3),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          // الظل الرئيسي للبروز الثلاثي
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 80,
            spreadRadius: 5,
            offset: const Offset(0, 25),
          ),
          // ظل ثانوي للعمق
          BoxShadow(
            color: AppTheme.primary.withValues(alpha: 0.3),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 15),
          ),
          // ظل داخلي
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            spreadRadius: -10,
            offset: const Offset(0, 10),
          ),
          // إضاءة من الأعلى
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.8),
            blurRadius: 15,
            spreadRadius: -8,
            offset: const Offset(0, -10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(
                  0xFF0A0E27,
                ).withValues(alpha: 0.95), // Dark navy with slight transparency
                Color(0xFF1A1F3A).withValues(
                  alpha: 0.98,
                ), // Medium dark with slight transparency
              ],
            ),
            borderRadius: BorderRadius.circular(20.5),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20.5),
            child: child,
          ),
        ),
      ),
    );
  }
}
