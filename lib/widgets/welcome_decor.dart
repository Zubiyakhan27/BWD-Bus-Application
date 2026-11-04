import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Tiny decorative elements for the welcome page. They only use the existing
/// welcome palette (brown / gold / border) at low opacity and never touch the
/// logo, so the page keeps its colour scheme and simply feels less empty.

const double kJourneyStripHeight = 56;
const double kRoadStripHeight = 74;
const double _kDecorMaxWidth = 430;

// ---------------------------------------------------------------------------
// Top: a dotted "journey" line  (origin -> bus -> time -> destination)
// ---------------------------------------------------------------------------

class JourneyStrip extends StatelessWidget {
  const JourneyStrip({super.key});

  static const List<IconData> _icons = <IconData>[
    Icons.location_on_outlined,
    Icons.directions_bus_outlined,
    Icons.schedule_outlined,
    Icons.flag_outlined,
  ];
  static const List<double> _badgeX = <double>[0.14, 0.38, 0.62, 0.86];

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kDecorMaxWidth),
          child: SizedBox(
            height: kJourneyStripHeight,
            width: double.infinity,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, kJourneyStripHeight);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _JourneyPainter()),
                    ),
                    for (var i = 0; i < _icons.length; i++)
                      Positioned(
                        left: size.width * _badgeX[i] - 12,
                        top: _JourneyPainter.yAt(size.width * _badgeX[i], size) -
                            12,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: W.background,
                            border: Border.all(
                              color: alpha(W.gold, 0.75),
                              width: 1.2,
                            ),
                          ),
                          child: Icon(
                            _icons[i],
                            size: 13,
                            color: alpha(W.brown, 0.8),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _JourneyPainter extends CustomPainter {
  static double yAt(double x, Size size) {
    return size.height / 2 +
        6 * math.sin((x / size.width) * 2 * math.pi * 1.25);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = alpha(W.brown, 0.32);
    for (double x = 6; x < size.width - 6; x += 7) {
      canvas.drawCircle(Offset(x, yAt(x, size)), 1.1, dot);
    }
    // small gold "stops" between the badges
    final stop = Paint()..color = alpha(W.gold, 0.85);
    for (final f in const [0.26, 0.50, 0.74]) {
      final x = size.width * f;
      canvas.drawCircle(Offset(x, yAt(x, size)), 2.4, stop);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// Bottom: a quiet road with two bus stops and a small bus gliding by
// ---------------------------------------------------------------------------

class RoadStrip extends StatefulWidget {
  const RoadStrip({super.key});

  @override
  State<RoadStrip> createState() => _RoadStripState();
}

class _RoadStripState extends State<RoadStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.stop();
      _controller.value = 0.4;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kDecorMaxWidth),
          child: SizedBox(
            height: kRoadStripHeight,
            width: double.infinity,
            child: RepaintBoundary(
              child: CustomPaint(painter: _RoadPainter(_controller)),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final groundY = size.height - 22;

    // ground line
    final ground = Paint()
      ..color = W.border
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, groundY), Offset(size.width, groundY), ground);

    // dashed centre line
    final dash = Paint()
      ..color = alpha(W.gold, 0.55)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (double x = 4; x < size.width - 8; x += 18) {
      canvas.drawLine(
        Offset(x, groundY + 11),
        Offset(x + 9, groundY + 11),
        dash,
      );
    }

    // bus stop posts
    _drawStop(canvas, Offset(size.width * 0.2, groundY));
    _drawStop(canvas, Offset(size.width * 0.8, groundY));

    // moving bus (left -> right, wraps around)
    const busWidth = 46.0;
    final travel = size.width + busWidth * 2;
    final x = -busWidth + travel * animation.value;
    final bob = math.sin(animation.value * 2 * math.pi * 40) * 0.5;
    canvas.save();
    canvas.translate(x, groundY + bob);
    _drawBus(canvas);
    canvas.restore();
  }

  void _drawStop(Canvas canvas, Offset base) {
    final pole = Paint()
      ..color = alpha(W.brown, 0.45)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(base, base.translate(0, -24), pole);

    final signRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: base.translate(0, -27), width: 13, height: 9),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(signRect, Paint()..color = alpha(W.gold, 0.9));
    canvas.drawCircle(
      base.translate(0, -27),
      1.8,
      Paint()..color = alpha(W.brown, 0.85),
    );
  }

  void _drawBus(Canvas canvas) {
    // bus faces right; (0,0) is the bottom-left, wheels touch y = 0
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, -19, 46, 16),
      const Radius.circular(4),
    );
    canvas.drawRRect(body, Paint()..color = alpha(W.brown, 0.88));

    // gold stripe
    canvas.drawRect(
      const Rect.fromLTWH(0, -8.5, 46, 2.4),
      Paint()..color = alpha(W.gold, 0.95),
    );

    // windows
    final window = Paint()..color = W.background;
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(4.0 + i * 8.6, -16.5, 6.6, 6.2),
          const Radius.circular(1.5),
        ),
        window,
      );
    }
    // front windscreen
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(38.2, -16.5, 5.6, 7.6),
        const Radius.circular(1.5),
      ),
      window,
    );

    // headlight
    canvas.drawCircle(
      const Offset(44.6, -5.2),
      1.3,
      Paint()..color = alpha(W.gold, 1),
    );

    // wheels
    final wheel = Paint()..color = W.darkBrown;
    final hub = Paint()..color = W.background;
    for (final cx in const [10.0, 36.0]) {
      canvas.drawCircle(Offset(cx, -2.2), 3.6, wheel);
      canvas.drawCircle(Offset(cx, -2.2), 1.3, hub);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadPainter oldDelegate) => false;
}
