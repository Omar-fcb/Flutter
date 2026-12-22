import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/subject.dart';
import '../../domain/repositories/subjects_repository.dart';
import '../models/subject_model.dart';

class SubjectsRepositoryImpl implements SubjectsRepository {
  SubjectsRepositoryImpl(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const FirestoreFailure('You must be signed in.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> get _subjects =>
      _firestore.collection('users').doc(_uid).collection('subjects');

  Failure _mapError(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'network-request-failed' ||
          error.code == 'unavailable') {
        return const NetworkFailure(
          'No connection. Existing data may be cached.',
        );
      }
    }
    if (error is Failure) return error;
    return const FirestoreFailure('This operation could not be completed.');
  }

  @override
  Stream<List<Subject>> watchSubjects() {
    return _subjects
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(SubjectModel.fromFirestore)
              .map((model) => model.toEntity())
              .toList(),
        )
        .handleError((Object error, StackTrace stackTrace) {
          throw _mapError(error);
        });
  }

  @override
  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    try {
      await _subjects.add(
        SubjectModel(
          id: '',
          name: name,
          colorValue: colorValue,
          createdAt: DateTime.now(),
        ).toCreateMap(),
      );
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      await _subjects.doc(subjectId).update({'name': name});
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> deleteSubject(String subjectId) async {
    try {
      final notes = _subjects.doc(subjectId).collection('notes');
      while (true) {
        final batch = _firestore.batch();
        final snapshot = await notes.limit(500).get();
        if (snapshot.docs.isEmpty) break;
        for (final document in snapshot.docs) {
          batch.delete(document.reference);
        }
        await batch.commit();
      }
      await _subjects.doc(subjectId).delete();
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<int> countSubjectNotes(String subjectId) async {
    try {
      final snapshot = await _subjects.doc(subjectId).collection('notes').get();
      return snapshot.docs.length;
    } catch (error) {
      throw _mapError(error);
    }
  }
}
