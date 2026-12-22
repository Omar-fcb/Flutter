import 'package:equatable/equatable.dart';

import '../../domain/entities/note.dart';

enum NoteEditorStatus { initial, loading, saving, success, failure }

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.note,
    this.errorMessage,
  });

  final NoteEditorStatus status;
  final Note? note;
  final String? errorMessage;

  bool get isLoading =>
      status == NoteEditorStatus.loading || status == NoteEditorStatus.saving;

  @override
  List<Object?> get props => [status, note, errorMessage];
}
