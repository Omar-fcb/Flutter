import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NotesStatus { initial, loading, success, failure }

class NotesState extends Equatable {
  const NotesState({
    this.status = NotesStatus.initial,
    this.notes = const [],
    this.errorMessage,
  });

  final NotesStatus status;
  final List<Note> notes;
  final String? errorMessage;

  bool get isLoading => status == NotesStatus.loading;

  @override
  List<Object?> get props => [status, notes, errorMessage];
}
