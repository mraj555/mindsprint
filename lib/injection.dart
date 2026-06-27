import 'data/datasources/quiz_local_datasource.dart';
import 'data/repositories/quiz_repository_impl.dart';
import 'domain/usecases/get_questions.dart';
import 'presentation/controllers/quiz_controller.dart';

class AppDependencies {
  AppDependencies._();

  static QuizController createQuizController() {
    const dataSource = QuizLocalDataSourceImpl();
    const repository = QuizRepositoryImpl(dataSource);
    const getQuestions = GetQuestions(repository);
    return QuizController(getQuestions);
  }
}
