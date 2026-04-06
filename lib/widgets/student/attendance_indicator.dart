import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class AttendanceIndicator extends StatelessWidget {
  final double percentage;
  final bool isLoading;

  const AttendanceIndicator({
    super.key,
    required this.percentage,
    this.isLoading = false,
  });

  Color get _indicatorColor {
    if (percentage >= 75) return const Color(0xFF2E7D32); // Emerald Green
    if (percentage >= 50) return AppTheme.accentCyanVariant; // Goldenrod
    return const Color(0xFFD32F2F); // Red
  }

  String get _statusText {
    if (percentage >= 75) return 'Excellent';
    if (percentage >= 50) return 'Average';
    return 'Low';
  }

  Color get _statusBgColor {
    if (percentage >= 75) return const Color(0xFF2E7D32).withOpacity(0.1);
    if (percentage >= 50) return AppTheme.accentCyanVariant.withOpacity(0.1);
    return const Color(0xFFD32F2F).withOpacity(0.1);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            spreadRadius: 0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, color: AppTheme.accentCyan, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Overall Attendance',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusText,
                  style: TextStyle(
                    color: _indicatorColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          isLoading
              ? const SizedBox(
                  height: 160,
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.accentCyan,
                      strokeWidth: 3,
                    ),
                  ),
                )
              : CircularPercentIndicator(
                  radius: 80.0,
                  lineWidth: 12.0,
                  animation: true,
                  animationDuration: 1200,
                  percent: (percentage / 100).clamp(0.0, 1.0),
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                          color: _indicatorColor,
                          letterSpacing: -1,
                        ),
                      ),
                      Text(
                        'Attendance',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  circularStrokeCap: CircularStrokeCap.round,
                  progressColor: _indicatorColor,
                  backgroundColor: _indicatorColor.withOpacity(0.12),
                ),
        ],
      ),
    );
  }
}
