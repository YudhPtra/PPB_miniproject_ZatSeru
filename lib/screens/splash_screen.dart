// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotateAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _rotateAnim = Tween<double>(begin: 0, end: 1).animate(_controller);
    _fadeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0, 0.5)),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEEDFE),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Bohr berputar
              RotationTransition(
                turns: _rotateAnim,
                child: _buildBohr(),
              ),
              const SizedBox(height: 24),
              Text(
                'ZatSeru',
                style: GoogleFonts.nunito(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF3C3489),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Kimia itu zatseru!',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  color: const Color(0xFF534AB7),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBohr() {
    return SizedBox(
      width: 100,
      height: 100,
      child: CustomPaint(
        painter: _BohrPainter(),
      ),
    );
  }
}

class _BohrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final orbitPaint = Paint()
      ..color = const Color(0xFF7F77DD)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final nucleusPaint = Paint()
      ..color = const Color(0xFFAFA9EC)
      ..style = PaintingStyle.fill;
    final electronPaint = Paint()
      ..color = const Color(0xFF534AB7)
      ..style = PaintingStyle.fill;

    // Inti atom
    canvas.drawCircle(center, 14, nucleusPaint);

    // Orbit 1
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 90, height: 30),
      orbitPaint,
    );
    // Orbit 2 (rotasi 60°)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(1.047); // 60 derajat
    canvas.translate(-center.dx, -center.dy);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 90, height: 30),
      orbitPaint,
    );
    canvas.restore();

    // Orbit 3 (rotasi 120°)
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(2.094); // 120 derajat
    canvas.translate(-center.dx, -center.dy);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 90, height: 30),
      orbitPaint,
    );
    canvas.restore();

    // Elektron-elektron
    canvas.drawCircle(Offset(center.dx + 45, center.dy), 5, electronPaint);
    canvas.drawCircle(Offset(center.dx - 22, center.dy - 38), 5, electronPaint);
    canvas.drawCircle(Offset(center.dx - 22, center.dy + 38), 5, electronPaint);

    // Wajah Bohr di inti
    final facePaint = Paint()
      ..color = const Color(0xFF3C3489)
      ..style = PaintingStyle.fill;
    // Mata kiri & kanan
    canvas.drawCircle(Offset(center.dx - 4, center.dy - 2), 2, facePaint);
    canvas.drawCircle(Offset(center.dx + 4, center.dy - 2), 2, facePaint);
    // Senyum
    final smilePath = Path()
      ..moveTo(center.dx - 4, center.dy + 4)
      ..quadraticBezierTo(center.dx, center.dy + 8, center.dx + 4, center.dy + 4);
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = const Color(0xFF3C3489)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}