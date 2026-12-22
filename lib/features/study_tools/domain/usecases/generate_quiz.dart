import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';

class GenerateQuiz {
  const GenerateQuiz(this._repository);

  final StudyAiRepository _repository;

  Future<List<QuizQuestion>> call(Note note) async {
    if (note.content.length < minNoteLength) {
      throw const AiFailure('Write at least 200 characters to use AI tools');
    }
    return _repository.generateQuiz(note);
  }
}
