import '../../domain/entities/question.dart';
import '../../domain/repositories/quiz_repository.dart';
import '../datasources/quiz_local_datasource.dart';

class QuizRepositoryImpl implements QuizRepository {
  const QuizRepositoryImpl(this._localDataSource);

  final QuizLocalDataSource _localDataSource;

  @override
  Future<List<Question>> getQuestions() async {
    return _localDataSource.getQuestions();
  }
}
