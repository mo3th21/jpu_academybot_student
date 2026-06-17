import 'package:flutter/material.dart';
import '../app_theme.dart';
import 'dart:async';

/// شاشة تحميل مع علامة نجاح
/// الألوان المستخدمة في شاشة التحميل مع علامة النجاح:
/// الخلفية الرئيسية: AppTheme.primary (0xFF0A0E27)
/// تدرجات الخلفية: [AppTheme.primary, AppTheme.primaryNavy, AppTheme.accentNavy, AppTheme.electricBlue]
/// لون علامة النجاح: AppTheme.success
/// لون النص: AppTheme.success, AppTheme.primary, AppTheme.pureWhite, AppTheme.mediumGray, AppTheme.transparent
class SuccessLoadingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  final String message;

  const SuccessLoadingScreen({
    super.key,
    required this.onComplete,
    this.message = 'تم تسجيل الدخول بنجاح',
  });

  @override
  State<SuccessLoadingScreen> createState() => _SuccessLoadingScreenState();
}

class _SuccessLoadingScreenState extends State<SuccessLoadingScreen>
    with TickerProviderStateMixin {
  late AnimationController _loadingController;
  late AnimationController _checkController;
  late AnimationController _scaleController;

  late Animation<double> _loadingAnimation;
  late Animation<double> _checkAnimation;
  late Animation<double> _scaleAnimation;

  bool _showCheck = false;

  @override
  void initState() {
    super.initState();

    // Controller للتحميل الدائري
    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 1400),
      vsync: this,
    );

    // Controller لعلامة الصح
    _checkController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    // Controller للتكبير
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _loadingAnimation = CurvedAnimation(
      parent: _loadingController,
      curve: Curves.easeInOut,
    );

    _checkAnimation = CurvedAnimation(
      parent: _checkController,
      curve: Curves.easeOutCubic,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _scaleController, curve: Curves.easeOut));

    _startAnimation();
  }

  void _startAnimation() async {
    // بدء التحميل
    _loadingController.repeat();

    // انتظار التحميل
    await Future.delayed(const Duration(milliseconds: 1600));

    // إيقاف التحميل وإظهار علامة الصح
    _loadingController.stop();
    setState(() => _showCheck = true);

    // تشغيل انميشن علامة الصح
    _checkController.forward();
    _scaleController.forward();

    // انتظار قبل الانتقال
    await Future.delayed(const Duration(milliseconds: 1400));

    // الانتقال للصفحة الرئيسية
    if (mounted) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _loadingController.dispose();
    _checkController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> widgetList = [
      SizedBox(
        width: 100,
        height: 100,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _showCheck
                ? ScaleTransition(
                    scale: _checkAnimation,
                    child: FadeTransition(
                      opacity: _scaleController,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.success,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.success.withOpacity(0.25),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: AppTheme.pureWhite,
                          size: 48,
                        ),
                      ),
                    ),
                  )
                : RotationTransition(
                    turns: _loadingAnimation,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.primary.withOpacity(0.2),
                          width: 3,
                        ),
                      ),
                      child: CustomPaint(
                        painter: _LoadingPainter(color: AppTheme.primary),
                      ),
                    ),
                  ),
          ],
        ),
      ),
      const SizedBox(height: 32),
      FadeTransition(
        opacity: _showCheck ? _scaleAnimation : _loadingAnimation,
        child: Text(
          _showCheck ? widget.message : 'جاري التحميل...',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: _showCheck ? AppTheme.success : AppTheme.primary,
            height: 1.3,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ];
    if (_showCheck) {
      widgetList.add(const SizedBox(height: 8));
      widgetList.add(
        FadeTransition(
          opacity: _scaleAnimation,
          child: Text(
            'مرحباً بك',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.mediumGray,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppTheme.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.platformCardTop, // لون كرت المنصة
              AppTheme.platformCardBottom, // لون كرت المنصة
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 1.0],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: widgetList,
          ),
        ),
      ),
    );
  }
}

/// رسام مخصص لدائرة التحميل
class _LoadingPainter extends CustomPainter {
  final Color color;

  _LoadingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // رسم قوس
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -1.57,
      4.71,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
