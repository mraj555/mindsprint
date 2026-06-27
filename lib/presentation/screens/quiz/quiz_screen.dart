import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../controllers/quiz_controller.dart';
import '../../widgets/gradient_background.dart';
import '../../widgets/option_tile.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/timer_indicator.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.controller,
  });

  final QuizController controller;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  QuizController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerUpdate);
    _controller.beginQuiz();
  }

  void _onControllerUpdate() {
    if (_controller.status == QuizStatus.completed) {
      final result = _controller.buildResult();
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.result,
        arguments: result,
      );
    } else {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerUpdate);
    super.dispose();
  }

  static const _optionLetters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompact = size.width < 400;
    final question = _controller.currentQuestion;

    return PopScope(
      canPop: _controller.status != QuizStatus.active,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _controller.status == QuizStatus.active) {
          _showExitDialog();
        }
      },
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: _controller.status == QuizStatus.loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.accent),
                  )
                : question == null
                    ? const Center(
                        child: Text(
                          'No questions available',
                          style: TextStyle(color: Colors.white),
                        ),
                      )
                    : Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isCompact ? 16 : 24,
                          vertical: 16,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _QuizHeader(controller: _controller),
                            const SizedBox(height: 24),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(20),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white12,
                                        ),
                                      ),
                                      child: Text(
                                        question.text,
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                          height: 1.4,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    ...List.generate(
                                      question.options.length,
                                      (index) => OptionTile(
                                        label: question.options[index],
                                        optionLetter: _optionLetters[index],
                                        isSelected: _controller
                                                .selectedOptionIndex ==
                                            index,
                                        onTap: () =>
                                            _controller.selectOption(index),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: _controller.isLastQuestion
                                  ? 'Finish Quiz'
                                  : 'Next',
                              icon: _controller.isLastQuestion
                                  ? Icons.flag_rounded
                                  : Icons.arrow_forward_rounded,
                              enabled: _controller.hasSelectedOption,
                              isLoading: _controller.isLoadingNext,
                              onPressed: _controller.hasSelectedOption
                                  ? _controller.goToNextQuestion
                                  : null,
                            ),
                          ],
                        ),
                      ),
          ),
        ),
      ),
    );
  }

  Future<void> _showExitDialog() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Quiz?'),
        content: const Text(
          'Your progress will be lost if you leave now.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );

    if (shouldExit == true && mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _QuizHeader extends StatelessWidget {
  const _QuizHeader({required this.controller});

  final QuizController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${controller.currentIndex + 1}'
                    ' of ${controller.totalQuestions}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: controller.progress,
                      minHeight: 6,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            TimerIndicator(timeRemaining: controller.timeRemaining),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Icon(
              Icons.star_rounded,
              color: AppTheme.accent.withValues(alpha: 0.9),
              size: 20,
            ),
            const SizedBox(width: 6),
            Text(
              'Score: ${controller.score}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
