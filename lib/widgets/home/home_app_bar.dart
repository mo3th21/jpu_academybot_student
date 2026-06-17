import 'dart:ui';

import 'package:flutter/material.dart';

import '../../app_theme.dart';

class HomeTransparentAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  const HomeTransparentAppBar({
    super.key,
    required this.onHomeTap,
    required this.onNewsTap,
    required this.onChatTap,
    required this.onAboutTap,
    required this.onAcademicTap,
    this.onProfileTap,
    this.onLogoutTap,
    this.isLoggingOut = false,
  });

  final VoidCallback onHomeTap;
  final VoidCallback onNewsTap;
  final VoidCallback onChatTap;
  final VoidCallback onAboutTap;
  final VoidCallback onAcademicTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoutTap;
  final bool isLoggingOut;

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: const SizedBox.shrink(),
      backgroundColor: AppTheme.transparent,
      toolbarHeight: 70,
      flexibleSpace: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0A0E27).withValues(alpha: 0.35),
                  Color(0xFF0A0E27).withValues(alpha: 0.08),
                ],
              ),
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.pureWhite.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
            ),
          ),
        ),
      ),
      title: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'المساعد الأكاديمي',
                style: TextStyle(
                  color: AppTheme.pureWhite,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'جامعة جرش الأهلية',
                style: TextStyle(
                  color: AppTheme.pureWhite.withValues(alpha: 0.8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        HomeNavButton(
          icon: Icons.home_rounded,
          label: 'الرئيسية',
          onTap: onHomeTap,
        ),
        HomeNavButton(
          icon: Icons.info_outline_rounded,
          label: 'الأخبار ',
          onTap: onNewsTap,
        ),
        HomeNavButton(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'الدردشة',
          onTap: onChatTap,
        ),
        HomeNavButton(
          icon: Icons.notifications_outlined,
          label: 'عن المنصة',
          onTap: onAboutTap,
        ),
        HomeNavButton(
          icon: Icons.menu_book_rounded,
          label: 'المحتوى',
          onTap: onAcademicTap,
        ),
        const SizedBox(width: 16),
        Container(
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            gradient: AppTheme.homeAcademicGradient,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.lavender.withValues(alpha: 0.3),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.person_rounded,
              color: AppTheme.pureWhite,
              size: 20,
            ),
            onPressed: onProfileTap,
            tooltip: 'الملف الشخصي',
          ),
        ),
        Container(
          margin: const EdgeInsets.only(left: 16),
          decoration: BoxDecoration(
            color: AppTheme.error.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: AppTheme.error.withValues(alpha: 0.35),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
          child: IconButton(
            icon: const Icon(
              Icons.logout_rounded,
              color: AppTheme.pureWhite,
              size: 20,
            ),
            onPressed: isLoggingOut ? null : onLogoutTap,
            tooltip: 'تسجيل الخروج',
          ),
        ),
        const SizedBox(width: 16),
      ],
    );
  }
}

class HomeNavButton extends StatelessWidget {
  const HomeNavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: TextButton.icon(
        onPressed: () => onTap(),
        icon: Icon(icon, color: AppTheme.pureWhite, size: 18),
        label: Text(
          label,
          style: const TextStyle(
            color: AppTheme.pureWhite,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        style:
            TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              foregroundColor: AppTheme.pureWhite,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ).copyWith(
              overlayColor: WidgetStateProperty.all(
                AppTheme.pureWhite.withValues(alpha: 0.12),
              ),
            ),
      ),
    );
  }
}
