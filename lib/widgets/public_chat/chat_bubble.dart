import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import 'chat_message.dart';
import 'file_image.dart';
import 'formatted_message.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  const ChatBubble({required this.message, super.key});

  @override
  Widget build(BuildContext context) {
    final isBot = message.isBot;
    final Color bubbleColor = isBot
        ? Colors.white.withOpacity(0.1)
        : Colors.white;
    final Color textColor = isBot ? Colors.white : Colors.white;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: isBot
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isBot) ...[_buildAvatar(true), const SizedBox(width: 12)],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.75,
              ),
              child: Column(
                crossAxisAlignment: isBot
                    ? CrossAxisAlignment.start
                    : CrossAxisAlignment.end,
                children: [
                  if (!isBot) ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6, right: 12),
                      child: Text(
                        'أنت',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                  Stack(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: isBot ? bubbleColor : const Color(0xFF5BA3FF),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(20),
                            topRight: const Radius.circular(20),
                            bottomLeft: Radius.circular(isBot ? 5 : 20),
                            bottomRight: Radius.circular(isBot ? 20 : 5),
                          ),
                          border: Border.all(
                            color: isBot
                                ? Colors.white.withOpacity(0.1)
                                : Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isBot
                                  ? Colors.black.withOpacity(0.1)
                                  : Colors.black.withOpacity(0.15),
                              blurRadius: isBot ? 10 : 15,
                              offset: Offset(0, isBot ? 5 : 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // عرض الصورة إذا موجودة - مع فحص إضافي للتأكد
                            if (message.isImage && !_isPdfOrDocument()) ...[
                              _buildImageAttachment(context),
                              if (message.text != null &&
                                  message.text!.isNotEmpty)
                                const SizedBox(height: 12),
                            ],
                            // عرض الملف إذا موجود أو إذا كان PDF تم تصنيفه خطأً كصورة
                            if (message.isFile ||
                                (message.isImage && _isPdfOrDocument())) ...[
                              _buildFileAttachment(textColor),
                              if (message.text != null &&
                                  message.text!.isNotEmpty)
                                const SizedBox(height: 12),
                            ],
                            // عرض النص إذا موجود
                            if (message.text != null &&
                                message.text!.isNotEmpty)
                              (isBot
                                  ? FormattedMessage(
                                      text: message.text!,
                                      textColor: textColor,
                                    )
                                  : SelectableText(
                                      message.text!,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 15,
                                        height: 1.6,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // الوقت وزر النسخ
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          left: isBot ? 0 : 0,
                          right: isBot ? 0 : 0,
                        ),
                        child: Text(
                          _formatTime(message.timestamp),
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 11,
                          ),
                        ),
                      ),

                      // زر نسخ الرسالة كاملة
                      if (message.text != null && message.text!.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(
                              ClipboardData(text: message.text!),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('تم نسخ الرسالة ✓'),
                                duration: const Duration(seconds: 2),
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: AppTheme.electricBlue,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppTheme.electricBlue.withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.content_copy_rounded,
                                  size: 13,
                                  color: AppTheme.electricBlue,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  'نسخ الرسالة',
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
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (!isBot) ...[const SizedBox(width: 12), _buildAvatar(false)],
        ],
      ),
    );
  }

  Widget _buildImageAttachment(BuildContext context) {
    final path = message.imagePath;
    final Uint8List? bytes = message.bytes;
    final fileName = message.fileName ?? 'صورة';
    final fileNameLower = fileName.toLowerCase();

    // Debug print
    print(
      '📸 _buildImageAttachment called: fileName=$fileName, bytes length=${bytes?.length}',
    );
    if (bytes != null && bytes.length > 4) {
      print(
        '   First bytes: ${bytes[0]}, ${bytes[1]}, ${bytes[2]}, ${bytes[3]}',
      );
    }

    // استبعاد ملفات PDF وال documents بشكل صريح
    if (fileNameLower.endsWith('.pdf') ||
        fileNameLower.endsWith('.doc') ||
        fileNameLower.endsWith('.docx') ||
        fileNameLower.endsWith('.xls') ||
        fileNameLower.endsWith('.xlsx') ||
        fileNameLower.endsWith('.txt')) {
      print('   ❌ Detected document file by extension, showing as file icon');
      return _buildFileAttachment(Colors.white);
    }

    // فحص MIME type إذا كان موجود
    if (message.mimeType != null && !message.mimeType!.startsWith('image')) {
      print('   ❌ Detected non-image by MIME type: ${message.mimeType}');
      return _buildFileAttachment(Colors.white);
    }

    // فحص bytes للتأكد من أنها ليست PDF أو ملف آخر
    if (bytes != null && bytes.length > 10) {
      // فحص PDF signature: %PDF-
      if (bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46) {
        print('   ❌ Detected PDF by signature, showing as file icon');
        return _buildFileAttachment(Colors.white);
      }
      // فحص ZIP/DOCX signature: PK
      if (bytes[0] == 0x50 && bytes[1] == 0x4B) {
        print('   ❌ Detected ZIP/DOCX by signature, showing as file icon');
        return _buildFileAttachment(Colors.white);
      }
    }

    // التحقق من أن الملف صورة فعلياً
    final isActualImage =
        fileNameLower.endsWith('.png') ||
        fileNameLower.endsWith('.jpg') ||
        fileNameLower.endsWith('.jpeg') ||
        fileNameLower.endsWith('.jpe') ||
        fileNameLower.endsWith('.jfif') ||
        fileNameLower.endsWith('.gif') ||
        fileNameLower.endsWith('.webp') ||
        fileNameLower.endsWith('.bmp') ||
        fileNameLower.endsWith('.svg');

    // إذا لم يكن صورة، عرضه كملف
    if (!isActualImage) {
      return _buildFileAttachment(Colors.white);
    }

    Widget imageWidget;
    if (bytes != null) {
      // فحص نهائي: تأكد من أن البايتات ليست PDF أو ملف آخر
      if (bytes.length > 10) {
        // PDF signature check
        if (bytes[0] == 0x25 &&
            bytes[1] == 0x50 &&
            bytes[2] == 0x44 &&
            bytes[3] == 0x46) {
          print('   ❌ FINAL CHECK: PDF detected before Image.memory!');
          return _buildFileAttachment(Colors.white);
        }
        // ZIP/DOCX signature check
        if (bytes[0] == 0x50 && bytes[1] == 0x4B) {
          print('   ❌ FINAL CHECK: ZIP/DOCX detected before Image.memory!');
          return _buildFileAttachment(Colors.white);
        }
      }

      print('   ✅ Proceeding to Image.memory');
      imageWidget = Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) {
          print('   ⚠️ Image.memory errorBuilder triggered: $e');
          return _buildImageErrorWidget();
        },
      );
    } else {
      imageWidget = fileOrMemoryImage(bytes, path, fit: BoxFit.cover);
      if (imageWidget is SizedBox) {
        imageWidget = _buildImageErrorWidget();
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: GestureDetector(
        onTap: () {
          if (bytes == null && (path == null || path.isEmpty)) return;
          showDialog(
            context: context,
            builder: (_) => Dialog(
              backgroundColor: Colors.transparent,
              child: InteractiveViewer(
                child: fileOrMemoryImage(bytes, path, fit: BoxFit.contain),
              ),
            ),
          );
        },
        child: Container(
          height: 150,
          width: 150,
          color: Colors.black12,
          child: imageWidget,
        ),
      ),
    );
  }

  Widget _buildImageErrorWidget() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.broken_image_rounded,
            size: 40,
            color: Colors.white.withOpacity(0.5),
          ),
          const SizedBox(height: 8),
          Text(
            'لا يمكن عرض الصورة',
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileAttachment(Color textColor) {
    // تحديد نوع الملف والأيقونة المناسبة
    // محاولة الحصول على اسم الملف من fileName أو uploadedUrl
    String fileName = message.fileName ?? '';

    // إذا لم يكن fileName موجود، حاول استخراجه من uploadedUrl
    if (fileName.isEmpty &&
        message.uploadedUrl != null &&
        message.uploadedUrl!.isNotEmpty) {
      try {
        final url = Uri.parse(message.uploadedUrl!);
        final pathSegments = url.pathSegments;
        if (pathSegments.isNotEmpty) {
          // البحث عن segment يحتوي على امتداد ملف
          for (var segment in pathSegments.reversed) {
            if (segment.contains('.')) {
              fileName = Uri.decodeComponent(segment.split('?').first);
              break;
            }
          }
        }
      } catch (e) {
        // في حالة فشل parsing، استخدم اسم افتراضي
      }
    }

    if (fileName.isEmpty) fileName = 'ملف';

    final extension = fileName.split('.').last.toLowerCase();

    IconData fileIcon;
    Color iconColor;
    String fileType;

    switch (extension) {
      case 'pdf':
        fileIcon = Icons.picture_as_pdf_rounded;
        iconColor = const Color(0xFFE53935); // أحمر
        fileType = 'PDF';
        break;
      case 'doc':
      case 'docx':
        fileIcon = Icons.description_rounded;
        iconColor = const Color(0xFF1976D2); // أزرق Word
        fileType = 'Word';
        break;
      case 'ppt':
      case 'pptx':
        fileIcon = Icons.slideshow_rounded;
        iconColor = const Color(0xFFD84315); // برتقالي PowerPoint
        fileType = 'PowerPoint';
        break;
      case 'xls':
      case 'xlsx':
        fileIcon = Icons.table_chart_rounded;
        iconColor = const Color(0xFF388E3C); // أخضر Excel
        fileType = 'Excel';
        break;
      case 'txt':
        fileIcon = Icons.text_snippet_rounded;
        iconColor = const Color(0xFF757575); // رمادي
        fileType = 'Text';
        break;
      case 'zip':
      case 'rar':
      case '7z':
        fileIcon = Icons.folder_zip_rounded;
        iconColor = const Color(0xFFF57C00); // برتقالي
        fileType = 'Archive';
        break;
      default:
        fileIcon = Icons.insert_drive_file_rounded;
        iconColor = AppTheme.electricBlue;
        fileType = extension.toUpperCase();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: iconColor.withOpacity(0.3), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // أيقونة الملف
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(fileIcon, color: iconColor, size: 32),
          ),
          const SizedBox(width: 16),

          // معلومات الملف
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // نوع الملف
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    fileType,
                    style: TextStyle(
                      color: iconColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // اسم الملف
                Text(
                  fileName,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // رسالة توضيحية حسب نوع الملف
                Row(
                  children: [
                    Icon(
                      (extension == 'pdf' ||
                              extension == 'txt' ||
                              extension == 'docx' ||
                              extension == 'xlsx')
                          ? Icons.check_circle_outline_rounded
                          : Icons.info_outline_rounded,
                      size: 14,
                      color:
                          (extension == 'pdf' ||
                              extension == 'txt' ||
                              extension == 'docx' ||
                              extension == 'xlsx')
                          ? Colors.green.withOpacity(0.8)
                          : Colors.orange.withOpacity(0.8),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        (extension == 'pdf' ||
                                extension == 'txt' ||
                                extension == 'docx' ||
                                extension == 'xlsx')
                            ? 'يتم استخراج وتحليل المحتوى تلقائياً ✓'
                            : (extension == 'ppt' || extension == 'pptx')
                            ? 'PowerPoint غير مدعوم. انسخ المحتوى والصقه.'
                            : (extension == 'doc' || extension == 'xls')
                            ? 'ملف قديم غير مدعوم. استخدم .docx أو .xlsx'
                            : 'انسخ المحتوى المهم والصقه كنص.',
                        style: TextStyle(
                          color: textColor.withOpacity(0.7),
                          fontSize: 11,
                          height: 1.3,
                        ),
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isBot) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: isBot
            ? const LinearGradient(
                colors: [AppTheme.electricBlue, Color(0xFF6C8CFF)],
              )
            : const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
              ),
        boxShadow: [
          BoxShadow(
            color: (isBot ? AppTheme.electricBlue : Color(0xFFFFD700))
                .withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        isBot ? Icons.auto_awesome_rounded : Icons.person_rounded,
        color: Colors.white,
        size: 18,
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  // فحص إذا كانت الرسالة تحتوي على PDF أو مستند
  bool _isPdfOrDocument() {
    final bytes = message.bytes;
    final fileName = message.fileName;

    // فحص البايتات أولاً
    if (bytes != null && bytes.length > 10) {
      // PDF signature: %PDF-
      if (bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46) {
        return true;
      }
      // ZIP/DOCX signature: PK
      if (bytes[0] == 0x50 && bytes[1] == 0x4B) {
        return true;
      }
    }

    // فحص اسم الملف
    if (fileName != null && fileName.isNotEmpty) {
      final lower = fileName.toLowerCase();
      if (lower.endsWith('.pdf') ||
          lower.endsWith('.doc') ||
          lower.endsWith('.docx') ||
          lower.endsWith('.xls') ||
          lower.endsWith('.xlsx') ||
          lower.endsWith('.ppt') ||
          lower.endsWith('.pptx') ||
          lower.endsWith('.txt') ||
          lower.endsWith('.zip')) {
        return true;
      }
    }

    return false;
  }
}
