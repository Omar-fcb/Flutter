import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/notes/domain/repositories/notes_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/flashcard.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockStudyAiRepository extends Mock implements StudyAiRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockStudyAiRepository ai;
  late MockNotesRepository notes;
  late Note note;

  setUpAll(() {
    registerFallbackValue(
      Note(
        id: 'fallback',
        subjectId: 'fallback',
        title: 'fallback',
        content: 'A' * 200,
        updatedAt: DateTime(2026),
      ),
    );
  });

  setUp(() {
    ai = MockStudyAiRepository();
    notes = MockNotesRepository();
    note = Note(
      id: 'note-1',
      subjectId: 'subject-1',
      title: 'Lecture',
      content: 'A' * 200,
      updatedAt: DateTime(2026),
    );
  });

  test('SummarizeNote returns summary and saves it', () async {
    when(() => ai.summarize(any())).thenAnswer((_) async => '- Point');
    when(
      () => notes.updateSummary(
        subjectId: any(named: 'subjectId'),
        noteId: any(named: 'noteId'),
        summary: any(named: 'summary'),
      ),
    ).thenAnswer((_) async {});

    final result = await SummarizeNote(ai, notes)(note);

    expect(result, '- Point');
    verify(
      () => notes.updateSummary(
        subjectId: 'subject-1',
        noteId: 'note-1',
        summary: '- Point',
      ),
    ).called(1);
  });

  test('SummarizeNote propagates AiFailure', () async {
    when(() => ai.summarize(any()))
        .thenThrow(const AiFailure('AI couldn\'t generate this. Try again.'));

    await expectLater(
      SummarizeNote(ai, notes)(note),
      throwsA(isA<AiFailure>()),
    );
  });

  test('GenerateQuiz returns questions', () async {
    const questions = [
      QuizQuestion(
        question: 'Question?',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 0,
        explanation: 'A is correct.',
      ),
    ];
    when(() => ai.generateQuiz(any())).thenAnswer((_) async => questions);

    expect(await GenerateQuiz(ai)(note), questions);
  });

  test('GenerateQuiz propagates AiFailure', () async {
    when(() => ai.generateQuiz(any()))
        .thenThrow(const AiFailure('AI couldn\'t generate this. Try again.'));

    await expectLater(GenerateQuiz(ai)(note), throwsA(isA<AiFailure>()));
  });

  test('GenerateFlashcards returns cards', () async {
    const cards = [Flashcard(front: 'Term', back: 'Definition')];
    when(() => ai.generateFlashcards(any())).thenAnswer((_) async => cards);

    expect(await GenerateFlashcards(ai)(note), cards);
  });

  test('GenerateFlashcards propagates AiFailure', () async {
    when(() => ai.generateFlashcards(any()))
        .thenThrow(const AiFailure('AI couldn\'t generate this. Try again.'));

    await expectLater(GenerateFlashcards(ai)(note), throwsA(isA<AiFailure>()));
  });

  test('short notes block all AI use cases', () async {
    final shortNote = Note(
      id: note.id,
      subjectId: note.subjectId,
      title: note.title,
      content: 'short',
      updatedAt: note.updatedAt,
    );

    await expectLater(
      SummarizeNote(ai, notes)(shortNote),
      throwsA(isA<AiFailure>()),
    );
    await expectLater(GenerateQuiz(ai)(shortNote), throwsA(isA<AiFailure>()));
    await expectLater(
      GenerateFlashcards(ai)(shortNote),
      throwsA(isA<AiFailure>()),
    );
  });
}
