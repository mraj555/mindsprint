import '../data/quiz_questions_data.dart';
import '../models/question_model.dart';

abstract class QuizLocalDataSource {
  Future<List<QuestionModel>> getQuestions();
}

class QuizLocalDataSourceImpl implements QuizLocalDataSource {
  const QuizLocalDataSourceImpl();
  @override
  Future<List<QuestionModel>> getQuestions() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return QuizQuestionsData.questions;
  }
}
