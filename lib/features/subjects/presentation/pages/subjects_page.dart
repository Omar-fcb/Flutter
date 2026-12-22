import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/router/app_routes.dart';
import '../../domain/entities/subject.dart';
import '../../domain/validators/subject_validators.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..watch(),
      child: const _SubjectsView(),
    );
  }
}

class _SubjectsView extends StatelessWidget {
  const _SubjectsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subjects'),
        actions: [
          IconButton(
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: BlocConsumer<SubjectsCubit, SubjectsState>(
        listener: (context, state) {
          if (state.status == SubjectsStatus.failure &&
              state.errorMessage != null) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.errorMessage!)));
          }
        },
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == SubjectsStatus.failure) {
            return _SubjectsRetry(
              message: state.errorMessage ?? 'Could not load subjects.',
              onRetry: context.read<SubjectsCubit>().watch,
            );
          }
          if (state.subjects.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No subjects yet'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => _showCreateSubject(context),
                    child: const Text('Create your first subject'),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.subjects.length,
            itemBuilder: (context, index) =>
                _SubjectTile(subject: state.subjects[index]),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateSubject(context),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
    );
  }

  Future<void> _showCreateSubject(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          BlocProvider.value(value: cubit, child: const _SubjectBottomSheet()),
    );
  }
}

class _SubjectsRetry extends StatelessWidget {
  const _SubjectsRetry({required this.message, required this.onRetry});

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

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject});

  final Subject subject;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Color(subject.colorValue)),
        title: Text(subject.name),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'rename') {
              _showRename(context);
            } else {
              _confirmDelete(context);
            }
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'rename', child: Text('Rename')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
        onTap: () =>
            context.push(AppRoutes.subject(subject.id), extra: subject.name),
      ),
    );
  }

  Future<void> _showRename(BuildContext context) async {
    final controller = TextEditingController(text: subject.name);
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Rename subject'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Name'),
          maxLength: 40,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<SubjectsCubit>().renameSubject(
                subjectId: subject.id,
                name: controller.text,
              );
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    int noteCount;
    try {
      noteCount = await context.read<SubjectsCubit>().countSubjectNotes(
        subject.id,
      );
    } on Failure catch (failure) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
      return;
    }
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          'Delete ${subject.name} and its $noteCount '
          '${noteCount == 1 ? 'note' : 'notes'}?',
        ),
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
      await context.read<SubjectsCubit>().deleteSubject(subject.id);
    }
  }
}

class _SubjectBottomSheet extends StatefulWidget {
  const _SubjectBottomSheet();

  @override
  State<_SubjectBottomSheet> createState() => _SubjectBottomSheetState();
}

class _SubjectBottomSheetState extends State<_SubjectBottomSheet> {
  final _controller = TextEditingController();
  int _colorValue = SubjectValidators.palette.first;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('New subject', style: TextStyle(fontSize: 20)),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(labelText: 'Name'),
            maxLength: 40,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            children: SubjectValidators.palette
                .map(
                  (colorValue) => ChoiceChip(
                    label: const SizedBox(width: 24),
                    selected: _colorValue == colorValue,
                    selectedColor: Color(colorValue),
                    onSelected: (_) => setState(() => _colorValue = colorValue),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              context.read<SubjectsCubit>().createSubject(
                name: _controller.text,
                colorValue: _colorValue,
              );
              Navigator.of(context).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
