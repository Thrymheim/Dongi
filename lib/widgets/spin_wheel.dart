// چرخ گردان با CustomPainter
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/spin_math.dart';
import '../models/player.dart';
import '../theme/app_theme.dart';

class SpinWheel extends StatelessWidget {
  final List<Player> players;
  final double rotation;
  final Set<int> savedIndices;
  final double size;

  const SpinWheel({
    super.key,
    required this.players,
    required this.rotation,
    this.savedIndices = const <int>{},
    this.size = 320,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: size,
      height: size + 10,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 6,
            child: CustomPaint(
              size: Size.square(size),
              painter: _WheelPainter(
                players: players,
                rotation: rotation,
                savedIndices: savedIndices,
                ringColor: scheme.surface,
                textColor: Colors.white,
              ),
            ),
          ),
          // نشانگر وسط چرخ
          Container(
            width: size * 0.17,
            height: size * 0.17,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.surface,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Icon(
              Icons.casino_rounded,
              size: size * 0.09,
              color: scheme.primary,
            ),
          ),
          // اشاره‌گر بالای چرخ
          Positioned(
            top: 0,
            child: CustomPaint(
              size: const Size(26, 30),
              painter: _PointerPainter(color: scheme.primary),
            ),
          ),
        ],
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  final List<Player> players;
  final double rotation;
  final Set<int> savedIndices;
  final Color ringColor;
  final Color textColor;

  _WheelPainter({
    required this.players,
    required this.rotation,
    required this.savedIndices,
    required this.ringColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (players.isEmpty) return;

    final Offset center = size.center(Offset.zero);
    final double radius = size.width / 2;
    final int count = players.length;
    final double sweep = sectorSweep(count);
    final double start = paintStartAngle(rotation, count);

    // حلقه‌ی سفید دور چرخ
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = ringColor,
    );

    final double wheelRadius = radius - 7;
    final Rect wheelRect = Rect.fromCircle(center: center, radius: wheelRadius);

    // سایه
    canvas.drawCircle(
      center,
      wheelRadius,
      Paint()..color = Colors.black.withValues(alpha: 0.06),
    );

    for (var i = 0; i < count; i++) {
      final Color color = savedIndices.contains(i)
          ? AppColors.eliminated
          : AppColors.wheel[i % AppColors.wheel.length];
      canvas.drawArc(
        wheelRect,
        start + i * sweep,
        sweep,
        true,
        Paint()..color = color,
      );
    }

    // خطوط جداکننده
    final Paint divider = Paint()
      ..color = ringColor.withValues(alpha: 0.85)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < count; i++) {
      final double angle = start + i * sweep;
      canvas.drawLine(
        center,
        center + Offset(math.cos(angle), math.sin(angle)) * wheelRadius,
        divider,
      );
    }

    // اسم نفرات
    for (var i = 0; i < count; i++) {
      final String name = players[i].name;
      final double mid = start + (i + 0.5) * sweep;

      var labelAngle = mid + math.pi / 2;
      final double normalized = normalizeAngle(labelAngle);
      if (normalized > math.pi / 2 && normalized < 3 * math.pi / 2) {
        labelAngle += math.pi;
      }

      final TextPainter painter = TextPainter(
        text: TextSpan(
          text: name,
          style: TextStyle(
            color: savedIndices.contains(i) ? Colors.white70 : textColor,
            fontSize: _fontSize(count),
            fontWeight: FontWeight.w700,
            fontFamily: 'Vazirmatn',
            decoration: savedIndices.contains(i) ? TextDecoration.lineThrough : null,
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: wheelRadius * 0.52);

      canvas.save();
      canvas.translate(
        center.dx + math.cos(mid) * wheelRadius * 0.68,
        center.dy + math.sin(mid) * wheelRadius * 0.68,
      );
      canvas.rotate(labelAngle);
      painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
      canvas.restore();
    }
  }

  double _fontSize(int count) {
    if (count <= 3) return 19;
    if (count <= 5) return 17;
    if (count <= 6) return 15;
    return 13;
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.rotation != rotation ||
      oldDelegate.players != players ||
      oldDelegate.savedIndices != savedIndices;
}

class _PointerPainter extends CustomPainter {
  final Color color;

  _PointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.3), 4, false);
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PointerPainter oldDelegate) =>
      oldDelegate.color != color;
}
