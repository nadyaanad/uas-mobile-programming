import 'package:flutter/material.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..repeat(reverse: true);

    _animation = Tween<double>(begin: 0, end: 20).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    Future.delayed(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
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
      body: Stack(
        children: [
          // BACKGROUND GRADIENT + WAVE ANIMATED
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return ClipPath(
                clipper: WaveClipper(_animation.value),
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.6,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0F4C75), Color(0xFF3282B8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              );
            },
          ),

          // ISI SPLASH
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, -_animation.value / 2),
                      child: child,
                    );
                  },
                  child: const CircleAvatar(
                    radius: 55,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.restaurant_menu,
                      size: 55,
                      color: Color(0xFF0F4C75), // biru tua
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Kantin Zanuba',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E3A8A), // navy / biru gelap
                    shadows: [
                      Shadow(
                        offset: Offset(2, 2),
                        blurRadius: 3,
                        color: Colors.black38,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Pesan Makanan Jadi Lebih Mudah',
                  style: TextStyle(
                    color: Color(0xFF1E3A8A), // navy / biru gelap
                    shadows: [
                      Shadow(
                        offset: Offset(1, 1),
                        blurRadius: 2,
                        color: Colors.black26,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                const CircularProgressIndicator(
                  color: Color(0xFF1E3A8A), // kontras & elegan
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// WAVE CLIPPER ANIMATED
class WaveClipper extends CustomClipper<Path> {
  final double waveHeight;
  WaveClipper(this.waveHeight);

  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height - 80);

    // Gelombang smooth dengan 2 titik kontrol
    path.quadraticBezierTo(
        size.width / 4, size.height - 80 - waveHeight,
        size.width / 2, size.height - 80);
    path.quadraticBezierTo(
        3 * size.width / 4, size.height - 80 + waveHeight,
        size.width, size.height - 80);

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(WaveClipper oldClipper) => true;
}
