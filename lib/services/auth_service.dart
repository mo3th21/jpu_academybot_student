import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'session_manager.dart';
import '../models/student.dart';

/// خدمة المصادقة والتسجيل
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// الحصول على المستخدم الحالي
  User? get currentUser => _auth.currentUser;

  /// الحصول على stream للمستخدم
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// تسجيل دخول بالبريد الإلكتروني وكلمة المرور
  Future<Student?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return await getStudentData(credential.user!.uid);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// تسجيل مستخدم جديد
  Future<Student?> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String phoneNumber,
    required String major,
  }) async {
    try {
      // إنشاء حساب في Firebase Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        // تحديث اسم العرض
        await credential.user!.updateDisplayName(displayName);

        // إنشاء بيانات الطالب في Firestore
        final student = Student(
          studentId: credential.user!.uid,
          email: email,
          displayName: displayName,
          phoneNumber: phoneNumber,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          major: major,
        );

        await _firestore
            .collection('students')
            .doc(credential.user!.uid)
            .set(student.toMap(useServerTimestamp: true));

        return student;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  /// الحصول على بيانات الطالب من Firestore
  Future<Student?> getStudentData(String uid) async {
    try {
      final doc = await _firestore.collection('students').doc(uid).get();
      if (doc.exists) {
        return Student.fromDoc(doc);
      }
      return null;
    } catch (e) {
      throw 'خطأ في جلب بيانات الطالب: $e';
    }
  }

  /// تسجيل الخروج
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// تسجيل الخروج مع تنظيف بيانات الكاش المحلية.
  Future<void> signOutAndClearSession() async {
    await signOut();
    await SessionManager.instance.clearAppData();
  }

  /// معالجة أخطاء Firebase Auth
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'لا يوجد مستخدم بهذا البريد الإلكتروني';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم مسبقاً';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب';
      case 'too-many-requests':
        return 'محاولات كثيرة، يرجى المحاولة لاحقاً';
      case 'operation-not-allowed':
        return 'عملية غير مسموحة';
      default:
        return 'خطأ في المصادقة: ${e.message}';
    }
  }
}
