import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_routes.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';

class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<NoteEditorCubit>();
        if (noteId != null) {
          cubit.load(subjectId: subjectId, noteId: noteId!);
        }
        return cubit;
      },
      child: _NoteEditorView(subjectId: subjectId, noteId: noteId),
    );
  }
}

class _NoteEditorView extends StatefulWidget {
  const _NoteEditorView({required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  State<_NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<_NoteEditorView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  bool _dirty = false;
  bool _loaded = false;

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _markDirty() {
    setState(() => _dirty = true);
  }

  Future<void> _confirmDiscard() async {
    if (!_dirty) {
      if (mounted) context.pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.noteId == null ? 'New note' : 'Edit note'),
          actions: [
            if (widget.noteId != null)
              TextButton(
                onPressed: () => context.push(
                  AppRoutes.study(widget.subjectId, widget.noteId!),
                ),
                child: const Text('Study'),
              ),
          ],
        ),
        body: BlocConsumer<NoteEditorCubit, NoteEditorState>(
          listener: (context, state) {
            if (state.status == NoteEditorStatus.initial &&
                state.note != null &&
                !_loaded) {
              _loaded = true;
              _titleController.text = state.note!.title;
              _contentController.text = state.note!.content;
            }
            if (state.status == NoteEditorStatus.success) {
              _dirty = false;
              context.pop();
            }
            if (state.status == NoteEditorStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            }
          },
          builder: (context, state) {
            if (state.status == NoteEditorStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == NoteEditorStatus.failure &&
                state.note == null &&
                state.errorMessage == 'This note was deleted') {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('This note was deleted')),
                );
                context.pop();
              });
              return const SizedBox.shrink();
            }
            return _editor(context, state);
          },
        ),
      ),
    );
  }

  Widget _editor(BuildContext context, NoteEditorState state) {
    final isSaving = state.status == NoteEditorStatus.saving;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Title'),
            maxLength: 80,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Title is required';
              }
              if (value.trim().length > 80) {
                return 'Title must contain 1 to 80 characters.';
              }
              return null;
            },
            onChanged: (_) => _markDirty(),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _contentController,
            decoration: const InputDecoration(
              labelText: 'Content',
              alignLabelWithHint: true,
            ),
            maxLines: 12,
            maxLength: 20000,
            onChanged: (_) => _markDirty(),
            validator: (value) => value != null && value.length > 20000
                ? 'Content cannot exceed 20,000 characters.'
                : null,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text('${_contentController.text.length} / 20,000'),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: isSaving
                ? null
                : () {
                    if (!(_formKey.currentState?.validate() ?? false)) return;
                    context.read<NoteEditorCubit>().save(
                      subjectId: widget.subjectId,
                      noteId: widget.noteId,
                      title: _titleController.text,
                      content: _contentController.text,
                    );
                  },
            child: isSaving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
          if (widget.noteId != null) ...[
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: isSaving ? null : () => _confirmDelete(context),
              child: const Text('Delete'),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete this note?'),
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
    if (confirmed == true && widget.noteId != null && context.mounted) {
      await context.read<NoteEditorCubit>().delete(
        subjectId: widget.subjectId,
        noteId: widget.noteId!,
      );
    }
  }
}
