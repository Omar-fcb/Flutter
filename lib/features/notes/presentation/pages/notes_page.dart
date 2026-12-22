import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/entities/note.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  final String subjectId;
  final String subjectName;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotesCubit>()..watch(subjectId),
      child: _NotesView(subjectId: subjectId, subjectName: subjectName),
    );
  }
}

class _NotesView extends StatelessWidget {
  const _NotesView({required this.subjectId, required this.subjectName});

  final String subjectId;
  final String subjectName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(subjectName),
        actions: [
          PopupMenuButton<String>(
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'subjects', child: Text('Subjects')),
            ],
            onSelected: (_) => context.go(AppRoutes.subjects),
          ),
        ],
      ),
      body: BlocConsumer<NotesCubit, NotesState>(
        listener: (context, state) {
          if (state.status == NotesStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == NotesStatus.failure) {
            return _NotesRetry(
              message: state.errorMessage ?? 'Could not load notes.',
              onRetry: () => context.read<NotesCubit>().watch(subjectId),
            );
          }
          if (state.notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No notes yet'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => context.push(AppRoutes.newNote(subjectId)),
                    child: const Text('New note'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.notes.length,
            itemBuilder: (context, index) =>
                _NoteTile(subjectId: subjectId, note: state.notes[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.newNote(subjectId)),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }
}

class _NotesRetry extends StatelessWidget {
  const _NotesRetry({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({required this.subjectId, required this.note});

  final String subjectId;
  final Note note;

  @override
  Widget build(BuildContext context) {
    final lines = note.content.split('\n');
    final preview = lines.take(2).join('\n');
    final date =
        '${note.updatedAt.year}-${note.updatedAt.month.toString().padLeft(2, '0')}-${note.updatedAt.day.toString().padLeft(2, '0')}';

    return Card(
      child: ListTile(
        title: Text(note.title),
        subtitle: Text('$preview\nEdited $date'),
        isThreeLine: true,
        onTap: () => context.push(AppRoutes.note(subjectId, note.id)),
        trailing: IconButton(
          tooltip: 'Delete note',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => _confirmDelete(context),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete ${note.title}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await context.read<NotesCubit>().deleteNote(
        subjectId: subjectId,
        noteId: note.id,
      );
    }
  }
}
