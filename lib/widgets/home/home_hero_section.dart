import 'package:flutter/material.dart';

import '../../app_theme.dart';

class HomeHeroSection extends StatelessWidget {
  const HomeHeroSection({super.key, required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: animation,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(40, 140, 40, 60),
        decoration: const BoxDecoration(gradient: AppTheme.homeHeroGradient),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'نحو مستقبل\nتعليمي أفضل',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.pureWhite,
                      height: 1.2,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.pureWhite.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.pureWhite.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'منصة تعليمية متكاملة تجمع الطلاب والمعلمين في بيئة تفاعلية حديثة مدعومة بالذكاء الاصطناعي',
                      style: TextStyle(
                        fontSize: 17,
                        color: AppTheme.pureWhite.withValues(alpha: 0.95),
                        height: 1.6,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 60),
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.all(20),
                child: Image.asset('img/3.png', fit: BoxFit.contain),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
