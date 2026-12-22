import '../repositories/notes_repository.dart';
import '../validators/note_validators.dart';

class CreateNote {
  const CreateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String title,
    required String content,
  }) async {
    NoteValidators.validateTitle(title);
    NoteValidators.validateContent(content);
    await _repository.createNote(
      subjectId: subjectId,
      title: title.trim(),
      content: content,
    );
  }
}
