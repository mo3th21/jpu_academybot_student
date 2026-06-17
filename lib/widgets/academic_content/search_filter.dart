import 'package:flutter/material.dart';
import '../../app_theme.dart';

class SearchFilter extends StatefulWidget {
  final String searchQuery;
  final String selectedSpecialization;
  final List<String> specializations;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSpecializationSelected;

  const SearchFilter({
    super.key,
    required this.searchQuery,
    required this.selectedSpecialization,
    required this.specializations,
    required this.onSearchChanged,
    required this.onSpecializationSelected,
  });

  @override
  State<SearchFilter> createState() => _SearchFilterState();
}

class _SearchFilterState extends State<SearchFilter> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
    _controller.addListener(() {
      if (mounted) widget.onSearchChanged(_controller.text);
    });
  }

  @override
  void didUpdateWidget(covariant SearchFilter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text) {
      _controller.text = widget.searchQuery;
      _controller.selection = TextSelection.fromPosition(
        TextPosition(offset: _controller.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // Search field
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryNavy.withOpacity(0.6),
                  AppTheme.accentNavy.withOpacity(0.4),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.electricBlue.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: TextField(
              controller: _controller,
              style: const TextStyle(color: AppTheme.offWhite, fontSize: 15),
              decoration: InputDecoration(
                hintText: '🔎 ابحث عن مادة... (ابدأ بالكتابة من أول الحرف)',
                hintStyle: TextStyle(
                  color: AppTheme.offWhite.withOpacity(0.5),
                  fontSize: 15,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.brightGold,
                  size: 26,
                ),
                filled: true,
                fillColor: Colors.transparent,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
              ),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              textInputAction: TextInputAction.search,
            ),
          ),

          const SizedBox(height: 16),

          // Specializations horizontal list
          SizedBox(
            height: 46,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: widget.specializations.length,
              itemBuilder: (context, index) {
                final spec = widget.specializations[index];
                final isSelected = widget.selectedSpecialization == spec;
                return Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => widget.onSpecializationSelected(spec),
                      borderRadius: BorderRadius.circular(12),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          gradient: isSelected
                              ? const LinearGradient(
                                  colors: [
                                    AppTheme.brightGold,
                                    AppTheme.richGold,
                                  ],
                                )
                              : null,
                          color: isSelected
                              ? null
                              : AppTheme.primaryNavy.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.brightGold
                                : AppTheme.electricBlue.withOpacity(0.3),
                            width: isSelected ? 2 : 1,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.richGold.withOpacity(0.3),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected)
                              const Padding(
                                padding: EdgeInsets.only(left: 6),
                                child: Icon(
                                  Icons.check_circle_rounded,
                                  color: AppTheme.deepNavy,
                                  size: 18,
                                ),
                              ),
                            Text(
                              spec,
                              style: TextStyle(
                                color: isSelected
                                    ? AppTheme.deepNavy
                                    : AppTheme.offWhite,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
