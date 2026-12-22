import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

class NoteModel {
  const NoteModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.content,
    this.summary,
    this.summaryUpdatedAt,
    required this.updatedAt,
  });

  final String id;
  final String subjectId;
  final String title;
  final String content;
  final String? summary;
  final DateTime? summaryUpdatedAt;
  final DateTime updatedAt;

  factory NoteModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    String subjectId,
  ) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    final timestamp = data['updatedAt'];
    final summaryTimestamp = data['summaryUpdatedAt'];
    return NoteModel(
      id: snapshot.id,
      subjectId: subjectId,
      title: data['title'] as String? ?? '',
      content: data['content'] as String? ?? '',
      summary: data['summary'] as String?,
      summaryUpdatedAt: summaryTimestamp is Timestamp
          ? summaryTimestamp.toDate()
          : null,
      updatedAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.now(),
    );
  }

  Map<String, dynamic> toCreateMap() => <String, dynamic>{
    'title': title,
    'content': content,
    'createdAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Map<String, dynamic> toUpdateMap() => <String, dynamic>{
    'title': title,
    'content': content,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Map<String, dynamic> toSummaryMap() => <String, dynamic>{
    'summary': summary,
    'summaryUpdatedAt': FieldValue.serverTimestamp(),
  };

  Note toEntity() => Note(
    id: id,
    subjectId: subjectId,
    title: title,
    content: content,
    summary: summary,
    summaryUpdatedAt: summaryUpdatedAt,
    updatedAt: updatedAt,
  );
}
