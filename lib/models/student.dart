import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج الطالب
class Student {
  final String studentId;
  final String email;
  final String displayName;
  final String phoneNumber;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String major;

  Student({
    required this.studentId,
    required this.email,
    required this.displayName,
    required this.phoneNumber,
    required this.createdAt,
    required this.updatedAt,
    required this.major,
  });

  factory Student.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Student(
      studentId: data['studentId'] as String? ?? doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      phoneNumber: data['phoneNumber'] as String? ?? '',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] is Timestamp
                ? (data['createdAt'] as Timestamp).toDate()
                : DateTime.parse(data['createdAt'].toString()))
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] is Timestamp
                ? (data['updatedAt'] as Timestamp).toDate()
                : DateTime.parse(data['updatedAt'].toString()))
          : DateTime.now(),
      major: data['major'] as String? ?? '',
    );
  }

  factory Student.fromMap(Map<String, dynamic> map, {String? id}) {
    return Student(
      studentId: id ?? map['studentId'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is Timestamp
                ? (map['createdAt'] as Timestamp).toDate()
                : DateTime.parse(map['createdAt'].toString()))
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] is Timestamp
                ? (map['updatedAt'] as Timestamp).toDate()
                : DateTime.parse(map['updatedAt'].toString()))
          : DateTime.now(),
      major: map['major'] ?? '',
    );
  }

  Map<String, dynamic> toMap({bool useServerTimestamp = false}) {
    return {
      'studentId': studentId,
      'email': email,
      'displayName': displayName,
      'phoneNumber': phoneNumber,
      'createdAt': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(createdAt),
      'updatedAt': useServerTimestamp
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt),
      'major': major,
    };
  }

  Student copyWith({
    String? studentId,
    String? email,
    String? displayName,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? major,
  }) {
    return Student(
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      major: major ?? this.major,
    );
  }

  @override
  String toString() {
    return 'Student(studentId: $studentId, email: $email, displayName: $displayName, phoneNumber: $phoneNumber, major: $major)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Student && other.studentId == studentId;
  }

  @override
  int get hashCode => studentId.hashCode;
}
