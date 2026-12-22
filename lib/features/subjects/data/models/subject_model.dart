import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/subject.dart';

class SubjectModel {
  const SubjectModel({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue;
  final DateTime createdAt;

  factory SubjectModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    final timestamp = data['createdAt'];
    return SubjectModel(
      id: snapshot.id,
      name: data['name'] as String? ?? '',
      colorValue: data['colorValue'] as int? ?? 0,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => <String, dynamic>{
    'name': name,
    'colorValue': colorValue,
    'createdAt': FieldValue.serverTimestamp(),
  };

  Subject toEntity() =>
      Subject(id: id, name: name, colorValue: colorValue, createdAt: createdAt);
}
