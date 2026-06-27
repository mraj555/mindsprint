import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'domain/entities/quiz_result.dart';
import 'injection.dart';
import 'presentation/controllers/quiz_controller.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/quiz/quiz_screen.dart';
import 'presentation/screens/result/result_screen.dart';
import 'presentation/screens/splash/splash_screen.dart';

class QuizApp extends StatefulWidget {
  const QuizApp({super.key});

  @override
  State<QuizApp> createState() => _QuizAppState();
}

class _QuizAppState extends State<QuizApp> {
  late final QuizController _quizController;

  @override
  void initState() {
    super.initState();
    _quizController = AppDependencies.createQuizController();
  }

  @override
  void dispose() {
    _quizController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MindSprint Quiz',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: _onGenerateRoute,
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
      case AppRoutes.quiz:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => QuizScreen(controller: _quizController),
        );
      case AppRoutes.result:
        final result = settings.arguments as QuizResult?;
        if (result == null) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => const HomeScreen(),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ResultScreen(
            result: result,
            controller: _quizController,
          ),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
    }
  }
}
