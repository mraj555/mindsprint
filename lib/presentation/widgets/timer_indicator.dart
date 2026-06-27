import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class TimerIndicator extends StatelessWidget {
  const TimerIndicator({
    super.key,
    required this.timeRemaining,
  });

  final int timeRemaining;

  @override
  Widget build(BuildContext context) {
    final progress = timeRemaining / AppConstants.questionTimeSeconds;
    final isLow = timeRemaining <= 5;

    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 5,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(
                isLow ? AppTheme.error : AppTheme.accent,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$timeRemaining',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isLow ? AppTheme.error : Colors.white,
                ),
              ),
              Text(
                'sec',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
