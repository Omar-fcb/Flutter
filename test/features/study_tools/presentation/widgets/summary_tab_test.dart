import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_application_1/features/notes/domain/entities/note.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:flutter_application_1/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:flutter_application_1/features/study_tools/presentation/widgets/summary_tab.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

void main() {
  testWidgets('short note shows disabled generate hint', (tester) async {
    final cubit = MockSummaryCubit();
    when(() => cubit.state).thenReturn(const SummaryState());
    final note = Note(
      id: 'note-1',
      subjectId: 'subject-1',
      title: 'Short',
      content: 'Too short',
      updatedAt: DateTime(2026),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<SummaryCubit>.value(
          value: cubit,
          child: SummaryTab(note: note),
        ),
      ),
    );

    expect(find.text('Generate summary'), findsOneWidget);
    expect(
      find.text('Write at least 200 characters to use AI tools'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });
}
