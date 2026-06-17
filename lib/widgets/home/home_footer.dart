import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'link_opener_stub.dart'
    if (dart.library.html) 'link_opener_web.dart'
    as web_link_opener;
import '../../app_theme.dart';

class HomeFooter extends StatelessWidget {
  const HomeFooter({super.key});

  Future<void> _launchUrlString(String urlString) async {
    final uri = Uri.parse(urlString);
    if (kIsWeb && web_link_opener.openUrlInNewTab(urlString)) {
      return;
    }

    if (!await launchUrl(uri, mode: LaunchMode.platformDefault)) {
      debugPrint('⚠️ Could not launch $urlString');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppTheme.homeFooterGradient),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 15),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return constraints.maxWidth > 900
                    ? _buildWideLayout()
                    : _buildNarrowLayout();
              },
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildWideLayout() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: _buildEducationalLinks()),
        const SizedBox(width: 30),
        Expanded(flex: 2, child: _buildImportantLinks()),
        const SizedBox(width: 30),
        Expanded(
          child: Column(
            children: [
              _buildContactInfo(),
              const SizedBox(height: 15),
              _buildLogo(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNarrowLayout() {
    return Column(
      children: [
        _buildLogo(),
        const SizedBox(height: 25),
        _buildEducationalLinks(),
        const SizedBox(height: 25),
        _buildImportantLinks(),
        const SizedBox(height: 25),
        _buildContactInfo(),
      ],
    );
  }

  Widget _buildEducationalLinks() {
    const links = [
      {'name': 'EdX', 'url': 'https://www.edx.org/'},
      {'name': 'Coursera', 'url': 'https://www.coursera.org/'},
      {'name': 'رواق', 'url': 'https://www.rwaq.org/'},
      {'name': 'تيرا كورسس', 'url': 'https://teracourses.com/ar'},
      {'name': 'Khan Academy', 'url': 'https://www.khanacademy.org/'},
      {'name': 'Academic Earth', 'url': 'https://academicearth.org'},
      {'name': 'FutureLearn', 'url': 'https://www.futurelearn.com'},
      {'name': 'Udemy', 'url': 'https://www.udemy.com'},
      {'name': 'NPTEL', 'url': 'https://nptel.ac.in'},
      {'name': 'MIT OpenCourseWare', 'url': 'https://ocw.mit.edu'},
      {'name': 'OpenLearn', 'url': 'https://www.open.edu/openlearn/'},
      {'name': 'Alison', 'url': 'https://alison.com'},
      {'name': 'Class Central', 'url': 'https://www.classcentral.com'},
      {'name': 'Stanford Online', 'url': 'https://online.stanford.edu'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('روابط تعليمية'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: links
              .map((link) => _buildLink(link['name']!, link['url']!))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildImportantLinks() {
    const links = [
      {'name': 'منصة المحاضرات', 'url': 'http://www.jpu.edu.jo/lms2/'},
      {'name': 'منصة الاختبارات', 'url': 'http://www.jpu.edu.jo/exam/'},
      {
        'name': 'تخصصات ورسوم الساعات',
        'url': 'http://onlineregistration.jpu.edu.jo/ershad/files/adv.pdf',
      },
      {
        'name': 'منصة الالتحاق الالكتروني',
        'url': 'http://www.class.jpu.edu.jo/admission',
      },
      {
        'name': 'استبانة الموظفين',
        'url':
            'https://docs.google.com/forms/d/e/1FAIpQLSd8UW0W9hhuzCHBhMvoLnDWYnf2pVrrKNbDMV9P2H9082msyQ/viewform',
      },
      {
        'name': 'تقويم الجامعي',
        'url': 'http://onlineregistration.jpu.edu.jo/ershad/files/cal.pdf',
      },
      {
        'name': 'بوابة الطلبة',
        'url': 'http://onlineregistration.jpu.edu.jo/ershad/files/cal.pdf',
      },
      {
        'name': 'بوابة المدرسين',
        'url': 'http://onlineregistration.jpu.edu.jo/ershad/tech/login.aspx',
      },
      {
        'name': 'دليل الطالب',
        'url': 'http://onlineregistration.jpu.edu.jo/ershad/files/stum.pdf',
      },
      {'name': 'دار المنظومه', 'url': 'https://mandumah.com/'},
      {'name': 'ابيسكو EBSCO', 'url': 'https://login.ebsco.com/'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('روابط تهمك'),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: links
              .map((link) => _buildLink(link['name']!, link['url']!))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              gradient: AppTheme.homeSectionAccentGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(title, style: AppTheme.arabicSectionTitleStyle),
        ],
      ),
    );
  }

  Widget _buildLink(String text, String url) {
    return SizedBox(
      width: 180,
      child: Material(
        color: AppTheme.transparent,
        child: InkWell(
          onTap: () => _launchUrlString(url),
          borderRadius: BorderRadius.circular(8),
          hoverColor: AppTheme.pureWhite.withValues(alpha: 0.1),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
            child: Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    gradient: AppTheme.homeSectionAccentGradient,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(
                    Icons.arrow_right,
                    size: 14,
                    color: AppTheme.pureWhite,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text(text, style: AppTheme.arabicLinkStyle)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.platformCardTop.withValues(alpha: 0.9),
            AppTheme.platformCardBottom.withValues(alpha: 0.85),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.pureWhite.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('تواصل معنا'),
          const SizedBox(height: 20),
          _buildContactItem(
            icon: Icons.location_on_rounded,
            title: 'موقعنا',
            text: 'جامعة جرش، طريق اربد عمان الدولي',
            gradient: const [AppTheme.lavender, AppTheme.electricBlue],
          ),
          _buildContactItem(
            icon: Icons.phone_rounded,
            title: 'اتصل بنا',
            text: '+962(2)6350521',
            gradient: const [AppTheme.lavender, AppTheme.skyBlue],
            url: 'tel:+96226350521',
          ),
          _buildContactItem(
            icon: Icons.email_rounded,
            title: 'راسلنا',
            text: 'info@jpu.edu.jo',
            gradient: const [AppTheme.coral, AppTheme.deepCoral],
            url: 'mailto:info@jpu.edu.jo',
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  Widget _buildContactItem({
    required IconData icon,
    required String title,
    required String text,
    required List<Color> gradient,
    String? url,
  }) {
    final content = Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: gradient.first.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(icon, size: 20, color: AppTheme.pureWhite),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.arabicSectionTitleStyle.copyWith(
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: AppTheme.arabicLinkStyle.copyWith(height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    if (url == null || url.isEmpty) {
      return content;
    }

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _launchUrlString(url),
        child: content,
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.platformCardBottom,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.platformCardBottom.withValues(alpha: 0.8),
          width: 6,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepNavy.withValues(alpha: 0.3),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(18),
      child: ClipOval(
        child: Image.asset(
          'img/2.jpeg',
          width: 170,
          height: 170,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: AppTheme.platformCardBottom,
      child: Center(
        child: Text(
          '© ${DateTime.now().year} جامعة جرش. جميع الحقوق محفوظة',
          style: AppTheme.arabicCaptionStyle,
        ),
      ),
    );
  }
}
