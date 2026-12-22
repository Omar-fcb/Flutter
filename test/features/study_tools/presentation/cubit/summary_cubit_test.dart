import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

void main() {
  late MockSummarizeNote summarize;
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
    summarize = MockSummarizeNote();
    note = Note(
      id: 'note-1',
      subjectId: 'subject-1',
      title: 'Lecture',
      content: 'A' * 200,
      updatedAt: DateTime(2026),
    );
  });

  blocTest<SummaryCubit, SummaryState>(
    'emits loading then success',
    setUp: () =>
        when(() => summarize(any())).thenAnswer((_) async => '- Point'),
    build: () => SummaryCubit(summarize),
    act: (cubit) => cubit.generate(note),
    expect: () => [
      const SummaryState(status: SummaryStatus.loading),
      isA<SummaryState>()
          .having((state) => state.status, 'status', SummaryStatus.success)
          .having((state) => state.summary, 'summary', '- Point'),
    ],
  );

  blocTest<SummaryCubit, SummaryState>(
    'emits loading then AiFailure',
    setUp: () => when(() => summarize(any()))
        .thenThrow(const AiFailure("AI couldn't generate this. Try again.")),
    build: () => SummaryCubit(summarize),
    act: (cubit) => cubit.generate(note),
    expect: () => const [
      SummaryState(status: SummaryStatus.loading),
      SummaryState(
        status: SummaryStatus.failure,
        errorMessage: "AI couldn't generate this. Try again.",
      ),
    ],
  );
}
