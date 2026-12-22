import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/subjects/domain/entities/subject.dart';
import 'package:flutter_application_1/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/create_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/delete_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/rename_subject.dart';
import 'package:flutter_application_1/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

void main() {
  late MockSubjectsRepository repository;
  late CreateSubject createSubject;
  late RenameSubject renameSubject;
  late DeleteSubject deleteSubject;
  late WatchSubjects watchSubjects;

  setUp(() {
    repository = MockSubjectsRepository();
    createSubject = CreateSubject(repository);
    renameSubject = RenameSubject(repository);
    deleteSubject = DeleteSubject(repository);
    watchSubjects = WatchSubjects(repository);
  });

  test('create subject trims name and normalizes no further values', () async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenAnswer((_) async {});

    await createSubject(name: '  Math  ', colorValue: 0xFFE57373);

    verify(() => repository.createSubject(name: 'Math', colorValue: 0xFFE57373))
        .called(1);
  });

  test('create subject propagates repository failure', () async {
    when(
      () => repository.createSubject(
        name: any(named: 'name'),
        colorValue: any(named: 'colorValue'),
      ),
    ).thenThrow(const FirestoreFailure('Could not save subject.'));

    await expectLater(
      createSubject(name: 'Math', colorValue: 0xFFE57373),
      throwsA(isA<FirestoreFailure>()),
    );
  });

  test('invalid subject name fails before the repository', () async {
    await expectLater(
      createSubject(name: '   ', colorValue: 0xFFE57373),
      throwsA(isA<ValidationFailure>()),
    );
    verifyZeroInteractions(repository);
  });

  test('rename subject trims name and succeeds', () async {
    when(
      () => repository.renameSubject(
        subjectId: any(named: 'subjectId'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async {});

    await renameSubject(subjectId: 'subject-1', name: '  Physics  ');

    verify(
      () => repository.renameSubject(subjectId: 'subject-1', name: 'Physics'),
    ).called(1);
  });

  test('delete subject succeeds and propagates failure', () async {
    when(() => repository.deleteSubject(any())).thenAnswer((_) async {});
    await deleteSubject('subject-1');
    verify(() => repository.deleteSubject('subject-1')).called(1);

    reset(repository);
    when(() => repository.deleteSubject(any()))
        .thenThrow(const FirestoreFailure('Could not delete subject.'));
    await expectLater(
      deleteSubject('subject-1'),
      throwsA(isA<FirestoreFailure>()),
    );
  });

  test('watch subjects returns repository stream', () {
    final stream = Stream<List<Subject>>.value(const []);
    when(() => repository.watchSubjects()).thenAnswer((_) => stream);

    expect(watchSubjects(), stream);
  });
}
