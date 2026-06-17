import 'package:flutter/material.dart';

import '../../app_theme.dart';

class HomeAcademicContentCard extends StatefulWidget {
  const HomeAcademicContentCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  State<HomeAcademicContentCard> createState() =>
      _HomeAcademicContentCardState();
}

class _HomeAcademicContentCardState extends State<HomeAcademicContentCard> {
  double _leftIconScale = 1.0;
  double _rightIconScale = 1.0;
  bool _leftPressed = false;
  bool _rightPressed = false;
  bool _cardPressed = false;

  void _tapLeft() async {
    setState(() {
      _leftIconScale = 0.9;
      _leftPressed = true;
    });
    await Future.delayed(const Duration(milliseconds: 160));
    setState(() {
      _leftIconScale = 1.0;
      _leftPressed = false;
    });
    widget.onTap?.call();
  }

  void _tapRight() async {
    setState(() {
      _rightIconScale = 0.9;
      _rightPressed = true;
    });
    await Future.delayed(const Duration(milliseconds: 160));
    setState(() {
      _rightIconScale = 1.0;
      _rightPressed = false;
    });
    widget.onTap?.call();
  }

  void _onCardTapDown(TapDownDetails details) {
    setState(() => _cardPressed = true);
  }

  void _onCardTapUp(TapUpDetails details) async {
    await Future.delayed(const Duration(milliseconds: 120));
    setState(() => _cardPressed = false);
    widget.onTap?.call();
  }

  void _onCardTapCancel() {
    setState(() => _cardPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTapDown: _onCardTapDown,
          onTapUp: _onCardTapUp,
          onTapCancel: _onCardTapCancel,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedScale(
            scale: _cardPressed ? 0.985 : 1.0,
            duration: const Duration(milliseconds: 120),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.cyanAccent, Colors.blueAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.pureWhite.withValues(alpha: 0.2),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyanAccent.withValues(alpha: 0.6),
                    blurRadius: 30,
                    offset: const Offset(0, 20),
                    spreadRadius: 5,
                  ),
                  BoxShadow(
                    color: Colors.blueAccent.withValues(alpha: 0.4),
                    blurRadius: 50,
                    offset: const Offset(0, 10),
                    spreadRadius: 10,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(18),
                    child: InkWell(
                      onTap: _tapLeft,
                      borderRadius: BorderRadius.circular(18),
                      splashColor: AppTheme.pureWhite.withOpacity(0.12),
                      child: AnimatedScale(
                        scale: _leftIconScale,
                        duration: const Duration(milliseconds: 120),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: _leftPressed
                                ? AppTheme.pureWhite.withValues(alpha: 0.28)
                                : AppTheme.pureWhite.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppTheme.pureWhite.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            size: 44,
                            color: AppTheme.pureWhite,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'المحتوى الأكاديمي',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.pureWhite,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'اطلع على المحاضرات والملفات والموارد التعليمية',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppTheme.pureWhite.withValues(alpha: 0.95),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: _tapRight,
                      customBorder: const CircleBorder(),
                      splashColor: AppTheme.pureWhite.withOpacity(0.12),
                      child: AnimatedScale(
                        scale: _rightIconScale,
                        duration: const Duration(milliseconds: 120),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 120),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _rightPressed
                                ? AppTheme.pureWhite.withValues(alpha: 0.28)
                                : AppTheme.pureWhite.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppTheme.pureWhite,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
