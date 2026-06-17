import 'package:flutter/material.dart';

import '../../app_theme.dart';

class HomeChatCardsSection extends StatelessWidget {
  const HomeChatCardsSection({
    super.key,
    this.onGeneralChatTap,
    this.onCourseChatTap,
  });

  final VoidCallback? onGeneralChatTap;
  final VoidCallback? onCourseChatTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8, bottom: 24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: AppTheme.homeChatGeneralGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.chat_rounded,
                    color: AppTheme.pureWhite,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'الأسئلة والمحادثات الدراسية',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.pureWhite,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: HomeChatCard(
                  icon: Icons.groups_rounded,
                  title: 'الشات العام',
                  description: 'تواصل مع جميع الطلاب والمعلمين',
                  gradient: AppTheme.homeChatGeneralGradient,
                  onTap: onGeneralChatTap,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: HomeChatCard(
                  icon: Icons.school_rounded,
                  title: 'شات المساقات',
                  description: 'دردشة خاصة لكل مساق دراسي',
                  gradient: AppTheme.homeChatCourseGradient,
                  onTap: onCourseChatTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class HomeChatCard extends StatefulWidget {
  const HomeChatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Gradient gradient;
  final VoidCallback? onTap;

  @override
  State<HomeChatCard> createState() => _HomeChatCardState();
}

class _HomeChatCardState extends State<HomeChatCard> {
  double _iconScale = 1.0;
  double _arrowScale = 1.0;
  bool _iconPressed = false;
  bool _arrowPressed = false;
  bool _cardPressed = false;

  void _animateIconTap() async {
    setState(() {
      _iconScale = 0.88;
      _iconPressed = true;
    });
    await Future.delayed(const Duration(milliseconds: 160));
    setState(() {
      _iconScale = 1.0;
      _iconPressed = false;
    });
    widget.onTap?.call();
  }

  void _animateArrowTap() async {
    setState(() {
      _arrowScale = 0.88;
      _arrowPressed = true;
    });
    await Future.delayed(const Duration(milliseconds: 160));
    setState(() {
      _arrowScale = 1.0;
      _arrowPressed = false;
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
    final Matrix4 pressedTransform = Matrix4.identity()
      ..setEntry(3, 2, 0.001)
      ..rotateX(0.02)
      ..rotateY(-0.02)
      ..translate(0.0, -6.0, 0.0);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTapDown: _onCardTapDown,
        onTapUp: _onCardTapUp,
        onTapCancel: _onCardTapCancel,
        borderRadius: BorderRadius.circular(24),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOut,
          transform: _cardPressed ? pressedTransform : Matrix4.identity(),
          padding: const EdgeInsets.all(24),
          height: 270,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.pureWhite.withValues(alpha: 0.2),
              width: 1.5,
            ),
            boxShadow: _cardPressed
                ? [
                    BoxShadow(
                      color: AppTheme.deepNavy.withValues(alpha: 0.45),
                      blurRadius: 28,
                      offset: const Offset(0, 18),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppTheme.deepNavy.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _animateIconTap,
                  customBorder: const CircleBorder(),
                  splashColor: AppTheme.pureWhite.withOpacity(0.12),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 120),
                    scale: _iconScale,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: _iconPressed
                            ? AppTheme.pureWhite.withValues(alpha: 0.28)
                            : AppTheme.pureWhite.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.pureWhite.withValues(alpha: 0.3),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        widget.icon,
                        size: 44,
                        color: AppTheme.pureWhite,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.pureWhite,
                  letterSpacing: 0.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                widget.description,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.pureWhite.withValues(alpha: 0.95),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: _animateArrowTap,
                  customBorder: const CircleBorder(),
                  splashColor: AppTheme.pureWhite.withOpacity(0.12),
                  child: AnimatedScale(
                    duration: const Duration(milliseconds: 120),
                    scale: _arrowScale,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: _arrowPressed
                            ? AppTheme.pureWhite.withValues(alpha: 0.28)
                            : AppTheme.pureWhite.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        color: AppTheme.pureWhite,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
