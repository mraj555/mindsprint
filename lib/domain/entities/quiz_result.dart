class QuizResult {
  const QuizResult({
    required this.totalQuestions,
    required this.correctAnswers,
    required this.score,
    required this.percentage,
  });

  final int totalQuestions;
  final int correctAnswers;
  final int score;
  final double percentage;
}
