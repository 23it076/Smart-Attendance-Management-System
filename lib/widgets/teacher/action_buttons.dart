import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'package:flutter/services.dart';

class TeacherActionButtons extends StatefulWidget {
  final VoidCallback onPressed;
  final String label;
  final String subtitle;
  final IconData icon;
  final bool isDestructive;

  const TeacherActionButtons({
    super.key,
    required this.onPressed,
    required this.label,
    required this.subtitle,
    required this.icon,
    this.isDestructive = false,
  });

  @override
  State<TeacherActionButtons> createState() => _TeacherActionButtonsState();
}

class _TeacherActionButtonsState extends State<TeacherActionButtons> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final List<Color> gradientColors = widget.isDestructive
        ? [const Color(0xFFEF5350), const Color(0xFFE53935)]
        : [AppTheme.accentCyan, AppTheme.accentCyanVariant];

    final Color shadowColor = widget.isDestructive
        ? const Color(0xFFEF5350)
        : AppTheme.accentCyan;

    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticFeedback.mediumImpact();
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_isPressed ? 0.96 : 1.0),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: shadowColor.withOpacity(_isPressed ? 0.15 : 0.3),
              blurRadius: _isPressed ? 8 : 20,
              offset: Offset(0, _isPressed ? 2 : 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(widget.icon, size: 32, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              widget.label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.subtitle,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
