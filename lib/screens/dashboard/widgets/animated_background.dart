import 'dart:math';
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

//  TickerProviderStateMixin (to hold multiple animation objects)
class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {  
  late List<AnimationController> _circleControllers;

  final List<CircleData> circles = const [
    CircleData(size: 300, x: 0.1, y: 0.2, duration: 20),
    CircleData(size: 200, x: 0.8, y: 0.1, duration: 25),
    CircleData(size: 250, x: 0.6, y: 0.7, duration: 22),
    CircleData(size: 180, x: 0.2, y: 0.8, duration: 18),
    CircleData(size: 150, x: 0.9, y: 0.6, duration: 28),
    CircleData(size: 220, x: 0.4, y: 0.4, duration: 24),
  ];

  @override
  void initState() {
    super.initState();
    _circleControllers = List.generate(
      circles.length,
          (index) => AnimationController(
        duration: Duration(seconds: circles[index].duration),
        vsync: this,  // Now this works with multiple controllers
      )..repeat(reverse: true),
    );
  }

  @override
  void dispose() {
    for (var controller in _circleControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return IgnorePointer(
      child: Stack(
        children: [
          for (int i = 0; i < circles.length; i++)
            _buildAnimatedCircle(circles[i], _circleControllers[i], screenSize),
          ..._buildFloatingParticles(screenSize),
        ],
      ),
    );
  }

  Widget _buildAnimatedCircle(
      CircleData circle,
      AnimationController controller,
      Size screenSize,
      ) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final t = controller.value;
        final xOffset = (t * 50).toDouble();
        final yOffset = -(t * 40).toDouble();
        final scale = 1 + t * 0.2;

        return Positioned(
          left: (screenSize.width * circle.x) + xOffset,
          top: (screenSize.height * circle.y) + yOffset,
          child: Transform.scale(
            scale: scale,
            child: Container(
              width: circle.size,
              height: circle.size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3BC1A8).withOpacity(0.15),
                    const Color(0xFF249E94).withOpacity(0.05),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.5, 1],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildFloatingParticles(Size screenSize) {
    final particles = <Widget>[];
    final random = Random();

    for (int i = 0; i < 15; i++) {
      final startX = random.nextDouble() * screenSize.width;
      final startY = random.nextDouble() * screenSize.height;
      final size = 8.0 + random.nextDouble() * 12;
      final duration = 15 + random.nextDouble() * 10;

      particles.add(
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: (duration * 1000).toInt()),
          curve: Curves.easeInOut,
          builder: (context, value, child) {
            final yOffset = -value * 120;
            // Calculate opacity value and explicitly cast to double
            double opacityValue;
            if (value < 0.5) {
              opacityValue = (value * 2).clamp(0.0, 1.0).toDouble();
            } else {
              opacityValue = ((1 - value) * 2).clamp(0.0, 1.0).toDouble();
            }
            final scale = 0.8 + value * 0.4;

            return Positioned(
              left: startX + (value - 0.5) * 60,
              top: startY + yOffset,
              child: Transform.scale(
                scale: scale,
                child: Opacity(
                  opacity: opacityValue,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.4),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3BC1A8).withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    return particles;
  }
}

class CircleData {
  final double size;
  final double x;
  final double y;
  final int duration;

  const CircleData({
    required this.size,
    required this.x,
    required this.y,
    required this.duration,
  });
}