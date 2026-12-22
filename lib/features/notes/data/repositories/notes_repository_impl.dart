import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  NotesRepositoryImpl(this._firestore, this._auth);

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String get _uid {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      throw const FirestoreFailure('You must be signed in.');
    }
    return uid;
  }

  CollectionReference<Map<String, dynamic>> _notes(String subjectId) =>
      _firestore
          .collection('users')
          .doc(_uid)
          .collection('subjects')
          .doc(subjectId)
          .collection('notes');

  Failure _mapError(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'network-request-failed' ||
          error.code == 'unavailable') {
        return const NetworkFailure(
          'No connection. Existing data may be cached.',
        );
      }
      if (error.code == 'not-found') {
        return const NotFoundFailure('This note was deleted');
      }
    }
    if (error is Failure) return error;
    return const FirestoreFailure('This operation could not be completed.');
  }

  @override
  Stream<List<Note>> watchNotes(String subjectId) {
    return _notes(subjectId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    NoteModel.fromFirestore(document, subjectId).toEntity(),
              )
              .toList(),
        )
        .handleError((Object error, StackTrace stackTrace) {
          throw _mapError(error);
        });
  }

  @override
  Future<Note> getNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      final snapshot = await _notes(subjectId).doc(noteId).get();
      if (!snapshot.exists) {
        throw const NotFoundFailure('This note was deleted');
      }
      return NoteModel.fromFirestore(snapshot, subjectId).toEntity();
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    try {
      await _notes(subjectId).add(
        NoteModel(
          id: '',
          subjectId: subjectId,
          title: title,
          content: content,
          updatedAt: DateTime.now(),
        ).toCreateMap(),
      );
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  }) async {
    try {
      await _notes(subjectId)
          .doc(noteId)
          .update(
            NoteModel(
              id: noteId,
              subjectId: subjectId,
              title: title,
              content: content,
              updatedAt: DateTime.now(),
            ).toUpdateMap(),
          );
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> deleteNote({
    required String subjectId,
    required String noteId,
  }) async {
    try {
      await _notes(subjectId).doc(noteId).delete();
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  }) async {
    try {
      await _notes(subjectId).doc(noteId).update({
        'summary': summary,
        'summaryUpdatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      throw _mapError(error);
    }
  }
}
