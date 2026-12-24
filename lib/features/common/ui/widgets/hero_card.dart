import 'package:flutter/material.dart';

import '../../../../extensions/build_context_extension.dart';
import '../../../../theme/app_palette.dart';

/// The gradient banner that carries the theme's look.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final skin = context.skin;
    return GradientBox(
      colors: skin.hero,
      pattern: skin.pattern,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            child: DefaultTextStyle.merge(
              style: TextStyle(color: skin.heroForeground),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class GradientBox extends StatelessWidget {
  const GradientBox({
    super.key,
    required this.colors,
    required this.pattern,
    required this.child,
  });

  final List<Color> colors;
  final HeroPattern pattern;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        ),
        child: CustomPaint(painter: _PatternPainter(pattern), child: child),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter(this.pattern);

  final HeroPattern pattern;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.08);
    switch (pattern) {
      case HeroPattern.none:
        break;
      case HeroPattern.stripes:
        paint
          ..color = const Color(0x1AFFDC82)
          ..strokeWidth = 14;
        for (var x = -size.height; x < size.width; x += 56) {
          canvas.drawLine(
              Offset(x, size.height), Offset(x + size.height, 0), paint);
        }
      case HeroPattern.grid:
        for (var x = 0.0; x < size.width; x += 16) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), paint);
        }
        for (var y = 0.0; y < size.height; y += 16) {
          canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), paint);
        }
      case HeroPattern.stars:
        paint.color = Colors.white.withValues(alpha: 0.6);
        // A fixed scatter, so stars do not move between repaints.
        for (var i = 0; i < 40; i++) {
          final x = (i * 73.0) % (size.width + 1);
          final y = (i * 41.0) % (size.height + 1);
          canvas.drawCircle(Offset(x, y), i % 3 == 0 ? 1.4 : 0.8, paint);
        }
      case HeroPattern.columns:
        paint.color = const Color(0x174DFA7D);
        for (var x = 0.0; x < size.width; x += 12) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 1, size.height), paint);
        }
      case HeroPattern.glow:
        final rect = Offset.zero & size;
        canvas.drawRect(
          rect,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment.topRight,
              radius: 1.2,
              colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
            ).createShader(rect),
        );
    }
  }

  @override
  bool shouldRepaint(_PatternPainter old) => old.pattern != pattern;
}
