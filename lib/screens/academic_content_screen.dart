import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/academic_content.dart';
import '../services/academic_content_service.dart';
import '../app_theme.dart';
import '../widgets/academic_content/content_card.dart';
import '../widgets/academic_content/search_filter.dart';
import '../widgets/academic_content/header.dart';
// app bar removed per user request

class AcademicContentScreen extends StatefulWidget {
  const AcademicContentScreen({super.key});

  @override
  State<AcademicContentScreen> createState() => _AcademicContentScreenState();
}

class _AcademicContentScreenState extends State<AcademicContentScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatingController;
  // (card-level expansion is handled inside each ContentCard now)
  String searchQuery = '';
  String selectedSpecialization = 'الكل';
  // Canonical specialization labels (aligned with admin dropdown)
  final List<String> specializations = [
    'الكل',
    'علم حاسوب',
    'شبكات الحاسوب',
    'أمن سيبراني',
    'مواد مشتركة',
  ];

  // Map each visible specialization button to possible `major` values stored in Firestore.
  // This helps when the DB uses English names, abbreviations, or slightly different phrasing.
  // Use a static const so it's always initialized (prevents null during hot-reload state reuse).
  static const Map<String, List<String>> specializationMap = {
    'الكل': <String>[],
    // Admin uses 'علم حاسوب' (no ال)
    'علم حاسوب': <String>[
      'علم حاسوب',
      'علم الحاسوب',
      'computer science',
      'computer_science',
      'cs',
      'computer science (cs)',
    ],
    'شبكات الحاسوب': <String>[
      'شبكات الحاسوب',
      'شبكات حاسوب',
      'شبكات',
      'computer networks',
      'networks',
      'networking',
    ],
    // Admin uses 'أمن سيبراني'
    'أمن سيبراني': <String>[
      'أمن سيبراني',
      'الأمن السيبراني',
      'cyber security',
      'cybersecurity',
      'security',
    ],
    'مواد مشتركة': <String>[
      'مواد مشتركة',
      'عام',
      'general',
      'shared',
      'common',
    ],
  };

  List<AcademicContent> academicContents = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _floatingController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    // shimmer controller removed — not used

    fetchContents();
  }

  @override
  void dispose() {
    _floatingController.dispose();
    // shimmer controller removed — nothing to dispose here
    super.dispose();
  }

  Future<void> _downloadFile(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('تعذر فتح الرابط', textAlign: TextAlign.center),
          backgroundColor: AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> fetchContents() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final service = AcademicContentService();
      final contents = await service.fetchAcademicContents();
      setState(() {
        academicContents = contents;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'حدث خطأ أثناء جلب البيانات';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            // 🌌 خلفية متدرجة احترافية
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0A0E27),
                    Color(0xFF1A1F3A),
                    Color(0xFF0A1929),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),

            // ✨ دوائر متحركة للخلفية
            AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                return Stack(
                  children: [
                    Positioned(
                      top: -100 + (_floatingController.value * 40),
                      left: -80,
                      child: Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.electricBlue.withOpacity(0.15),
                              AppTheme.electricBlue.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 200 - (_floatingController.value * 30),
                      right: -60,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.richGold.withOpacity(0.12),
                              AppTheme.richGold.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 100 + (_floatingController.value * 25),
                      left: 50,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.techCyan.withOpacity(0.10),
                              AppTheme.techCyan.withOpacity(0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            // Top-left home/back button (styled)
            Positioned(
              top: 12,
              left: 12,
              child: SafeArea(
                minimum: const EdgeInsets.only(top: 4),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () =>
                        Navigator.of(context).pushReplacementNamed('/home'),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.brightGold, AppTheme.richGold],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.richGold.withOpacity(0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 6),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(14),
                      ),
                      // Choose arrow direction according to current text direction (RTL -> forward)
                      child: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.arrow_back_rounded
                            : Icons.arrow_forward_rounded,

                        /*
                            ? Icons.arrow_forward_rounded
                            : Icons.arrow_back_rounded,
                             */
                        color: AppTheme.deepNavy,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 📱 المحتوى الرئيسي
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  const AcademicHeader(),

                  const SizedBox(height: 24),

                  SearchFilter(
                    searchQuery: searchQuery,
                    selectedSpecialization: selectedSpecialization,
                    specializations: specializations,
                    onSearchChanged: (v) => setState(() => searchQuery = v),
                    onSpecializationSelected: (spec) =>
                        setState(() => selectedSpecialization = spec),
                  ),

                  const SizedBox(height: 24),

                  // 📋 قائمة المحتويات
                  if (isLoading)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    AppTheme.electricBlue.withOpacity(0.2),
                                    AppTheme.richGold.withOpacity(0.2),
                                  ],
                                ),
                              ),
                              child: const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation(
                                  AppTheme.brightGold,
                                ),
                                strokeWidth: 3,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'جاري تحميل المحتوى...',
                              style: TextStyle(
                                color: AppTheme.offWhite.withOpacity(0.7),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (errorMessage != null)
                    Expanded(
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppTheme.error.withOpacity(0.2),
                              ),
                              child: const Icon(
                                Icons.error_outline_rounded,
                                color: AppTheme.error,
                                size: 48,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              errorMessage!,
                              style: const TextStyle(
                                color: AppTheme.error,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: fetchContents,
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('إعادة المحاولة'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.richGold,
                                foregroundColor: AppTheme.deepNavy,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          List<AcademicContent>
                          filtered = academicContents.where((content) {
                            // Normalize strings for more robust matching
                            final sel = selectedSpecialization.trim();
                            final majorRaw = content.major.trim();
                            final major = majorRaw.toLowerCase();

                            bool matchesMajor = false;
                            if (sel == 'الكل') {
                              matchesMajor = true;
                            } else {
                              // Check mapping first (covers English names / abbreviations / variants)
                              final mapped = specializationMap[sel] ?? [];
                              for (final m in mapped) {
                                final candidate = m.trim().toLowerCase();
                                if (candidate.isEmpty) continue;
                                if (major == candidate ||
                                    major.contains(candidate) ||
                                    candidate.contains(major)) {
                                  matchesMajor = true;
                                  break;
                                }
                              }

                              // Fallback: if mapping didn't match, try direct comparison with Arabic label
                              if (!matchesMajor) {
                                final selNormalized = sel.toLowerCase();
                                if (major == selNormalized ||
                                    major.contains(selNormalized) ||
                                    selNormalized.contains(major)) {
                                  matchesMajor = true;
                                }
                              }
                            }

                            final query = searchQuery.trim().toLowerCase();
                            final matchesSubject =
                                query.isEmpty ||
                                content.subject.trim().toLowerCase().startsWith(
                                  query,
                                );

                            return matchesMajor && matchesSubject;
                          }).toList();

                          filtered.sort(
                            (a, b) => a.subject.compareTo(b.subject),
                          );

                          if (filtered.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme.electricBlue.withOpacity(
                                            0.2,
                                          ),
                                          AppTheme.techCyan.withOpacity(0.2),
                                        ],
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.search_off_rounded,
                                      color: AppTheme.offWhite.withOpacity(0.5),
                                      size: 64,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'لا يوجد محتوى متاح',
                                    style: TextStyle(
                                      color: AppTheme.offWhite.withOpacity(0.7),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'جرب تغيير معايير البحث',
                                    style: TextStyle(
                                      color: AppTheme.offWhite.withOpacity(0.5),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 8,
                            ),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) {
                              final content = filtered[index];
                              return ContentCard(
                                content: content,
                                index: index,
                                onDownload: _downloadFile,
                              );
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Widget helpers were moved into separate files under lib/widgets/academic_content
}
