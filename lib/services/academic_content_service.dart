import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/academic_content.dart';

class AcademicContentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<AcademicContent>> fetchAcademicContents() async {
    final snapshot = await _firestore
        .collection('academic_contents')
        .orderBy('uploadedAt', descending: true)
        .get();
    return snapshot.docs.map((doc) => AcademicContent.fromDoc(doc)).toList();
  }

  /// Fetch only the `description` field for a single document (by id).
  Future<String?> fetchDescription(String contractId) async {
    final doc = await _firestore
        .collection('academic_contents')
        .doc(contractId)
        .get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;
    // Try common field names to be resilient to varying DB schemas
    final possibleKeys = [
      'description',
      'details',
      'detail',
      'desc',
      'Description',
    ];
    for (final k in possibleKeys) {
      final v = data[k];
      if (v is String && v.trim().isNotEmpty) return v;
    }
    return null;
  }
}
