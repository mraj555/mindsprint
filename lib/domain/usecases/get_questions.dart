import '../entities/question.dart';
import '../repositories/quiz_repository.dart';

class GetQuestions {
  const GetQuestions(this._repository);

  final QuizRepository _repository;

  Future<List<Question>> call() => _repository.getQuestions();
}
