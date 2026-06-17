import 'package:flutter/material.dart';

/// مجموعة من الانتقالات المخصصة بين الصفحات
class PageTransitions {
  /// انتقال بتأثير Slide من اليمين لليسار
  static Route slideTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 1200),
    );
  }

  /// انتقال بتأثير Fade مع Scale
  static Route fadeScaleTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutCubic;

        var fadeAnimation = CurvedAnimation(parent: animation, curve: curve);

        var scaleAnimation = Tween<double>(
          begin: 0.6,
          end: 1.0,
        ).animate(fadeAnimation);

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(scale: scaleAnimation, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 1300),
    );
  }

  /// انتقال بتأثير Rotation مع Fade
  static Route rotationFadeTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutBack;

        var curvedAnimation = CurvedAnimation(parent: animation, curve: curve);

        var rotationAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(curvedAnimation);

        return FadeTransition(
          opacity: curvedAnimation,
          child: RotationTransition(turns: rotationAnimation, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 1500),
    );
  }

  /// انتقال بتأثير Slide من الأسفل للأعلى
  static Route slideUpTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
      transitionDuration: const Duration(milliseconds: 1200),
    );
  }

  /// انتقال بتأثير Slide من الأعلى للأسفل (للرجوع)
  static Route slideDownTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, -1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var slideTween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        var fadeTween = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(slideTween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 1200),
    );
  }

  /// انتقال بتأثير Zoom
  static Route zoomTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutBack;

        var scaleAnimation = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: curve));

        return ScaleTransition(scale: scaleAnimation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 1300),
    );
  }

  /// انتقال مخصص للتطبيق - Slide مع Fade
  static Route customTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var slideTween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        var fadeTween = Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(
          position: animation.drive(slideTween),
          child: FadeTransition(
            opacity: animation.drive(fadeTween),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 1400),
    );
  }

  /// انتقال احترافي بتأثير متعدد الطبقات
  static Route professionalTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutCubic;

        var slideAnimation = Tween<Offset>(
          begin: const Offset(0.7, 0.0),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: curve));

        var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.9, curve: curve),
          ),
        );

        var scaleAnimation = Tween<double>(
          begin: 0.75,
          end: 1.0,
        ).animate(CurvedAnimation(parent: animation, curve: curve));

        return SlideTransition(
          position: slideAnimation,
          child: FadeTransition(
            opacity: fadeAnimation,
            child: ScaleTransition(scale: scaleAnimation, child: child),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 1500),
    );
  }

  /// انتقال مبهر للصفحة الرئيسية - حركة متعددة الطبقات 🌟
  static Route homeEntryTransition(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        // استخدام Curves من Material Design 3
        const Curve curve = Curves.easeOutCubic;

        // تلاشي ناعم جداً
        var fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
          ),
        );

        // انزلاق من تحت خفيف
        var slideAnimation =
            Tween<Offset>(
              begin: const Offset(0.0, 0.08),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0.1, 0.9, curve: curve),
              ),
            );

        // تكبير بسيط للغاية
        var scaleAnimation = Tween<double>(begin: 0.96, end: 1.0).animate(
          CurvedAnimation(
            parent: animation,
            curve: const Interval(0.1, 1.0, curve: curve),
          ),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: slideAnimation,
            child: ScaleTransition(scale: scaleAnimation, child: child),
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 1600),
      reverseTransitionDuration: const Duration(milliseconds: 1200),
    );
  }
}

/// Extension لتسهيل استخدام الانتقالات
extension NavigationExtension on BuildContext {
  /// الانتقال للصفحة مع animation
  Future<T?> pushWithTransition<T>(
    Widget page, {
    TransitionType type = TransitionType.fadeScale,
  }) {
    Route<T> route;
    switch (type) {
      case TransitionType.slide:
        route = PageTransitions.slideTransition(page) as Route<T>;
        break;
      case TransitionType.fadeScale:
        route = PageTransitions.fadeScaleTransition(page) as Route<T>;
        break;
      case TransitionType.rotationFade:
        route = PageTransitions.rotationFadeTransition(page) as Route<T>;
        break;
      case TransitionType.slideUp:
        route = PageTransitions.slideUpTransition(page) as Route<T>;
        break;
      case TransitionType.slideDown:
        route = PageTransitions.slideDownTransition(page) as Route<T>;
        break;
      case TransitionType.zoom:
        route = PageTransitions.zoomTransition(page) as Route<T>;
        break;
      case TransitionType.custom:
        route = PageTransitions.customTransition(page) as Route<T>;
        break;
      case TransitionType.professional:
        route = PageTransitions.professionalTransition(page) as Route<T>;
        break;
      case TransitionType.homeEntry:
        route = PageTransitions.homeEntryTransition(page) as Route<T>;
        break;
    }
    return Navigator.of(this).push<T>(route);
  }

  /// استبدال الصفحة الحالية مع animation
  Future<T?> pushReplacementWithTransition<T, TO>(
    Widget page, {
    TransitionType type = TransitionType.fadeScale,
    TO? result,
  }) {
    Route<T> route;
    switch (type) {
      case TransitionType.slide:
        route = PageTransitions.slideTransition(page) as Route<T>;
        break;
      case TransitionType.fadeScale:
        route = PageTransitions.fadeScaleTransition(page) as Route<T>;
        break;
      case TransitionType.rotationFade:
        route = PageTransitions.rotationFadeTransition(page) as Route<T>;
        break;
      case TransitionType.slideUp:
        route = PageTransitions.slideUpTransition(page) as Route<T>;
        break;
      case TransitionType.slideDown:
        route = PageTransitions.slideDownTransition(page) as Route<T>;
        break;
      case TransitionType.zoom:
        route = PageTransitions.zoomTransition(page) as Route<T>;
        break;
      case TransitionType.custom:
        route = PageTransitions.customTransition(page) as Route<T>;
        break;
      case TransitionType.professional:
        route = PageTransitions.professionalTransition(page) as Route<T>;
        break;
      case TransitionType.homeEntry:
        route = PageTransitions.homeEntryTransition(page) as Route<T>;
        break;
    }
    return Navigator.of(this).pushReplacement<T, TO>(route);
  }
}

/// أنواع الانتقالات المتاحة
enum TransitionType {
  slide, // انزلاق من اليمين
  fadeScale, // fade مع تكبير
  rotationFade, // دوران مع fade
  slideUp, // انزلاق من الأسفل
  slideDown, // انزلاق من الأعلى (للرجوع)
  zoom, // تكبير
  custom, // مخصص (slide + fade)
  professional, // احترافي (متعدد الطبقات)
  homeEntry, // دخول الصفحة الرئيسية 🌟
}
