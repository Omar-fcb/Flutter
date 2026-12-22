import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/entities/quiz_question.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

void main() {
  late MockGenerateQuiz generateQuiz;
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
    generateQuiz = MockGenerateQuiz();
    note = Note(
      id: 'note-1',
      subjectId: 'subject-1',
      title: 'Lecture',
      content: 'A' * 200,
      updatedAt: DateTime(2026),
    );
  });

  test('answering correctly increments the score', () async {
    const questions = [
      QuizQuestion(
        question: 'Question?',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 1,
        explanation: 'B is correct.',
      ),
    ];
    when(() => generateQuiz(any())).thenAnswer((_) async => questions);
    final cubit = QuizCubit(generateQuiz);

    await cubit.generate(note);
    cubit.answer(1);

    expect(cubit.state.status, QuizStatus.feedback);
    expect(cubit.state.score, 1);
  });

  test('wrong answer does not increment the score', () async {
    const questions = [
      QuizQuestion(
        question: 'Question?',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 1,
        explanation: 'B is correct.',
      ),
    ];
    when(() => generateQuiz(any())).thenAnswer((_) async => questions);
    final cubit = QuizCubit(generateQuiz);

    await cubit.generate(note);
    cubit.answer(0);

    expect(cubit.state.status, QuizStatus.feedback);
    expect(cubit.state.score, 0);
  });
}
