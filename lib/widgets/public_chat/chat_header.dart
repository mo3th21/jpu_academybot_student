import 'package:flutter/material.dart';
import '../../app_theme.dart';

class ChatHeader extends StatelessWidget {
  final bool wide;
  final bool showSidebar;
  final VoidCallback onToggleSidebar;

  const ChatHeader({
    super.key,
    required this.wide,
    required this.showSidebar,
    required this.onToggleSidebar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.deepNavy.withOpacity(0.4), AppTheme.transparent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        border: Border(
          bottom: BorderSide(color: AppTheme.pureWhite.withOpacity(0.1)),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              if (!wide)
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.pureWhite.withOpacity(0.1),
                  ),
                  child: IconButton(
                    icon: Icon(
                      showSidebar
                          ? Icons.menu_open_rounded
                          : Icons.menu_rounded,
                      color: AppTheme.pureWhite,
                      size: 24,
                    ),
                    onPressed: onToggleSidebar,
                  ),
                ),
              if (!wide) const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppTheme.electricBlue, AppTheme.skyBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.electricBlue.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.psychology_rounded,
                  color: AppTheme.pureWhite,
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المساعد الأكاديمي',
                    style: TextStyle(
                      color: AppTheme.pureWhite,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    'متاح للمساعدة',
                    style: TextStyle(
                      color: AppTheme.pureWhite.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
