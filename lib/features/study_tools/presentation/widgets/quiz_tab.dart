import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final tooShort = note.content.length < minNoteLength;
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        if (state.status == QuizStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == QuizStatus.failure) {
          return _QuizError(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: () => context.read<QuizCubit>().generate(note),
          );
        }
        if (state.status == QuizStatus.success) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Score: ${state.score}/5',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.read<QuizCubit>().retrySameQuiz(),
                  child: const Text('Retry same quiz'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () => context.read<QuizCubit>().generateNewQuiz(),
                  child: const Text('New quiz'),
                ),
              ],
            ),
          );
        }
        if (state.status == QuizStatus.question ||
            state.status == QuizStatus.feedback) {
          final question = state.questions[state.currentIndex];
          final isFeedback = state.status == QuizStatus.feedback;
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${state.currentIndex + 1} / 5'),
                const SizedBox(height: 16),
                Text(
                  question.question,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                for (var index = 0; index < question.options.length; index++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: isFeedback
                          ? null
                          : () => context.read<QuizCubit>().answer(index),
                      child: Text(question.options[index]),
                    ),
                  ),
                if (isFeedback) ...[
                  Text(
                    state.selectedIndex == question.correctIndex
                        ? 'Right!'
                        : 'Wrong',
                  ),
                  const SizedBox(height: 8),
                  Text(question.explanation),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.read<QuizCubit>().next(),
                    child: Text(
                      state.currentIndex == 4 ? 'See score' : 'Next question',
                    ),
                  ),
                ],
              ],
            ),
          );
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: tooShort
                    ? null
                    : () => context.read<QuizCubit>().generate(note),
                child: const Text('Generate quiz'),
              ),
              if (tooShort) ...[
                const SizedBox(height: 12),
                const Text(
                  'Write at least 200 characters to use AI tools',
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _QuizError extends StatelessWidget {
  const _QuizError({required this.message, required this.onRetry});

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
