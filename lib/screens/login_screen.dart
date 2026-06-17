import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../app_theme.dart';
import '../widgets/Auth/auth_card.dart';
import '../widgets/Auth/custom_text_field.dart';
import '../widgets/Auth/primary_button.dart';
import '../widgets/Auth/secondary_button.dart';
import '../widgets/Auth/auth_header.dart';
import '../widgets/Auth/logo_section.dart';
import '../utils/page_transitions.dart';
import 'signup_screen.dart';
import 'home_screen.dart';
import 'success_loading_screen.dart';

/// صفحة تسجيل الدخول
/// الألوان المستخدمة في صفحة تسجيل الدخول:
/// الخلفية الرئيسية: AppTheme.primary (0xFF0A0E27)
/// تدرجات الخلفية: [AppTheme.primary, AppTheme.primaryNavy, AppTheme.accentNavy, AppTheme.electricBlue]
/// ألوان النصوص والعناصر: AppTheme.primary, AppTheme.mediumGray, AppTheme.error, AppTheme.transparent
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final student = await _authService.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (student != null && mounted) {
        // الانتقال لشاشة التحميل مع علامة النجاح
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => SuccessLoadingScreen(
              message: 'تم تسجيل الدخول بنجاح',
              onComplete: () {
                Navigator.of(context).pushReplacement(
                  PageTransitions.homeEntryTransition(const HomeScreen()),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 900;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppTheme.transparent,
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primary, // 0xFF0A0E27
                AppTheme.primaryNavy, // 0xFF1A344A
                AppTheme.accentNavy, // 0xFF2A4A63
                AppTheme.electricBlue, // 0xFF4A9FE7
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.3, 0.7, 1.0],
            ),
          ),
          child: SafeArea(
            child: isMobile ? _buildMobileLayout() : _buildDesktopLayout(),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Center(
      child: AuthCard(
        child: Row(
          children: [
            // اللوغو
            Expanded(flex: 6, child: LogoSection()),

            // نموذج تسجيل الدخول
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 40,
                ),
                child: Center(
                  child: SingleChildScrollView(child: _buildFormContent()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // العنوان
          AuthHeader(
            title: 'أهلاً وسهلاً،',
            subtitle: 'سجل دخولك للوصول إلى جميع الميزات',
          ),
          const SizedBox(height: 40),

          // حقل البريد الإلكتروني
          CustomTextField(
            controller: _emailController,
            label: 'البريد الإلكتروني',
            hint: 'البريد الإلكتروني',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'الرجاء إدخال البريد الإلكتروني';
              }
              if (!value.contains('@')) {
                return 'البريد الإلكتروني غير صالح';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),

          // حقل كلمة المرور
          CustomTextField(
            controller: _passwordController,
            label: 'كلمة المرور',
            hint: 'كلمة المرور',
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppTheme.mediumGray,
                size: 20,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'الرجاء إدخال كلمة المرور';
              }
              if (value.length < 6) {
                return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
              }
              return null;
            },
          ),
          const SizedBox(height: 32),

          // زر تسجيل الدخول
          PrimaryButton(
            text: 'تسجيل الدخول',
            onPressed: _login,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 16),

          // زر إنشاء حساب
          SecondaryButton(
            text: 'إنشاء حساب',
            onPressed: () {
              // استخدام الانتقال الاحترافي
              context.pushWithTransition(
                const SignUpScreen(),
                type: TransitionType.professional,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(Icons.school_rounded, size: 80, color: AppTheme.primary),
            const SizedBox(height: 16),
            Text(
              'JPU Academy Bot',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'نظام إدارة الأكاديمية',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppTheme.darkGray),
            ),
            const SizedBox(height: 40),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: 'البريد الإلكتروني',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال البريد الإلكتروني';
                }
                if (!value.contains('@')) {
                  return 'البريد الإلكتروني غير صالح';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'كلمة المرور',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    color: AppTheme.mediumGray,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال كلمة المرور';
                }
                if (value.length < 6) {
                  return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _login,
              child: _isLoading
                  ? const CircularProgressIndicator(color: AppTheme.primary)
                  : const Text('تسجيل الدخول'),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const SignUpScreen()),
                );
              },
              child: const Text('إنشاء حساب'),
            ),
          ],
        ),
      ),
    );
  }
}
