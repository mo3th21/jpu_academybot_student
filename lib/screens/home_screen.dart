import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/student.dart';
import '../app_theme.dart';
import '../widgets/home/home_academic_content_card.dart';
import 'academic_content_screen.dart';
import '../widgets/home/home_about_platform_section.dart';
import '../widgets/home/home_app_bar.dart';
import '../widgets/home/home_chat_cards_section.dart';
import 'public_chat_screen.dart';
import '../widgets/home/home_footer.dart';
import '../widgets/home/home_hero_section.dart';
import '../widgets/home/news_list_section.dart';
import '../widgets/home/home_profile_drawer.dart';
import '../services/auth_service.dart';
import '../services/session_manager.dart';

/// الصفحة الرئيسية - FlutterFlow Dark Premium Style

/// الألوان المستخدمة في الصفحة الرئيسية:
/// الخلفية الرئيسية: AppTheme.primary (0xFF0A0E27)
/// تدرجات الخلفية: [AppTheme.primary, AppTheme.primaryNavy, AppTheme.accentNavy, AppTheme.electricBlue]
/// ألوان العناصر: AppTheme.error, AppTheme.primary, AppTheme.mediumGray, AppTheme.transparent
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final AuthService _authService = AuthService();
  StreamSubscription<User?>? _authSubscription;
  Student? _currentStudent;
  bool _isLoadingProfile = false;
  bool _isLoggingOut = false;
  bool _didScheduleRedirect = false;

  // Keys for navigation to sections
  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _chatKey = GlobalKey();
  final GlobalKey _newsKey = GlobalKey();
  final GlobalKey _academicKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _authSubscription = _authService.authStateChanges.listen((User? user) {
      if (user == null) {
        _scheduleRedirectToLogin();
      } else {
        _loadStudentProfile();
      }
    });
    _loadStudentProfile();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _authSubscription?.cancel();
    super.dispose();
  }

  // Scroll to section method
  void _scrollToSection(GlobalKey? key) {
    if (key == null) {
      return;
    }

    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  void _scheduleRedirectToLogin() {
    if (_didScheduleRedirect) {
      return;
    }
    _didScheduleRedirect = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      _scaffoldKey.currentState?.closeEndDrawer();
      Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
    });
  }

  Future<void> _loadStudentProfile() async {
    final user = _authService.currentUser;
    if (user == null) {
      _scheduleRedirectToLogin();
      return;
    }

    setState(() {
      _isLoadingProfile = true;
    });

    try {
      final student = await _authService.getStudentData(user.uid);
      if (!mounted) {
        return;
      }
      setState(() {
        _currentStudent = student;
      });
    } catch (error) {
      debugPrint('⚠️ فشل في تحميل بيانات الطالب: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
    }
  }

  void _openProfileDrawer() {
    _scaffoldKey.currentState?.openEndDrawer();
  }

  Future<void> _handleLogout() async {
    if (_isLoggingOut) {
      return;
    }

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await _authService.signOut();
      await SessionManager.instance.clearAppData();
      if (!mounted) {
        return;
      }
      setState(() {
        _currentStudent = null;
      });
      _scheduleRedirectToLogin();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء تسجيل الخروج: $error'),
          backgroundColor: AppTheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        key: _scaffoldKey,
        extendBodyBehindAppBar: true,
        appBar: HomeTransparentAppBar(
          onHomeTap: () => _scrollToSection(_heroKey),
          onNewsTap: () => _scrollToSection(_aboutKey),
          onChatTap: () => _scrollToSection(_chatKey),
          onAboutTap: () => _scrollToSection(_newsKey),
          onAcademicTap: () => _scrollToSection(_academicKey),
          onProfileTap: _openProfileDrawer,
          onLogoutTap: _handleLogout,
          isLoggingOut: _isLoggingOut,
        ),
        endDrawerEnableOpenDragGesture: false,
        endDrawer: HomeProfileDrawer(
          student: _currentStudent,
          isLoading: _isLoadingProfile,
          isLoggingOut: _isLoggingOut,
          onClose: () => _scaffoldKey.currentState?.closeEndDrawer(),
          onLogout: _handleLogout,
          onRefreshProfile: _loadStudentProfile,
        ),
        body: Stack(
          children: [
            // تأثير دوائر شفافة في الخلفية
            Positioned(
              top: -60,
              left: -40,
              child: Opacity(
                opacity: 0.18,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.electricBlue, AppTheme.primaryNavy],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -80,
              right: -60,
              child: Opacity(
                opacity: 0.13,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppTheme.richGold, AppTheme.mutedGold],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                  ),
                ),
              ),
            ),
            // الخلفية الأصلية والمحتوى
            Container(
              decoration: const BoxDecoration(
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
              child: SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                child: Column(
                  children: [
                    // Hero Section
                    Container(
                      key: _heroKey,
                      child: HomeHeroSection(animation: _animationController),
                    ),

                    const SizedBox(height: 40),

                    // News Section (replaced About)
                    Container(key: _aboutKey, child: const NewsListSection()),

                    const SizedBox(height: 140),

                    // Chat Cards
                    Container(
                      key: _chatKey,
                      child: HomeChatCardsSection(
                        onGeneralChatTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PublicChatScreen(),
                            ),
                          );
                        },
                        onCourseChatTap: () {
                          Navigator.of(context).pushNamed('/courses');
                        },
                      ),
                    ),

                    const SizedBox(height: 120),

                    Container(
                      key: _newsKey,
                      child: const HomeAboutPlatformSection(),
                    ),

                    const SizedBox(height: 130),

                    // Academic Content Card
                    Container(
                      key: _academicKey,
                      child: HomeAcademicContentCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AcademicContentScreen(),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 200),

                    const HomeFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
