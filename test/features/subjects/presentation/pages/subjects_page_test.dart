import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_application_1/core/di/injection.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:flutter_application_1/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:flutter_application_1/features/subjects/presentation/pages/subjects_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  late MockSubjectsCubit cubit;

  setUp(() {
    cubit = MockSubjectsCubit();
    when(() => cubit.state).thenReturn(const SubjectsState());
    sl.registerFactory<SubjectsCubit>(() => cubit);
  });

  tearDown(() async => sl.reset());

  testWidgets('empty state renders create first subject button', (
    tester,
  ) async {
    when(() => cubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.success, subjects: []),
    );
    whenListen(
      cubit,
      Stream.value(
        const SubjectsState(status: SubjectsStatus.success, subjects: []),
      ),
      initialState: const SubjectsState(
        status: SubjectsStatus.success,
        subjects: [],
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SubjectsPage()));
    await tester.pump();

    expect(find.text('Create your first subject'), findsOneWidget);
  });
}
