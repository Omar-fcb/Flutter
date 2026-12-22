import 'dart:convert';

import '../../../../core/error/failure.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';

const aiCouldNotGenerateMessage = "AI couldn't generate this. Try again.";

List<QuizQuestion> parseQuizJson(String rawJson) {
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) throw const FormatException();
    final questions = decoded['questions'];
    if (questions is! List || questions.length != 5) {
      throw const FormatException();
    }

    return questions.map((questionJson) {
      if (questionJson is! Map) throw const FormatException();
      final question = questionJson['question'];
      final options = questionJson['options'];
      final correctIndex = questionJson['correctIndex'];
      final explanation = questionJson['explanation'];
      if (question is! String ||
          question.trim().isEmpty ||
          options is! List ||
          options.length != 4 ||
          options.any((option) => option is! String || option.trim().isEmpty) ||
          correctIndex is! int ||
          correctIndex < 0 ||
          correctIndex > 3 ||
          explanation is! String ||
          explanation.trim().isEmpty) {
        throw const FormatException();
      }
      return QuizQuestion(
        question: question.trim(),
        options: options.map((option) => (option as String).trim()).toList(),
        correctIndex: correctIndex,
        explanation: explanation.trim(),
      );
    }).toList();
  } catch (_) {
    throw const AiFailure(aiCouldNotGenerateMessage);
  }
}

List<Flashcard> parseFlashcardsJson(String rawJson) {
  try {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) throw const FormatException();
    final cards = decoded['flashcards'];
    if (cards is! List || cards.length != 8) {
      throw const FormatException();
    }

    return cards.map((cardJson) {
      if (cardJson is! Map) throw const FormatException();
      final front = cardJson['front'];
      final back = cardJson['back'];
      if (front is! String ||
          front.trim().isEmpty ||
          back is! String ||
          back.trim().isEmpty ||
          back.trim().split(RegExp(r'\s+')).length > 30) {
        throw const FormatException();
      }
      return Flashcard(front: front.trim(), back: back.trim());
    }).toList();
  } catch (_) {
    throw const AiFailure(aiCouldNotGenerateMessage);
  }
}
