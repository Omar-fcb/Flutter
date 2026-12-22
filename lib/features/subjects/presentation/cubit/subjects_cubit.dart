import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/count_subject_notes.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._countSubjectNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountSubjectNotes _countSubjectNotes;
  StreamSubscription? _subscription;

  void watch() {
    emit(const SubjectsState(status: SubjectsStatus.loading));
    _subscription?.cancel();
    _subscription = _watchSubjects().listen(
      (subjects) {
        if (isClosed) return;
        emit(SubjectsState(status: SubjectsStatus.success, subjects: subjects));
      },
      onError: (Object error) {
        if (isClosed) return;
        final message = error is Failure
            ? error.message
            : 'This operation could not be completed.';
        emit(
          SubjectsState(status: SubjectsStatus.failure, errorMessage: message),
        );
      },
    );
  }

  Future<void> createSubject({
    required String name,
    required int colorValue,
  }) async {
    try {
      await _createSubject(name: name, colorValue: colorValue);
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          SubjectsState(
            status: SubjectsStatus.failure,
            subjects: state.subjects,
            errorMessage: failure.message,
          ),
        );
      }
    } catch (_) {
      if (!isClosed) {
        emit(
          SubjectsState(
            status: SubjectsStatus.failure,
            subjects: state.subjects,
            errorMessage: 'This operation could not be completed.',
          ),
        );
      }
    }
  }

  Future<void> renameSubject({
    required String subjectId,
    required String name,
  }) async {
    try {
      await _renameSubject(subjectId: subjectId, name: name);
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          SubjectsState(
            status: SubjectsStatus.failure,
            subjects: state.subjects,
            errorMessage: failure.message,
          ),
        );
      }
    }
  }

  Future<void> deleteSubject(String subjectId) async {
    try {
      await _deleteSubject(subjectId);
    } on Failure catch (failure) {
      if (!isClosed) {
        emit(
          SubjectsState(
            status: SubjectsStatus.failure,
            subjects: state.subjects,
            errorMessage: failure.message,
          ),
        );
      }
    }
  }

  Future<int> countSubjectNotes(String subjectId) =>
      _countSubjectNotes(subjectId);

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
