import 'dart:async';
import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Component thanh progress bar tự động chạy theo thời gian
class OntimeProcess extends StatefulWidget {
  final Duration duration;
  final VoidCallback? onComplete;
  final Color? backgroundColor;
  final Color? progressColor;
  final double height;
  final bool autoStart;
  final Widget? label;
  final bool showPercentage;

  const OntimeProcess({
    super.key,
    this.duration = const Duration(seconds: 5),
    this.onComplete,
    this.backgroundColor,
    this.progressColor,
    this.height = 20,
    this.autoStart = true,
    this.label,
    this.showPercentage = true,
  });

  @override
  State<OntimeProcess> createState() => _OntimeProcessState();
}

class _OntimeProcessState extends State<OntimeProcess>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _timer;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    if (widget.autoStart) {
      start();
    }
  }

  void start() {
    _progress = 0.0;
    final totalMilliseconds = widget.duration.inMilliseconds;
    final updateInterval = 50;
    final increment = updateInterval / totalMilliseconds;

    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: updateInterval), (timer) {
      setState(() {
        _progress += increment;
        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          widget.onComplete?.call();
          _controller.forward();
        }
      });
    });
  }

  void reset() {
    _timer?.cancel();
    setState(() {
      _progress = 0.0;
    });
    _controller.reset();
  }

  void pause() {
    _timer?.cancel();
  }

  void resume() {
    if (_progress < 1.0) {
      start();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[widget.label!, const SizedBox(height: 8)],
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.grey.shade800,
            borderRadius: BorderRadius.circular(widget.height / 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.height / 2),
            child: Stack(
              children: [
                // Progress bar
                FractionallySizedBox(
                  widthFactor: _progress,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          widget.progressColor ?? Colors.purple,
                          widget.progressColor?.withOpacity(0.7) ??
                              Colors.purple.shade300,
                        ],
                      ),
                    ),
                  ),
                ),
                // Shine effect
                if (_progress > 0 && _progress < 1)
                  Positioned(
                    left: (_progress * MediaQuery.of(context).size.width) - 30,
                    child: Container(
                      width: 60,
                      height: widget.height,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.white.withOpacity(0),
                            Colors.white.withOpacity(0.5),
                            Colors.white.withOpacity(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                // Percentage text
                if (widget.showPercentage)
                  Center(
                    child: Text(
                      '${(_progress * 100).toInt()}%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.height * 0.6,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Progress bar cho SubBar - KHÔNG HIỆN TEXT
class FancyOntimeProcess extends StatefulWidget {
  final Duration duration;
  final VoidCallback? onComplete;
  final double height;
  final bool autoStart;
  final String? label;
  final bool showPercentage; // ✅ Option để hiện/ẩn %

  const FancyOntimeProcess({
    super.key,
    this.duration = const Duration(seconds: 5),
    this.onComplete,
    this.height = 30,
    this.autoStart = true,
    this.label,
    this.showPercentage = false, // ✅ Default không hiện %
  });

  @override
  State<FancyOntimeProcess> createState() => FancyOntimeProcessState();
}

class FancyOntimeProcessState extends State<FancyOntimeProcess>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _glowController;
  Timer? _timer;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    if (widget.autoStart) {
      start();
    }
  }

  void start() {
    _progress = 0.0;
    _progressController.reset();
    _progressController.forward();

    final totalMilliseconds = widget.duration.inMilliseconds;
    final updateInterval = 50;
    final increment = updateInterval / totalMilliseconds;

    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: updateInterval), (timer) {
      setState(() {
        _progress += increment;
        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          widget.onComplete?.call();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.height / 2),
            boxShadow: [
              BoxShadow(
                color: Colors.purple.withOpacity(0.3),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background
              Container(
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(widget.height / 2),
                  border: Border.all(
                    color: Colors.purple.withOpacity(0.3),
                    width: 1,
                  ),
                ),
              ),
              // Progress
              ClipRRect(
                borderRadius: BorderRadius.circular(widget.height / 2),
                child: FractionallySizedBox(
                  widthFactor: _progress,
                  child: AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      return Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.purple.shade700,
                              Colors.purple.shade400,
                              Colors.pink.shade400,
                            ],
                            stops: const [0.0, 0.5, 1.0],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Glow effect
              if (_progress > 0 && _progress < 1)
                Positioned(
                  left: (_progress * 400) - 40,
                  child: AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      return Container(
                        width: 80,
                        height: widget.height,
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withOpacity(
                                0.8 * _glowController.value,
                              ),
                              Colors.white.withOpacity(
                                0.3 * _glowController.value,
                              ),
                              Colors.white.withOpacity(0),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              // ✅ CHỈ HIỆN % KHI showPercentage = true
              if (widget.showPercentage)
                Center(
                  child: Text(
                    '${(_progress * 100).toInt()}%',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: widget.height * 0.4,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.8),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Circular progress (dạng tròn)
class CircularOntimeProcess extends StatefulWidget {
  final Duration duration;
  final VoidCallback? onComplete;
  final double size;
  final bool autoStart;
  final Widget? child;

  const CircularOntimeProcess({
    super.key,
    this.duration = const Duration(seconds: 5),
    this.onComplete,
    this.size = 100,
    this.autoStart = true,
    this.child,
  });

  @override
  State<CircularOntimeProcess> createState() => _CircularOntimeProcessState();
}

class _CircularOntimeProcessState extends State<CircularOntimeProcess>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _timer;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    if (widget.autoStart) {
      start();
    }
  }

  void start() {
    _progress = 0.0;
    final totalMilliseconds = widget.duration.inMilliseconds;
    final updateInterval = 50;
    final increment = updateInterval / totalMilliseconds;

    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: updateInterval), (timer) {
      setState(() {
        _progress += increment;
        if (_progress >= 1.0) {
          _progress = 1.0;
          timer.cancel();
          widget.onComplete?.call();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 8,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.grey.shade800),
            ),
          ),
          SizedBox(
            width: widget.size,
            height: widget.size,
            child: CustomPaint(
              painter: _GradientCircularProgressPainter(
                progress: _progress,
                strokeWidth: 8,
              ),
            ),
          ),
          widget.child ??
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${(_progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class _GradientCircularProgressPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;

  _GradientCircularProgressPainter({
    required this.progress,
    this.strokeWidth = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);
    final gradient = SweepGradient(
      startAngle: -math.pi / 2,
      endAngle: 2 * math.pi - math.pi / 2,
      colors: [
        Colors.purple.shade700,
        Colors.purple.shade400,
        Colors.pink.shade400,
        Colors.purple.shade700,
      ],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
