import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../widgets/academic_content/search_filter.dart';

class CoursesListScreen extends StatefulWidget {
  const CoursesListScreen({super.key});

  @override
  State<CoursesListScreen> createState() => _CoursesListScreenState();
}

class _CoursesListScreenState extends State<CoursesListScreen> {
  String searchQuery = '';
  String selectedSpecialization = 'الكل';

  final List<String> specializations = [
    'الكل',
    'علم حاسوب',
    'أمن سيبراني',
    'شبكات الحاسوب',
    'مواد مشتركة',
  ];

  // 6 courses per specialization as requested
  final Map<String, List<String>> coursesBySpec = {
    'علم حاسوب': [
      'بحوث العمليات',
      'هندسة البرمجيات',
      'تحليل و تصميم النظم',
      'الرسم بالحاسوب',
      'نظم استرجاع البيانات',
      'برمجة متقدمة',
    ],
    'أمن سيبراني': [
      'مبادئ الامن السيبراني',
      'نظرية التشفير',
      'امن التجارة الالكترونية',
      'السلامة و المصادقة للبيانات',
      'تحليلات البيانات',
      'لينكس',
    ],
    'شبكات الحاسوب': [
      'إدارة الشبكات',
      'بروتوكولات الشبكات',
      'امن الشبكات',
      'توثيق و تقييم الشبكات',
      'برمجة الشبكات',
      'تحليل الأدلة الجنائية للشبكات',
    ],
    'مواد مشتركة': [
      'مقدمة في لغات البرمجة',
      'الرياضيات المتقطعة',
      'امن المعلومات',
      'الجبر الخطي',
      'قواعد البيانات',
      'شبكات الحاسوب',
    ],
  };

  List<MapEntry<String, String>> get filteredCourses {
    final entries = <MapEntry<String, String>>[];
    coursesBySpec.forEach((spec, list) {
      for (final c in list) {
        entries.add(MapEntry(spec, c));
      }
    });

    final q = searchQuery.trim().toLowerCase();
    return entries.where((e) {
      final matchesSpec =
          selectedSpecialization == 'الكل' || e.key == selectedSpecialization;
      // match only from the start of the course name (user requested starts-with search)
      final matchesQuery = q.isEmpty || e.value.toLowerCase().startsWith(q);
      return matchesSpec && matchesQuery;
    }).toList();
  }

