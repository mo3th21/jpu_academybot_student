import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// يدير عمليات تنظيف بيانات الجلسة مثل الكاش المحلي قبل أو بعد تسجيل الخروج.
class SessionManager {
  SessionManager._();

  static final SessionManager instance = SessionManager._();

  /// يحاول تنظيف الكاش الخاص بالصور و Firestore لضمان جلسة جديدة نظيفة.
  Future<void> clearAppData() async {
    if (kIsWeb) {
      return;
    }

    _clearImageCache();
    await _clearFirestorePersistence();
  }

  void _clearImageCache() {
    try {
      final cache = PaintingBinding.instance.imageCache;
      cache.clear();
      cache.clearLiveImages();
    } catch (error) {
      debugPrint('⚠️ تعذر تنظيف كاش الصور: $error');
    }
  }

  Future<void> _clearFirestorePersistence() async {
    if (kIsWeb) {
      return;
    }

    try {
      final firestore = FirebaseFirestore.instance;
      await firestore.terminate();
      await firestore.clearPersistence();
    } catch (error) {
      debugPrint('⚠️ تعذر تنظيف كاش Firestore: $error');
    }
  }
}
