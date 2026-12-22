import 'dart:convert';

import 'package:flutter_application_1/core/error/failure.dart';
import 'package:flutter_application_1/features/study_tools/data/parsers/study_ai_parsers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('valid quiz JSON parses to 5 questions', () {
    final questions = List.generate(
      5,
      (index) => {
        'question': 'Question $index?',
        'options': ['A', 'B', 'C', 'D'],
        'correctIndex': 0,
        'explanation': 'A is correct.',
      },
    );
    expect(parseQuizJson(jsonEncode({'questions': questions})), hasLength(5));
  });

  test('invalid quiz JSON throws AiFailure', () {
    expect(() => parseQuizJson('{"questions":[]}'), throwsA(isA<AiFailure>()));
  });

  test('valid flashcard JSON parses to 8 cards', () {
    final cards = List.generate(
      8,
      (index) => {'front': 'Front $index', 'back': 'Back $index'},
    );
    final encoded = _encodeCards(cards);

    expect(parseFlashcardsJson(encoded), hasLength(8));
  });

  test('flashcard with a back over 30 words throws AiFailure', () {
    final cards = List.generate(
      8,
      (index) => {'front': 'Front $index', 'back': 'ok'},
    );
    cards[0]['back'] = List.filled(31, 'word').join(' ');

    expect(
      () => parseFlashcardsJson(_encodeCards(cards)),
      throwsA(isA<AiFailure>()),
    );
  });
}

String _encodeCards(List<Map<String, String>> cards) =>
    jsonEncode({'flashcards': cards});
