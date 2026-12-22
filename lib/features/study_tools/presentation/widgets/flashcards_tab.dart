import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../notes/domain/entities/note.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';

class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final tooShort = note.content.length < minNoteLength;
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        if (state.status == FlashcardsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == FlashcardsStatus.failure) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.errorMessage ?? "AI couldn't generate this. Try again.",
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () =>
                      context.read<FlashcardsCubit>().generate(note),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (state.status == FlashcardsStatus.success &&
            state.cards.isNotEmpty) {
          final card = state.cards[state.currentIndex];
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${state.currentIndex + 1} / ${state.cards.length}'),
                const SizedBox(height: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () => context.read<FlashcardsCubit>().flip(),
                    onHorizontalDragEnd: (details) {
                      if ((details.primaryVelocity ?? 0) < 0) {
                        context.read<FlashcardsCubit>().next();
                      } else if ((details.primaryVelocity ?? 0) > 0) {
                        context.read<FlashcardsCubit>().previous();
                      }
                    },
                    child: Card(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            state.isFlipped ? card.back : card.front,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: () =>
                          context.read<FlashcardsCubit>().previous(),
                      child: const Text('Previous'),
                    ),
                    OutlinedButton(
                      onPressed: () => context.read<FlashcardsCubit>().next(),
                      child: const Text('Next'),
                    ),
                  ],
                ),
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
                    : () => context.read<FlashcardsCubit>().generate(note),
                child: const Text('Generate flashcards'),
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
