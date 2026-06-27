import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/quiz_result.dart';
import '../../domain/usecases/get_questions.dart';

enum QuizStatus { initial, loading, active, completed }

class QuizController extends ChangeNotifier {
  QuizController(this._getQuestions);

  final GetQuestions _getQuestions;

  QuizStatus _status = QuizStatus.initial;
  List<Question> _questions = [];
  int _currentIndex = 0;
  int? _selectedOptionIndex;
  int _score = 0;
  int _timeRemaining = AppConstants.questionTimeSeconds;
  Timer? _timer;
  bool _isLoadingNext = false;

  QuizStatus get status => _status;
  List<Question> get questions => _questions;
  int get currentIndex => _currentIndex;
  int? get selectedOptionIndex => _selectedOptionIndex;
  int get score => _score;
  int get timeRemaining => _timeRemaining;
  bool get isLoadingNext => _isLoadingNext;

  Question? get currentQuestion =>
      _questions.isEmpty ? null : _questions[_currentIndex];

  int get totalQuestions => _questions.length;

  double get progress =>
      totalQuestions == 0 ? 0 : (_currentIndex + 1) / totalQuestions;

  bool get isLastQuestion => _currentIndex >= _questions.length - 1;

  bool get hasSelectedOption => _selectedOptionIndex != null;

  Future<void> beginQuiz() async {
    if (_questions.isEmpty) {
      await loadQuestions();
    } else {
      restart();
    }
  }

  Future<void> loadQuestions() async {
    _status = QuizStatus.loading;
    notifyListeners();

    try {
      _questions = await _getQuestions();
      _status = QuizStatus.active;
      _resetQuizState();
      _startTimer();
    } catch (_) {
      _status = QuizStatus.initial;
    }

    notifyListeners();
  }

  void selectOption(int index) {
    if (_status != QuizStatus.active || _isLoadingNext) return;
    _selectedOptionIndex = index;
    notifyListeners();
  }

  Future<void> goToNextQuestion() async {
    if (_status != QuizStatus.active || _isLoadingNext) return;

    _isLoadingNext = true;
    _stopTimer();
    _recordAnswer();
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 200));

    if (isLastQuestion) {
      _completeQuiz();
    } else {
      _currentIndex++;
      _selectedOptionIndex = null;
      _timeRemaining = AppConstants.questionTimeSeconds;
      _isLoadingNext = false;
      _startTimer();
      notifyListeners();
    }
  }

  void _onTimeUp() {
    if (_status != QuizStatus.active || _isLoadingNext) return;
    goToNextQuestion();
  }

  void _recordAnswer() {
    final question = currentQuestion;
    if (question == null) return;

    if (_selectedOptionIndex != null &&
        question.isCorrect(_selectedOptionIndex!)) {
      _score++;
    }
  }

  void _completeQuiz() {
    _status = QuizStatus.completed;
    _isLoadingNext = false;
    _stopTimer();
    notifyListeners();
  }

  QuizResult buildResult() {
    final total = totalQuestions;
    final percentage = total == 0 ? 0.0 : (_score / total) * 100;

    return QuizResult(
      totalQuestions: total,
      correctAnswers: _score,
      score: _score,
      percentage: percentage,
    );
  }

  void restart() {
    _resetQuizState();
    _status = QuizStatus.active;
    _startTimer();
    notifyListeners();
  }

  void _resetQuizState() {
    _currentIndex = 0;
    _selectedOptionIndex = null;
    _score = 0;
    _timeRemaining = AppConstants.questionTimeSeconds;
    _isLoadingNext = false;
    _stopTimer();
  }

  void _startTimer() {
    _stopTimer();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0) {
        _timeRemaining--;
        notifyListeners();
      } else {
        _onTimeUp();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
