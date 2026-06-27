import 'package:flutter_test/flutter_test.dart';
import 'package:mindsprint/data/data/quiz_questions_data.dart';
import 'package:mindsprint/data/models/question_model.dart';

void main() {
  group('QuestionModel', () {
    test('fromJson creates valid question with 4 options', () {
      final json = QuizQuestionsData.questionsJson.first;
      final question = QuestionModel.fromJson(json);

      expect(question.id, 'q1');
      expect(question.text, isNotEmpty);
      expect(question.options, hasLength(4));
      expect(question.correctOptionIndex, inInclusiveRange(0, 3));
    });

    test('isCorrect returns true for correct option', () {
      final question = QuestionModel.fromJson(
        QuizQuestionsData.questionsJson.first,
      );

      expect(question.isCorrect(2), isTrue);
      expect(question.isCorrect(0), isFalse);
    });

    test('toJson round-trips correctly', () {
      final original = QuestionModel.fromJson(
        QuizQuestionsData.questionsJson.first,
      );
      final restored = QuestionModel.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.text, original.text);
      expect(restored.options, original.options);
      expect(restored.correctOptionIndex, original.correctOptionIndex);
    });
  });

  group('QuizQuestionsData', () {
    test('contains 10 questions', () {
      expect(QuizQuestionsData.questions, hasLength(10));
    });

    test('every question has exactly 4 options', () {
      for (final question in QuizQuestionsData.questions) {
        expect(question.options, hasLength(4));
      }
    });
  });
}
