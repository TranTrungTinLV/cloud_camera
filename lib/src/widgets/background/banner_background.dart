import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BannerBackground extends StatelessWidget {
  const BannerBackground({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: BackgroundCirclesPainter())),
          // Sóng cong dưới cùng
          const Positioned.fill(child: Align(alignment: Alignment.bottomCenter, child: BottomWave())),

          // Logo 4SGen

          // Main Body
          Positioned(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                SizedBox(width: 250.w, child: Image.asset('assets/images/logo.png', fit: BoxFit.fitWidth)),
                child,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class BackgroundCirclesPainter extends CustomPainter {
  const BackgroundCirclesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = const Offset(50, 50);
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..color = const Color(0xFFB8AFA3).withOpacity(0.15) // gần giống hình bạn gửi
          ..strokeWidth = 1;

    const double maxRadius = 200; // nhỏ hơn nhiều so với width
    for (double radius = 10; radius <= maxRadius; radius += 10) {
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BottomWave extends StatelessWidget {
  const BottomWave({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: WaveClipper(),
      child: Container(
        height: 120,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFE0A1), Color(0xFFFFD075)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }
}

class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path =
        Path()
          ..lineTo(0, 20)
          ..quadraticBezierTo(size.width * 0.25, 60, size.width * 0.5, 40)
          ..quadraticBezierTo(size.width * 0.75, 10, size.width, 40)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
