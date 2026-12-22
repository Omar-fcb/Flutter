import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/create_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/delete_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/rename_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

void main() {
  late MockWatchSubjects watchSubjects;
  late MockCreateSubject createSubject;
  late MockRenameSubject renameSubject;
  late MockDeleteSubject deleteSubject;
  late MockCountSubjectNotes countSubjectNotes;

  setUp(() {
    watchSubjects = MockWatchSubjects();
    createSubject = MockCreateSubject();
    renameSubject = MockRenameSubject();
    deleteSubject = MockDeleteSubject();
    countSubjectNotes = MockCountSubjectNotes();
  });

  blocTest<SubjectsCubit, SubjectsState>(
    'emits loading then success for the subject stream',
    setUp: () {
      final subject = Subject(
        id: 'subject-1',
        name: 'Math',
        colorValue: 0xFFE57373,
        createdAt: DateTime(2026),
      );
      when(() => watchSubjects()).thenAnswer((_) => Stream.value([subject]));
    },
    build: () => SubjectsCubit(
      watchSubjects,
      createSubject,
      renameSubject,
      deleteSubject,
      countSubjectNotes,
    ),
    act: (cubit) => cubit.watch(),
    expect: () => [
      const SubjectsState(status: SubjectsStatus.loading),
      isA<SubjectsState>()
          .having((state) => state.status, 'status', SubjectsStatus.success)
          .having((state) => state.subjects, 'subjects', hasLength(1)),
    ],
  );

  blocTest<SubjectsCubit, SubjectsState>(
    'create subject emits failure on repository error',
    setUp: () {
      when(
        () => createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      ).thenThrow(const FirestoreFailure('Could not save subject.'));
    },
    build: () => SubjectsCubit(
      watchSubjects,
      createSubject,
      renameSubject,
      deleteSubject,
      countSubjectNotes,
    ),
    act: (cubit) => cubit.createSubject(name: 'Math', colorValue: 0xFFE57373),
    expect: () => const [
      SubjectsState(
        status: SubjectsStatus.failure,
        errorMessage: 'Could not save subject.',
      ),
    ],
  );
}
