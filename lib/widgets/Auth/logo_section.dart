import 'package:flutter/material.dart';
import '../../app_theme.dart';

/// قسم اللوغو للصفحات
class LogoSection extends StatelessWidget {
  final String imagePath;

  const LogoSection({super.key, this.imagePath = 'img/2.jpeg'});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(gradient: AppTheme.logoGradient),
      child: Image.asset(
        imagePath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }
}