  void _openCourseChat(String course, String spec) {
    Navigator.of(
      context,
    ).pushNamed('/course_chat', arguments: {'course': course, 'spec': spec});
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredCourses;
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount;
    if (width >= 1200) {
      crossAxisCount = 5;
    } else if (width >= 900) {
      crossAxisCount = 4;
    } else if (width >= 600) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 2;
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0A0E27), Color(0xFF1A1F3A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'شات المساقات',
                            style: TextStyle(
                              color: AppTheme.offWhite,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(
                            context,
                          ).pushReplacementNamed('/home'),
                          icon: Icon(
                            Icons.home_rounded,
                            color: AppTheme.brightGold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  SearchFilter(
                    searchQuery: searchQuery,
                    selectedSpecialization: selectedSpecialization,
                    specializations: specializations,
                    onSearchChanged: (v) => setState(() => searchQuery = v),
                    onSpecializationSelected: (s) =>
                        setState(() => selectedSpecialization = s),
                  ),

                  const SizedBox(height: 12),

                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: GridView.builder(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: crossAxisCount,
                          mainAxisSpacing: 25,
                          crossAxisSpacing: 25,
                          childAspectRatio: 1.0,
                        ),
                        itemCount: items.length,
                        itemBuilder: (context, idx) {
                          final entry = items[idx];
                          return _CourseCard(
                            title: entry.value,
                            spec: entry.key,
                            onTap: () =>
                                _openCourseChat(entry.value, entry.key),
                          );
                        },
                      ),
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
}

class _CourseCard extends StatelessWidget {
  final String title;
  final String spec;
  final VoidCallback onTap;

  const _CourseCard({
    required this.title,
    required this.spec,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final titleStyle =
        Theme.of(context).textTheme.titleMedium?.copyWith(
          color: AppTheme.pureWhite,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          height: 1.4,
          shadows: const [
            Shadow(color: Colors.black54, blurRadius: 12, offset: Offset(3, 3)),
          ],
        ) ??
        const TextStyle(
          color: AppTheme.pureWhite,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          height: 1.4,
        );

    final specStyle =
        Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppTheme.brightGold,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          shadows: const [
            Shadow(color: Colors.black45, blurRadius: 8, offset: Offset(2, 2)),
          ],
        ) ??
        const TextStyle(
          color: AppTheme.brightGold,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        );

    return MouseRegion(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(25),
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.richGold.withOpacity(0.4),
                        blurRadius: 30,
                        spreadRadius: 3,
                        offset: const Offset(0, 20),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.6),
                        blurRadius: 40,
                        spreadRadius: 8,
                        offset: const Offset(0, 25),
                      ),
                      BoxShadow(
                        color: AppTheme.electricBlue.withOpacity(0.2),
                        blurRadius: 15,
                        spreadRadius: -2,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),

                Transform(
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.002)
                    ..rotateX(0.05)
                    ..rotateY(-0.02),
                  alignment: Alignment.center,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppTheme.primaryNavy,
                          AppTheme.accentNavy,
                          AppTheme.deepNavy,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: AppTheme.richGold.withOpacity(0.6),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.electricBlue.withOpacity(0.4),
                          blurRadius: 25,
                          spreadRadius: 2,
                          offset: const Offset(-8, -8),
                        ),
                        BoxShadow(
                          color: Colors.black.withOpacity(0.8),
                          blurRadius: 25,
                          spreadRadius: 2,
                          offset: const Offset(8, 8),
                        ),
                        BoxShadow(
                          color: Colors.white.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: -5,
                          offset: const Offset(-3, -3),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Stack(
                      children: [
                        Positioned(
                          top: -20,
                          right: -20,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppTheme.electricBlue.withOpacity(0.15),
                                  Colors.transparent,
                                ],
                                stops: const [0.1, 0.8],
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          top: -40,
                          left: -40,
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withOpacity(0.15),
                                  Colors.transparent,
                                ],
                                stops: const [0.1, 0.7],
                              ),
                            ),
                          ),
                        ),

                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppTheme.brightGold,
                                    AppTheme.richGold,
                                    AppTheme.mutedGold,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.richGold.withOpacity(0.6),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.school_rounded,
                                color: AppTheme.deepNavy,
                                size: 30,
                              ),
                            ),

                            const SizedBox(height: 15),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title,
                                    style: titleStyle,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  const SizedBox(height: 12),

                                  Container(
                                    height: 4,
                                    width: 70,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppTheme.electricBlue,
                                          AppTheme.skyBlue,
                                          AppTheme.techCyan,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppTheme.electricBlue
                                              .withOpacity(0.6),
                                          blurRadius: 15,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 15),

                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.black.withOpacity(0.7),
                                    Colors.black.withOpacity(0.4),
                                    Colors.black.withOpacity(0.3),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppTheme.brightGold.withOpacity(0.6),
                                  width: 2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.6),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  ),
                                  BoxShadow(
                                    color: AppTheme.richGold.withOpacity(0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, -3),
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.1),
                                    blurRadius: 5,
                                    spreadRadius: -2,
                                    offset: const Offset(0, -2),
                                  ),
                                ],
                              ),
                              child: Text(
                                spec,
                                style: specStyle,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        Positioned(
                          top: 0,
                          left: 0,
                          child: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(25),
                                bottomRight: Radius.circular(50),
                              ),
                              gradient: RadialGradient(
                                colors: [
                                  AppTheme.electricBlue.withOpacity(0.4),
                                  Colors.transparent,
                                ],
                                stops: const [0.1, 0.8],
                              ),
                              border: Border.all(
                                color: AppTheme.electricBlue.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                          ),
                        ),

                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(40),
                                bottomRight: Radius.circular(25),
                              ),
                              gradient: RadialGradient(
                                colors: [
                                  AppTheme.brightGold.withOpacity(0.3),
                                  Colors.transparent,
                                ],
                                stops: const [0.1, 0.8],
                              ),
                              border: Border.all(
                                color: AppTheme.brightGold.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
