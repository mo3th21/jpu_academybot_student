import 'dart:typed_data';

class ChatMessage {
  final String? text;
  final String? imagePath; // path when available (native)
  final String? filePath; // path for generic file when available
  final String? fileName;
  final Uint8List? bytes; // in-memory bytes (web + native if requested)
  final String? mimeType; // optional mime type / extension
  final String? uploadedUrl; // url after uploading to cloud storage (optional)
  final bool isBot;
  final DateTime timestamp;

  ChatMessage({
    this.text,
    this.imagePath,
    this.filePath,
    this.fileName,
    this.bytes,
    this.uploadedUrl,
    this.mimeType,
    required this.isBot,
    required this.timestamp,
  });

  bool get isImage {
    // فحص البايتات أولاً للتأكد من نوع الملف الفعلي
    if (bytes != null && bytes!.length > 10) {
      // فحص PDF signature: %PDF-
      if (bytes![0] == 0x25 &&
          bytes![1] == 0x50 &&
          bytes![2] == 0x44 &&
          bytes![3] == 0x46) {
        return false;
      }
      // فحص ZIP/DOCX/XLSX signature: PK
      if (bytes![0] == 0x50 && bytes![1] == 0x4B) {
        return false;
      }
    }

    // فحص fileName ثانياً لأنه دقيق
    if (fileName != null && fileName!.isNotEmpty) {
      final ext = fileName!.toLowerCase();
      // استبعاد أنواع الملفات غير الصور بشكل صريح
      if (ext.endsWith('.pdf') ||
          ext.endsWith('.doc') ||
          ext.endsWith('.docx') ||
          ext.endsWith('.xls') ||
          ext.endsWith('.xlsx') ||
          ext.endsWith('.ppt') ||
          ext.endsWith('.pptx') ||
          ext.endsWith('.txt') ||
          ext.endsWith('.zip')) {
        return false;
      }
      // التحقق من أنه صورة فعلياً
      if (ext.endsWith('.png') ||
          ext.endsWith('.jpg') ||
          ext.endsWith('.jpeg') ||
          ext.endsWith('.jpe') ||
          ext.endsWith('.jfif') ||
          ext.endsWith('.gif') ||
          ext.endsWith('.webp') ||
          ext.endsWith('.bmp') ||
          ext.endsWith('.svg')) {
        return true;
      }
    }

    // فحص uploadedUrl إذا كان موجود
    if (uploadedUrl != null && uploadedUrl!.isNotEmpty) {
      final url = uploadedUrl!.toLowerCase();
      // استبعاد ملفات PDF والمستندات
      if (url.contains('.pdf') ||
          url.contains('.doc') ||
          url.contains('.docx') ||
          url.contains('.xls') ||
          url.contains('.xlsx') ||
          url.contains('.ppt') ||
          url.contains('.pptx') ||
          url.contains('.txt') ||
          url.contains('.zip')) {
        return false;
      }
      // التحقق من أنه صورة
      if (url.contains('.png') ||
          url.contains('.jpg') ||
          url.contains('.jpeg') ||
          url.contains('.gif') ||
          url.contains('.webp') ||
          url.contains('.bmp') ||
          url.contains('.svg') ||
          url.contains('.jfif') ||
          url.contains('.jpe')) {
        return true;
      }
    }

    // التحقق من MIME type
    if (mimeType != null && !mimeType!.startsWith('image')) return false;
    if (bytes != null && (mimeType?.startsWith('image') ?? false)) return true;

    // التحقق من imagePath (إذا كان موجود، يجب أن يكون صورة فعلياً)
    if (imagePath != null && imagePath!.isNotEmpty) {
      final ext = imagePath!.toLowerCase();
      return ext.endsWith('.png') ||
          ext.endsWith('.jpg') ||
          ext.endsWith('.jpeg') ||
          ext.endsWith('.gif') ||
          ext.endsWith('.webp') ||
          ext.endsWith('.bmp');
    }

    // التحقق من filePath كملاذ أخير
    if (filePath != null && filePath!.isNotEmpty) {
      final ext = filePath!.toLowerCase();
      return ext.endsWith('.png') ||
          ext.endsWith('.jpg') ||
          ext.endsWith('.jpeg') ||
          ext.endsWith('.jpe') ||
          ext.endsWith('.jfif') ||
          ext.endsWith('.gif') ||
          ext.endsWith('.webp') ||
          ext.endsWith('.bmp') ||
          ext.endsWith('.svg');
    }

    return false;
  }

  bool get isFile =>
      !isImage &&
      ((filePath != null && filePath!.isNotEmpty) ||
          (fileName != null && fileName!.isNotEmpty) ||
          (uploadedUrl != null && uploadedUrl!.isNotEmpty));

  ChatMessage copyWith({
    String? text,
    String? imagePath,
    String? filePath,
    String? fileName,
    Uint8List? bytes,
    String? mimeType,
    String? uploadedUrl,
    bool? isBot,
    DateTime? timestamp,
  }) {
    return ChatMessage(
      text: text ?? this.text,
      imagePath: imagePath ?? this.imagePath,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      bytes: bytes ?? this.bytes,
      mimeType: mimeType ?? this.mimeType,
      uploadedUrl: uploadedUrl ?? this.uploadedUrl,
      isBot: isBot ?? this.isBot,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}
