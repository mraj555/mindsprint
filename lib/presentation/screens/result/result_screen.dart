import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/quiz_result.dart';
import '../../controllers/quiz_controller.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/primary_button.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.result,
    required this.controller,
  });

  final QuizResult result;
  final QuizController controller;

  String get _message {
    if (result.percentage >= 80) return 'Outstanding!';
    if (result.percentage >= 60) return 'Great job!';
    if (result.percentage >= 40) return 'Good effort!';
    return 'Keep practicing!';
  }

  IconData get _icon {
    if (result.percentage >= 80) return Icons.emoji_events_rounded;
    if (result.percentage >= 60) return Icons.thumb_up_alt_rounded;
    if (result.percentage >= 40) return Icons.trending_up_rounded;
    return Icons.school_rounded;
  }

  Color get _accentColor {
    if (result.percentage >= 80) return AppTheme.success;
    if (result.percentage >= 60) return AppTheme.accent;
    if (result.percentage >= 40) return AppTheme.secondary;
    return AppTheme.error;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 400;

    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 20 : 32,
              vertical: 24,
            ),
            child: Column(
              children: [
                const Spacer(),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: child,
                    );
                  },
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _accentColor.withValues(alpha: 0.2),
                      border: Border.all(color: _accentColor, width: 3),
                    ),
                    child: Icon(_icon, size: 48, color: _accentColor),
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  _message,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Quiz Complete',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.white60,
                      ),
                ),
                const SizedBox(height: 40),
                _ResultCard(result: result, accentColor: _accentColor),
                const Spacer(flex: 2),
                PrimaryButton(
                  label: 'Restart Quiz',
                  icon: Icons.refresh_rounded,
                  onPressed: () {
                    controller.restart();
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed(
                        AppRoutes.quiz,
                      );
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.home,
                      (route) => false,
                    );
                  },
                  child: const Text(
                    'Back to Home',
                    style: TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.result,
    required this.accentColor,
  });

  final QuizResult result;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(
            '${result.percentage.toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 56,
              fontWeight: FontWeight.bold,
              color: accentColor,
              height: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your Score',
            style: TextStyle(color: Colors.white60, fontSize: 16),
          ),
          const SizedBox(height: 28),
          const Divider(color: Colors.white12, height: 1),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _StatItem(
                  label: 'Correct',
                  value: '${result.correctAnswers}',
                  color: AppTheme.success,
                ),
              ),
              Container(width: 1, height: 48, color: Colors.white12),
              Expanded(
                child: _StatItem(
                  label: 'Total',
                  value: '${result.totalQuestions}',
                  color: Colors.white,
                ),
              ),
              Container(width: 1, height: 48, color: Colors.white12),
              Expanded(
                child: _StatItem(
                  label: 'Score',
                  value: '${result.score}',
                  color: AppTheme.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 13),
        ),
      ],
    );
  }
}
