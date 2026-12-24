import 'package:flutter/material.dart';
import 'dart:math';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    Future.delayed(const Duration(seconds: 3), () async {
      if (!mounted) return;
      String target = '/login';
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          await user.reload().timeout(const Duration(seconds: 4));
          if (FirebaseAuth.instance.currentUser?.emailVerified ?? false) {
            final snap = await FirebaseDatabase.instanceFor(
              app: Firebase.app(),
              databaseURL: 'https://flising-default-rtdb.asia-southeast1.firebasedatabase.app',
            ).ref('users/passengers/${user.uid}').get().timeout(const Duration(seconds: 6));
            if (snap.exists && !(snap.value is Map && (snap.value as Map)['deleted'] == true)) {
              target = '/passenger_main';
            } else {
              try { await user.delete(); } catch (_) { await FirebaseAuth.instance.signOut(); }
            }
          }
        }
      } catch (_) {
        target = '/login';
      }
      if (mounted) Navigator.pushReplacementNamed(context, target);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.circular(36),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  width: 160,
                  height: 160,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'PASSENGER',
                style: TextStyle(
                  color: Color(0xFFE9692C),
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(height: 48),
              AnimatedBuilder(
                animation: _controller,
                builder: (_, __) => CustomPaint(
                  size: const Size(180, 180),
                  painter: _RingPainter(_controller.value),
                ),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.only(bottom: 32),
                child: Text(
                  'FROM VANIMO TO THE WORLD',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 13,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final glowPaint = Paint()
      ..color = const Color(0xFFE9692C).withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius, glowPaint);

    final orangePaint = Paint()
      ..color = const Color(0xFFE9692C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(center, radius, orangePaint);

    final arcPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      2 * pi * progress - pi / 2,
      pi * 1.2,
      false,
      arcPaint,
    );

    final dotAngle = 2 * pi * 0.85 - pi / 2;
    final dotPos = Offset(
      center.dx + radius * cos(dotAngle),
      center.dy + radius * sin(dotAngle),
    );
    canvas.drawCircle(dotPos, 8, Paint()..color = const Color(0xFFE9692C));
    canvas.drawCircle(dotPos, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
