import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app_theme.dart';

/// قائمة منسدلة لاختيار التخصص
class MajorDropdown extends StatefulWidget {
  final String selectedMajor;
  final List<String> majors;
  final ValueChanged<String?> onChanged;

  const MajorDropdown({
    super.key,
    required this.selectedMajor,
    required this.majors,
    required this.onChanged,
  });

  @override
  State<MajorDropdown> createState() => _MajorDropdownState();
}

class _MajorDropdownState extends State<MajorDropdown> {
  String? _hoveredItem;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'التخصص',
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
          ),
          child: DropdownButton<String>(
            value: widget.selectedMajor,
            dropdownColor: AppTheme.primary.withValues(alpha: 0.8),
            style: GoogleFonts.cairo(fontSize: 14, color: Colors.white),
            underline: const SizedBox(),
            isExpanded: true,
            items: widget.majors.map((major) {
              return DropdownMenuItem<String>(
                value: major,
                child: MouseRegion(
                  onEnter: (_) => setState(() => _hoveredItem = major),
                  onExit: (_) => setState(() => _hoveredItem = null),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _hoveredItem == major
                          ? Colors.cyanAccent.withValues(alpha: 0.2)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: _hoveredItem == major
                          ? [
                              BoxShadow(
                                color: Colors.cyanAccent.withValues(alpha: 0.3),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      major,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: _hoveredItem == major
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
            onChanged: widget.onChanged,
          ),
        ),
      ],
    );
  }
}
