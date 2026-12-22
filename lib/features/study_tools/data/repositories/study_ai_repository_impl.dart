import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../notes/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../parsers/study_ai_parsers.dart';

class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl();

  AiFailure _mapError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('quota') ||
        text.contains('resource-exhausted') ||
        text.contains('unavailable') ||
        text.contains('model')) {
      return const AiFailure('AI is busy right now. Try again later.');
    }
    if (error is AiFailure) return error;
    return const AiFailure(aiCouldNotGenerateMessage);
  }

  GenerativeModel _model({GenerationConfig? generationConfig}) =>
      FirebaseAI.googleAI().generativeModel(
        model: aiModelName,
        generationConfig: generationConfig,
      );

  @override
  Future<String> summarize(Note note) async {
    try {
      final prompt =
          'Create 3–6 bullet points summarizing this note. '
          'Write in the same language as the note. '
          'Use only the title and content below.\n\n'
          'Title: ${note.title}\n\nContent:\n${note.content}';
      final response = await _model().generateContent([Content.text(prompt)]);
      final text = response.text?.trim();
      if (text == null || text.isEmpty) {
        throw const AiFailure(aiCouldNotGenerateMessage);
      }
      final bulletLines = text
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.startsWith('-') || line.startsWith('•'))
          .toList();
      if (bulletLines.length < 3 || bulletLines.length > 6) {
        throw const AiFailure(aiCouldNotGenerateMessage);
      }
      return bulletLines.join('\n');
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async {
    final schema = Schema.object(
      properties: {
        'questions': Schema.array(
          minItems: quizSize,
          maxItems: quizSize,
          items: Schema.object(
            properties: {
              'question': Schema.string(),
              'options': Schema.array(
                minItems: 4,
                maxItems: 4,
                items: Schema.string(),
              ),
              'correctIndex': Schema.integer(minimum: 0, maximum: 3),
              'explanation': Schema.string(),
            },
          ),
        ),
      },
    );
    try {
      final prompt =
          'Generate exactly 5 multiple-choice questions from this note. '
          'Use the same language as the note. '
          'Each question must have exactly 4 options and exactly 1 correct answer. '
          'Only use the title and content below.\n\n'
          'Title: ${note.title}\n\nContent:\n${note.content}';
      final response = await _model(
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: schema,
        ),
      ).generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text == null) throw const AiFailure(aiCouldNotGenerateMessage);
      return parseQuizJson(text);
    } catch (error) {
      throw _mapError(error);
    }
  }

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async {
    final schema = Schema.object(
      properties: {
        'flashcards': Schema.array(
          minItems: flashcardCount,
          maxItems: flashcardCount,
          items: Schema.object(
            properties: {'front': Schema.string(), 'back': Schema.string()},
          ),
        ),
      },
    );
    try {
      final prompt =
          'Generate exactly 8 flashcards from this note. '
          'Use the same language as the note. '
          'Each answer/back must contain at most 30 words. '
          'Only use the title and content below.\n\n'
          'Title: ${note.title}\n\nContent:\n${note.content}';
      final response = await _model(
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: schema,
        ),
      ).generateContent([Content.text(prompt)]);
      final text = response.text;
      if (text == null) throw const AiFailure(aiCouldNotGenerateMessage);
      return parseFlashcardsJson(text);
    } catch (error) {
      throw _mapError(error);
    }
  }
}
