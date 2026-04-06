import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class StudentActionButtons extends StatefulWidget {
  final VoidCallback onScanPressed;

  const StudentActionButtons({
    super.key,
    required this.onScanPressed,
  });

  @override
  State<StudentActionButtons> createState() => _StudentActionButtonsState();
}

class _StudentActionButtonsState extends State<StudentActionButtons> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticFeedback.mediumImpact();
        widget.onScanPressed();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()..scale(_isPressed ? 0.96 : 1.0),
        padding: const EdgeInsets.symmetric(vertical: 28),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isPressed
                ? [const Color(0xFF3F51B5), const Color(0xFF7B1FA2)]
                : [const Color(0xFF5C6BC0), const Color(0xFF9C27B0)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF9C27B0).withOpacity(_isPressed ? 0.2 : 0.35),
              blurRadius: _isPressed ? 8 : 20,
              offset: Offset(0, _isPressed ? 2 : 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.qr_code_scanner_rounded, size: 36, color: Colors.white),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tap to Check-In',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Scan teacher\'s QR code to mark attendance',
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
