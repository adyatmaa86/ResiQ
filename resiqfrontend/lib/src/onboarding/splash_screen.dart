import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/config.dart';
import '../landing/landing.dart';
import '../petugas/landing_petugas.dart';
import '../auth/login_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _greenController;
  late AnimationController _whiteController;
  late Animation<double> _greenCircleAnimation;
  late Animation<double> _whiteCircleAnimation;

  @override
  void initState() {
    super.initState();

    _greenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _whiteController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _greenCircleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _greenController, curve: Curves.easeOut),
    );

    _whiteCircleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _whiteController, curve: Curves.easeOut),
    );

    _runSplashSequence();
  }

  Future<void> _runSplashSequence() async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    await _greenController.forward();
    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;

    await _whiteController.forward();
    if (!mounted) return;

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final userId = prefs.getInt('user_id');
    final peran = prefs.getString('user_peran');

    if (token == null || userId == null) {
      _navigateTo(const OnboardingScreen());
      return;
    }

    var sessionValid = true;
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.userProfile}'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 5));

      if (response.statusCode == 401) {
        await prefs.clear();
        sessionValid = false;
      }
    } catch (_) {
      sessionValid = true;
    }

    if (!mounted) return;

    if (sessionValid) {
      _navigateTo(
        peran == 'petugas'
            ? LandingPetugasScreen(token: token, userId: userId)
            : LandingScreen(token: token, userId: userId),
      );
    } else {
      _navigateTo(const LoginScreen());
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => screen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  void dispose() {
    _greenController.dispose();
    _whiteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: Listenable.merge([_greenController, _whiteController]),
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              if (_greenCircleAnimation.value > 0)
                ClipPath(
                  clipper: EllipseClipper(
                    progress: _greenCircleAnimation.value,
                    centerOffset: const Offset(0.7, 0.7),
                  ),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: const Color(0xFF4EA35F),
                  ),
                ),

              if (_whiteCircleAnimation.value > 0)
                ClipPath(
                  clipper: EllipseClipper(
                    progress: _whiteCircleAnimation.value,
                    centerOffset: const Offset(-0.7, -0.7),
                  ),
                  child: Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.white,
                  ),
                ),

              Center(
                child: Builder(
                  builder: (context) {
                    final bool isGreenBackground =
                        _greenCircleAnimation.value > 0.4 &&
                            _whiteCircleAnimation.value < 0.5;

                    final String logoAsset = isGreenBackground
                        ? 'assets/images/splashlogo1.png'
                        : 'assets/images/splashlogo2.png';

                    return Image.asset(
                      logoAsset,
                      width: 350,
                      height: 150,
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class EllipseClipper extends CustomClipper<Path> {
  final double progress;
  final Offset centerOffset;

  EllipseClipper({required this.progress, required this.centerOffset});

  @override
  Path getClip(Size size) {
    final path = Path();

    final centerX = size.width * (0.5 + centerOffset.dx);
    final centerY = size.height * (0.5 + centerOffset.dy);

    final maxRadius = size.longestSide * 2.2;
    final rx = maxRadius * progress;
    final ry = maxRadius * 1.1 * progress;

    final rect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: rx * 2,
      height: ry * 2,
    );

    path.addOval(rect);
    return path;
  }

  @override
  bool shouldReclip(covariant EllipseClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}
