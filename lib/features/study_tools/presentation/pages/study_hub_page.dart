import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/summary_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/flashcards_tab.dart';

class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<StudyHubCubit>()..load(subjectId: subjectId, noteId: noteId),
      child: _StudyHubView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _StudyHubView extends StatelessWidget {
  const _StudyHubView({required this.subjectId, required this.noteId});

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StudyHubCubit, StudyHubState>(
      builder: (context, state) {
        if (state.status == StudyHubStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state.status == StudyHubStatus.failure) {
          return Scaffold(
            appBar: AppBar(title: const Text('Study')),
            body: _RetryView(
              message:
                  state.errorMessage ??
                  'This operation could not be completed.',
              onRetry: () {
                final cubit = context.read<StudyHubCubit>();
                cubit.load(subjectId: subjectId, noteId: noteId);
              },
            ),
          );
        }
        final note = state.note;
        if (note == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: Text(note.title),
              bottom: const TabBar(
                tabs: [
                  Tab(text: 'Summary'),
                  Tab(text: 'Quiz'),
                  Tab(text: 'Flashcards'),
                ],
              ),
            ),
            body: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) {
                    final cubit = sl<SummaryCubit>();
                    cubit.showSaved(note);
                    return cubit;
                  },
                ),
                BlocProvider(create: (_) => sl<QuizCubit>()),
                BlocProvider(create: (_) => sl<FlashcardsCubit>()),
              ],
              child: TabBarView(
                children: [
                  SummaryTab(note: note),
                  QuizTab(note: note),
                  FlashcardsTab(note: note),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RetryView extends StatelessWidget {
  const _RetryView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
