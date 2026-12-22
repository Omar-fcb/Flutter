import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../../notes/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';

class SummarizeNote {
  const SummarizeNote(this._studyAiRepository, this._notesRepository);

  final StudyAiRepository _studyAiRepository;
  final NotesRepository _notesRepository;

  Future<String> call(Note note) async {
    if (note.content.length < minNoteLength) {
      throw const AiFailure('Write at least 200 characters to use AI tools');
    }
    final summary = await _studyAiRepository.summarize(note);
    await _notesRepository.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
