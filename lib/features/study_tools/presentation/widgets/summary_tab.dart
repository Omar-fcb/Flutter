import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final tooShort = note.content.length < minNoteLength;
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) {
        if (state.status == SummaryStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == SummaryStatus.failure) {
          return _AiError(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: () => context.read<SummaryCubit>().generate(note),
          );
        }

        if (state.status == SummaryStatus.success && state.summary != null) {
          final stale =
              note.summaryUpdatedAt != null &&
              note.updatedAt.isAfter(note.summaryUpdatedAt!);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (stale)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Your note changed since this summary'),
                  ),
                ),
              if (stale) const SizedBox(height: 12),
              ...state.summary!.split('\n').map((line) => Text(line)),
              if (state.summaryUpdatedAt != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Summary updated: ${state.summaryUpdatedAt}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: tooShort
                    ? null
                    : () => context.read<SummaryCubit>().generate(note),
                child: const Text('Regenerate'),
              ),
              if (tooShort)
                const Text(
                  'Write at least 200 characters to use AI tools',
                  textAlign: TextAlign.center,
                ),
            ],
          );
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: tooShort
                    ? null
                    : () => context.read<SummaryCubit>().generate(note),
                child: const Text('Generate summary'),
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

class _AiError extends StatelessWidget {
  const _AiError({required this.message, required this.onRetry});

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
