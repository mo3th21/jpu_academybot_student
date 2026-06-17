import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';

/// Widget لعرض الرسائل بتنسيق احترافي مع دعم الكود والعناوين والقوائم
class FormattedMessage extends StatelessWidget {
  final String text;
  final Color textColor;

  const FormattedMessage({
    required this.text,
    required this.textColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final parts = _parseMessage(text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts.map((part) {
        if (part['type'] == 'code') {
          return _buildCodeBlock(
            part['content'] as String,
            part['language'] as String?,
          );
        } else if (part['type'] == 'inline_code') {
          return _buildInlineCode(part['content'] as String);
        } else if (part['type'] == 'heading') {
          return _buildHeading(part['content'] as String, part['level'] as int);
        } else if (part['type'] == 'list') {
          return _buildListItem(part['content'] as String);
        } else {
          return _buildText(part['content'] as String);
        }
      }).toList(),
    );
  }

  List<Map<String, dynamic>> _parseMessage(String text) {
    // إزالة النجوم ** من النص تمامًا
    text = text.replaceAll('**', '');
    text = text.replaceAll('*', '');

    final List<Map<String, dynamic>> parts = [];
    final lines = text.split('\n');
    StringBuffer currentText = StringBuffer();
    StringBuffer codeBlock = StringBuffer();
    String? codeLanguage;
    bool inCodeBlock = false;

    for (var line in lines) {
      // كود متعدد الأسطر ```language ... ```
      if (line.trim().startsWith('```')) {
        if (inCodeBlock) {
          // نهاية الكود
          parts.add({
            'type': 'code',
            'content': codeBlock.toString().trim(),
            'language': codeLanguage,
          });
          codeBlock.clear();
          codeLanguage = null;
          inCodeBlock = false;
        } else {
          // بداية الكود
          if (currentText.isNotEmpty) {
            parts.add({'type': 'text', 'content': currentText.toString()});
            currentText.clear();
          }
          inCodeBlock = true;
          codeLanguage = line.trim().substring(3).trim();
          if (codeLanguage.isEmpty) codeLanguage = null;
        }
        continue;
      }

      if (inCodeBlock) {
        codeBlock.writeln(line);
        continue;
      }

      // عناوين # ## ###
      if (line.trim().startsWith('#')) {
        if (currentText.isNotEmpty) {
          parts.add({'type': 'text', 'content': currentText.toString()});
          currentText.clear();
        }
        final level = line.indexOf(' ');
        parts.add({
          'type': 'heading',
          'content': line.substring(level + 1).trim(),
          'level': level,
        });
        continue;
      }

      // قوائم - •
      if (line.trim().startsWith('-') || line.trim().startsWith('•')) {
        if (currentText.isNotEmpty) {
          parts.add({'type': 'text', 'content': currentText.toString()});
          currentText.clear();
        }
        parts.add({'type': 'list', 'content': line.substring(1).trim()});
        continue;
      }

      // كود سطر واحد `code`
      if (line.contains('`')) {
        final regex = RegExp(r'`([^`]+)`');
        if (regex.hasMatch(line)) {
          final matches = regex.allMatches(line);
          int lastIndex = 0;
          for (var match in matches) {
            if (match.start > lastIndex) {
              currentText.write(line.substring(lastIndex, match.start));
            }
            if (currentText.isNotEmpty) {
              parts.add({'type': 'text', 'content': currentText.toString()});
              currentText.clear();
            }
            parts.add({'type': 'inline_code', 'content': match.group(1) ?? ''});
            lastIndex = match.end;
          }
          if (lastIndex < line.length) {
            currentText.write(line.substring(lastIndex));
          }
          currentText.write('\n');
          continue;
        }
      }

      currentText.writeln(line);
    }

    if (inCodeBlock && codeBlock.isNotEmpty) {
      parts.add({
        'type': 'code',
        'content': codeBlock.toString().trim(),
        'language': codeLanguage,
      });
    }

    if (currentText.isNotEmpty) {
      parts.add({'type': 'text', 'content': currentText.toString()});
    }

    return parts;
  }

  Widget _buildCodeBlock(String code, String? language) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF1A1A1A), const Color(0xFF252525)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.electricBlue.withOpacity(0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.electricBlue.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header مع اسم اللغة وزر النسخ
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.4),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(13),
                topRight: Radius.circular(13),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.code_rounded,
                      size: 16,
                      color: AppTheme.electricBlue,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      language ?? 'code',
                      style: TextStyle(
                        color: AppTheme.electricBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: code));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.electricBlue.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.content_copy_rounded,
                          size: 14,
                          color: AppTheme.electricBlue,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'نسخ',
                          style: TextStyle(
                            color: AppTheme.electricBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // الكود نفسه
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              code,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: Color(0xFFD4D4D4),
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInlineCode(String code) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [const Color(0xFF1A1A1A), const Color(0xFF252525)],
        ),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppTheme.electricBlue.withOpacity(0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.electricBlue.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        code,
        textDirection: TextDirection.ltr, // الكود دائمًا LTR
        style: const TextStyle(
          fontFamily: 'monospace',
          color: Color(0xFFE0E0E0),
          fontSize: 13,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _buildHeading(String text, int level) {
    final size = level <= 1 ? 20.0 : (level == 2 ? 18.0 : 16.0);
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);

    return Container(
      margin: const EdgeInsets.only(top: 14, bottom: 10),
      padding: EdgeInsets.only(
        bottom: 6,
        right: isArabic ? 8 : 0,
        left: isArabic ? 0 : 8,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.electricBlue.withOpacity(0.3),
            width: 2,
          ),
        ),
      ),
      child: Text(
        text,
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        textAlign: isArabic ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          color: AppTheme.electricBlue,
          fontSize: size,
          fontWeight: FontWeight.bold,
          height: 1.5,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildListItem(String text) {
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);

    return Padding(
      padding: EdgeInsets.only(
        bottom: 8,
        right: isArabic ? 12 : 0,
        left: isArabic ? 0 : 12,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: 7,
              left: isArabic ? 0 : 10,
              right: isArabic ? 10 : 0,
            ),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.electricBlue, AppTheme.skyBlue],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.electricBlue.withOpacity(0.4),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Text(
              text,
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              textAlign: isArabic ? TextAlign.right : TextAlign.left,
              style: TextStyle(color: textColor, fontSize: 15, height: 1.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildText(String text) {
    if (text.trim().isEmpty) return const SizedBox.shrink();

    // اكتشاف اللغة تلقائيًا (عربي أو إنجليزي)
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);

    return Padding(
      padding: const EdgeInsets.only(bottom: 6, top: 2),
      child: SelectableText(
        text.trim(),
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        textAlign: isArabic ? TextAlign.right : TextAlign.left,
        style: TextStyle(
          color: textColor,
          fontSize: 15,
          height: 1.75,
          fontWeight: FontWeight.w400,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
