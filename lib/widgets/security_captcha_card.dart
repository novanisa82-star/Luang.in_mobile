import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:luang_in/utils/pallete_color.dart';

class SecurityCaptchaCard extends StatelessWidget {
  final String captchaCode;
  final TextEditingController textController;
  final bool isLoading;
  final VoidCallback onRefresh;
  final String? helperText;

  const SecurityCaptchaCard({
    super.key,
    required this.captchaCode,
    required this.textController,
    required this.isLoading,
    required this.onRefresh,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF8FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: PalleteColor.primaryPurple.withOpacity(0.22),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: PalleteColor.primaryPurple.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.verified_user_rounded,
                size: 16,
                color: PalleteColor.primaryPurple,
              ),
              const SizedBox(width: 6),
              const Expanded(
                child: Text(
                  'Verifikasi Keamanan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: PalleteColor.textDark,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: PalleteColor.lightPurple,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Anti-Bot',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: PalleteColor.primaryPurple,
                  ),
                ),
              ),
            ],
          ),
          if (helperText != null && helperText!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              helperText!,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFD94B5B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE4E4E7)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: isLoading
                        ? const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: PalleteColor.primaryPurple,
                              ),
                            ),
                          )
                        : CustomPaint(
                            painter: _CaptchaCanvasPainter(captchaCode),
                            child: const SizedBox.expand(),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: PalleteColor.lightPurple,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: isLoading ? null : onRefresh,
                  child: Container(
                    width: 48,
                    height: 52,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: PalleteColor.primaryPurple,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: textController,
            textCapitalization: TextCapitalization.characters,
            maxLength: 5,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: PalleteColor.textDark,
            ),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Ketik 5 kode di atas',
              hintStyle: const TextStyle(
                color: Color(0xFFA1A1AA),
                fontSize: 13,
                letterSpacing: 0,
                fontWeight: FontWeight.w400,
              ),
              prefixIcon: const Icon(
                Icons.security_rounded,
                size: 19,
                color: PalleteColor.primaryPurple,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFFE4E4E7),
                  width: 1.2,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: PalleteColor.primaryPurple,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 280.ms).slideY(begin: 0.06, end: 0);
  }
}

class _CaptchaCanvasPainter extends CustomPainter {
  final String code;

  _CaptchaCanvasPainter(this.code);

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF3EEFF), Color(0xFFFFFFFF), Color(0xFFF5F0FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final random = math.Random(code.hashCode);

    // Garis pengacak halus
    final linePaint = Paint()
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < 4; i++) {
      linePaint.color = PalleteColor.primaryPurple.withOpacity(0.18);
      final path = Path()
        ..moveTo(0, random.nextDouble() * size.height)
        ..quadraticBezierTo(
          size.width * 0.5,
          random.nextDouble() * size.height,
          size.width,
          random.nextDouble() * size.height,
        );
      canvas.drawPath(path, linePaint);
    }

    // Titik noise
    final dotPaint = Paint();
    for (int i = 0; i < 25; i++) {
      dotPaint.color = PalleteColor.primaryPurple.withOpacity(
        0.12 + random.nextDouble() * 0.15,
      );
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        1.2 + random.nextDouble() * 1.2,
        dotPaint,
      );
    }

    if (code.isEmpty) return;

    final colors = [
      const Color(0xFF5B21B6),
      const Color(0xFF7C3AED),
      const Color(0xFF1E1E2D),
      const Color(0xFF6D28D9),
      const Color(0xFF4C1D95),
    ];

    final step = size.width / (code.length + 1);
    for (int i = 0; i < code.length; i++) {
      final char = code[i];
      final angle = (random.nextDouble() - 0.5) * 0.36;
      final yOffset = (random.nextDouble() - 0.5) * 8;

      final textPainter = TextPainter(
        text: TextSpan(
          text: char,
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w900,
            color: colors[i % colors.length],
            letterSpacing: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      final dx = step * (i + 1);
      final dy = (size.height / 2) + yOffset;
      canvas.translate(dx, dy);
      canvas.rotate(angle);
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CaptchaCanvasPainter oldDelegate) {
    return oldDelegate.code != code;
  }
}
