import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'theme.dart';

/// The sky behind the counter: a sun that descends as progress grows and
/// stars that fade in as it sets — or a moon and stars in the night theme.
/// Everything is custom-painted so it animates butter-smooth with progress.
class SkyPainter extends CustomPainter {
  SkyPainter({
    required this.progress,
    required this.palette,
    required this.time,
  });

  final double progress; // 0..1
  final ThemePalette palette;
  final double time; // seconds, for the gentle twinkle

  // Deterministic pseudo-random star field.
  static final List<(double, double, double, double)> _stars =
      List.generate(46, (i) {
    final r = math.Random(i * 7919 + 13);
    return (r.nextDouble(), r.nextDouble(), 0.6 + r.nextDouble() * 1.6,
        0.4 + r.nextDouble() * 0.6);
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    // Stars: fade in as the sun sets (night theme: always visible).
    final starAlpha = palette.isNight
        ? 1.0
        : (progress * 1.6 - 0.35).clamp(0.0, 1.0);
    if (starAlpha > 0.01) {
      for (final (sx, sy, radius, speed) in _stars) {
        final twinkle =
            0.55 + 0.45 * math.sin(time * speed + sx * 20 + sy * 30);
        final paint = Paint()
          ..color = Colors.white.withValues(alpha: starAlpha * twinkle)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(sx * w, sy * h * 0.62),
          radius,
          paint,
        );
      }
    }

    // Horizon glow that deepens as the orb sets.
    final horizonY = h * 0.62;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.orbGlow.withValues(alpha: 0.34 * (0.35 + 0.65 * progress)),
          palette.orbGlow.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: Offset(cx, horizonY), radius: w * 0.62),
      );
    canvas.drawCircle(Offset(cx, horizonY), w * 0.62, glowPaint);

    // The orb: starts high, descends to the horizon as progress -> 1.
    final orbR = math.min(w, h) * 0.085;
    final startY = h * 0.16;
    final orbY = startY + (horizonY - orbR * 0.4 - startY) * progress;
    final orbCenter = Offset(cx, orbY);

    // Soft halo.
    final halo = Paint()
      ..shader = RadialGradient(
        colors: [
          palette.orbGlow.withValues(alpha: 0.55),
          palette.orbGlow.withValues(alpha: 0.0),
        ],
      ).createShader(
        Rect.fromCircle(center: orbCenter, radius: orbR * 3.2),
      );
    canvas.drawCircle(orbCenter, orbR * 3.2, halo);

    if (palette.isNight) {
      // Moon with craters + a soft shadow bite for a crescent feel.
      canvas.drawCircle(
        orbCenter,
        orbR,
        Paint()..color = palette.orb,
      );
      final crater = Paint()..color = const Color(0xFFC7C3E8);
      canvas.drawCircle(orbCenter + Offset(-orbR * 0.3, -orbR * 0.2),
          orbR * 0.18, crater);
      canvas.drawCircle(orbCenter + Offset(orbR * 0.28, orbR * 0.3),
          orbR * 0.13, crater);
      canvas.drawCircle(orbCenter + Offset(orbR * 0.05, -orbR * 0.45),
          orbR * 0.1, crater);
    } else {
      // Sun disc with a warm gradient.
      final sun = Paint()
        ..shader = RadialGradient(
          colors: [palette.goldLight, palette.orb],
          stops: const [0.0, 1.0],
        ).createShader(
          Rect.fromCircle(center: orbCenter, radius: orbR),
        );
      canvas.drawCircle(orbCenter, orbR, sun);
    }
  }

  @override
  bool shouldRepaint(covariant SkyPainter old) =>
      old.progress != progress ||
      old.palette != palette ||
      old.time != time;
}

/// The ring around the counter: 33 tasbih beads that light up one by one,
/// plus the smooth gold progress arc. Custom-painted for a single
/// buttery animation.
class BeadsRingPainter extends CustomPainter {
  BeadsRingPainter({
    required this.progress,
    required this.palette,
    required this.count,
  });

  final double progress; // 0..1
  final ThemePalette palette;
  final int count;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ringR = size.width / 2 - 14;
    final litBeads = (progress * 33).floor();

    // Faint track.
    canvas.drawCircle(
      center,
      ringR,
      Paint()
        ..color = palette.border.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Progress arc with rounded caps.
    if (progress > 0.005) {
      final arcPaint = Paint()
        ..shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: -math.pi / 2 + math.pi * 2,
          colors: [palette.goldLight, palette.gold, palette.accent],
        ).createShader(Rect.fromCircle(center: center, radius: ringR))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: ringR),
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        arcPaint,
      );
    }

    // 33 beads.
    for (var i = 0; i < 33; i++) {
      final angle = -math.pi / 2 + (i / 33) * math.pi * 2;
      final pos = center + Offset(math.cos(angle), math.sin(angle)) * ringR;
      final lit = i < litBeads;
      final isCurrent = i == litBeads && progress < 1;
      final r = isCurrent ? 7.5 : 5.5;
      if (lit) {
        // Glow for lit beads.
        canvas.drawCircle(
          pos,
          r + 5,
          Paint()..color = palette.gold.withValues(alpha: 0.28),
        );
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..shader = RadialGradient(
              colors: [palette.goldLight, palette.gold],
            ).createShader(Rect.fromCircle(center: pos, radius: r)),
        );
      } else {
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color = palette.surfaceAlt
            ..style = PaintingStyle.fill,
        );
        canvas.drawCircle(
          pos,
          r,
          Paint()
            ..color = palette.border
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant BeadsRingPainter old) =>
      old.progress != progress ||
      old.palette != palette ||
      old.count != count;
}
