import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../models/student.dart';

/// يعرض لوحة جانبية لبيانات الملف الشخصي مع عناصر التحكم الشائعة.
class HomeProfileDrawer extends StatelessWidget {
  const HomeProfileDrawer({
    super.key,
    required this.student,
    required this.isLoading,
    required this.isLoggingOut,
    required this.onClose,
    required this.onLogout,
    this.onRefreshProfile,
  });

  final Student? student;
  final bool isLoading;
  final bool isLoggingOut;
  final VoidCallback onClose;
  final VoidCallback onLogout;
  final Future<void> Function()? onRefreshProfile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Drawer(
      backgroundColor: AppTheme.platformCardBottom,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'الملف الشخصي',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: AppTheme.pureWhite,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (onRefreshProfile != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: isLoading ? null : () => onRefreshProfile!(),
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppTheme.newsGold,
                    ),
                    label: Text(
                      'تحديث البيانات',
                      style: TextStyle(
                        color: AppTheme.newsGold.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Expanded(child: _buildContent(context, theme)),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: isLoggingOut ? null : onLogout,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: AppTheme.error.withValues(alpha: 0.85),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(
                  Icons.logout_rounded,
                  color: AppTheme.pureWhite,
                ),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    color: AppTheme.pureWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ThemeData theme) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.newsGold),
      );
    }

    if (student == null) {
      return Center(
        child: Text(
          'لا تتوفر بيانات للعرض حالياً.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppTheme.pureWhite.withValues(alpha: 0.75),
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    final avatarInitial = _extractInitial(student!);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 110,
            height: 110,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [AppTheme.lavender, AppTheme.lavenderLight],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.deepNavy.withValues(alpha: 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Text(
              avatarInitial,
              style: const TextStyle(
                color: AppTheme.pureWhite,
                fontSize: 44,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            student!.displayName,
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppTheme.pureWhite,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            student!.email,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.pureWhite.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          _InfoTile(
            icon: Icons.phone_rounded,
            label: 'رقم الهاتف',
            value: student!.phoneNumber.isEmpty
                ? 'غير متوفر'
                : student!.phoneNumber,
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.school_rounded,
            label: 'التخصص',
            value: student!.major.isEmpty ? 'غير محدد' : student!.major,
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.calendar_month_rounded,
            label: 'تاريخ التسجيل',
            value: _formatDate(student!.createdAt),
          ),
          const SizedBox(height: 12),
          _InfoTile(
            icon: Icons.update_rounded,
            label: 'آخر تحديث',
            value: _formatDate(student!.updatedAt),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

String _extractInitial(Student student) {
  final name = student.displayName.trim();
  if (name.isNotEmpty) {
    return name.substring(0, 1);
  }

  final email = student.email.trim();
  if (email.isNotEmpty) {
    return email.substring(0, 1);
  }

  return '?';
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppTheme.platformCardBottom.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.pureWhite.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepNavy.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.newsGold, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: AppTheme.pureWhite.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppTheme.pureWhite,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
