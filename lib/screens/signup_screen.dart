import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../app_theme.dart';
import '../widgets/Auth/auth_card.dart';
import '../widgets/Auth/custom_text_field.dart';
import '../widgets/Auth/primary_button.dart';
import '../widgets/Auth/auth_header.dart';
import '../widgets/Auth/auth_footer.dart';
import '../widgets/Auth/major_dropdown.dart';
import '../widgets/Auth/logo_section.dart';
import '../utils/page_transitions.dart';
import 'login_screen.dart';
import 'home_screen.dart';
import 'success_loading_screen.dart';

/// صفحة التسجيل
/// الألوان المستخدمة في صفحة التسجيل:
/// الخلفية الرئيسية: AppTheme.primary (0xFF0A0E27)
/// تدرجات الخلفية: [AppTheme.primary, AppTheme.primaryNavy, AppTheme.accentNavy, AppTheme.electricBlue]
/// ألوان النصوص والعناصر: AppTheme.primary, AppTheme.mediumGray, AppTheme.error, AppTheme.transparent
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String _selectedMajor = 'علوم الحاسوب';

  // قائمة التخصصات
  final List<String> _majors = ['علوم الحاسوب', 'أمن سيبراني', 'شبكات الحاسوب'];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final student = await _authService.signUpWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName: _nameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        major: _selectedMajor,
      );

      if (student != null && mounted) {
        // الانتقال لشاشة التحميل مع علامة النجاح
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => SuccessLoadingScreen(
              message: 'تم إنشاء الحساب بنجاح',
              onComplete: () {
                Navigator.of(context).pushReplacement(
                  PageTransitions.homeEntryTransition(const HomeScreen()),
                );
              },
            ),
          ),
          (route) => false,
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

            // نموذج التسجيل
            Expanded(
              flex: 5,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 30,
                ),
                child: SingleChildScrollView(child: _buildFormContent()),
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
          AuthHeader(title: 'إنشاء حساب جديد', subtitle: 'أدخل بياناتك للبدء'),
          const SizedBox(height: 20),

          // الصف الأول: الاسم والتخصص
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _nameController,
                  label: 'الاسم الكامل',
                  hint: 'أحمد محمد',
                  textDirection: TextDirection.rtl,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال الاسم';
                    }
                    if (value.length < 3) {
                      return 'الاسم قصير جداً';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MajorDropdown(
                  selectedMajor: _selectedMajor,
                  majors: _majors,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedMajor = value);
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // الصف الثاني: البريد ورقم الهاتف
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  hint: 'example@jpu.edu.jo',
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال البريد';
                    }
                    if (!value.contains('@')) {
                      return 'البريد غير صالح';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  controller: _phoneController,
                  label: 'رقم الهاتف',
                  hint: '0791234567',
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال الهاتف';
                    }
                    if (value.length < 10) {
                      return 'رقم غير صالح';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // الصف الثالث: كلمة المرور وتأكيدها
          Row(
            children: [
              Expanded(
                child: CustomTextField(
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
                      return 'كلمة المرور قصيرة';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomTextField(
                  controller: _confirmPasswordController,
                  label: 'تأكيد كلمة المرور',
                  hint: 'تأكيد كلمة المرور',
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppTheme.mediumGray,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(
                        () =>
                            _obscureConfirmPassword = !_obscureConfirmPassword,
                      );
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء تأكيد كلمة المرور';
                    }
                    if (value != _passwordController.text) {
                      return 'كلمة المرور غير متطابقة';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // زر التسجيل
          PrimaryButton(
            text: 'إنشاء الحساب',
            onPressed: _signUp,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 12),

          // رابط تسجيل الدخول
          AuthFooter(
            question: 'لديك حساب بالفعل؟',
            actionText: 'تسجيل الدخول',
            onActionPressed: () {
              Navigator.of(context).pushReplacement(
                PageTransitions.slideDownTransition(const LoginScreen()),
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
              'إنشاء حساب جديد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 30),

            // حقل الاسم
            CustomTextField(
              controller: _nameController,
              label: 'الاسم الكامل',
              hint: 'أحمد محمد',
              textDirection: TextDirection.rtl,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال الاسم الكامل';
                }
                if (value.length < 3) {
                  return 'الاسم يجب أن يكون 3 أحرف على الأقل';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // حقل البريد الإلكتروني
            CustomTextField(
              controller: _emailController,
              label: 'البريد الإلكتروني',
              hint: 'example@jpu.edu.jo',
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
            const SizedBox(height: 16),

            // حقل رقم الهاتف
            CustomTextField(
              controller: _phoneController,
              label: 'رقم الهاتف',
              hint: '0791234567',
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء إدخال رقم الهاتف';
                }
                if (value.length < 10) {
                  return 'رقم الهاتف غير صالح';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // قائمة التخصصات
            MajorDropdown(
              selectedMajor: _selectedMajor,
              majors: _majors,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedMajor = value);
                }
              },
            ),
            const SizedBox(height: 16),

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
            const SizedBox(height: 16),

            // حقل تأكيد كلمة المرور
            CustomTextField(
              controller: _confirmPasswordController,
              label: 'تأكيد كلمة المرور',
              hint: 'تأكيد كلمة المرور',
              obscureText: _obscureConfirmPassword,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirmPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppTheme.mediumGray,
                  size: 20,
                ),
                onPressed: () {
                  setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  );
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'الرجاء تأكيد كلمة المرور';
                }
                if (value != _passwordController.text) {
                  return 'كلمة المرور غير متطابقة';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // زر التسجيل
            PrimaryButton(
              text: 'إنشاء الحساب',
              onPressed: _signUp,
              isLoading: _isLoading,
            ),
            const SizedBox(height: 16),

            // رابط تسجيل الدخول
            AuthFooter(
              question: 'لديك حساب بالفعل؟',
              actionText: 'تسجيل الدخول',
              onActionPressed: () {
                Navigator.of(context).pushReplacement(
                  PageTransitions.slideDownTransition(const LoginScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
