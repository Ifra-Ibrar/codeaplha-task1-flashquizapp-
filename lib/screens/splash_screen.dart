/*import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/home_screen.dart';
import '../auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  final bool isDarkMode;

  const SplashScreen({super.key, required this.isDarkMode});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<double> _logoScale;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeText;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _fadeText = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    Timer(const Duration(seconds: 3), _navigateNext);
  }

  void _navigateNext() {
    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => user != null
            ? HomeScreen(isDarkMode: widget.isDarkMode, onThemeChanged: (_) {})
            : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF9D8AD6), Color(0xFFC7B2E3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 80, left: 30, child: _glowCircle(100)),
            Positioned(bottom: 80, right: 50, child: _glowCircle(120)),

            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(
                  scale: _logoScale,
                  child: _buildLogo(), // Reuse logo design
                ),
                const SizedBox(height: 25),
                FadeTransition(
                  opacity: _fadeText,
                  child: const Text(
                    "FlashQuiz",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: Colors.white,
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: _fadeText,
                  child: const Text(
                    "Sharpen your mind ⚡",
                    style: TextStyle(fontSize: 15, color: Colors.white70),
                  ),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 150,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation(Colors.white),
                    minHeight: 4,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.12),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.15),
            blurRadius: 25,
            spreadRadius: 15,
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFF5E8FF), Color(0xFFBFA5E6)],
          center: Alignment.center,
          radius: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFcbb7f3).withOpacity(0.6),
            blurRadius: 25,
            spreadRadius: 6,
          ),
        ],
      ),
      child: const Icon(
        Icons.flash_on_rounded,
        color: Color(0xFF6A43B5),
        size: 60,
      ),
    );
  }
}
*/
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../screens/home_screen.dart';
import '../auth/login_screen.dart';

class SplashScreen extends StatefulWidget {
  final bool isDarkMode;
  const SplashScreen({super.key, required this.isDarkMode});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _fadeController;
  late final Animation<double> _logoScale;
  late final Animation<double> _fadeText;

  @override
  void initState() {
    super.initState();

    // Logo breathing animation
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.95, end: 1.1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    // Fade animation
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _fadeText = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    // Navigate next after a short delay (show splash)
    Timer(const Duration(seconds: 3), _navigateNext);
  }

  Future<void> _navigateNext() async {
    if (!mounted) return;

    // Get current Firebase user
    final user = FirebaseAuth.instance.currentUser;

    // Small delay to let splash finish animation
    await Future.delayed(const Duration(milliseconds: 300));

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => user != null
            ? HomeScreen(isDarkMode: widget.isDarkMode, onThemeChanged: (_) {})
            : const LoginScreen(),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🎨 Dark/light mode colors
    final bgGradient = widget.isDarkMode
        ? const LinearGradient(
            colors: [Color(0xFF1E1E2C), Color(0xFF3B3B5B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : const LinearGradient(
            colors: [Color(0xFF9D8AD6), Color(0xFFC7B2E3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );

    final mainTextColor = widget.isDarkMode ? Colors.white : Colors.white;
    final subTextColor = widget.isDarkMode ? Colors.white70 : Colors.white70;

    return Scaffold(
      backgroundColor: widget.isDarkMode
          ? const Color(0xFF1E1E2C)
          : const Color(0xFF9D8AD6),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: bgGradient),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 90, left: 40, child: _glowCircle(100)),
            Positioned(bottom: 100, right: 60, child: _glowCircle(130)),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ScaleTransition(scale: _logoScale, child: _buildLogo()),
                const SizedBox(height: 30),
                FadeTransition(
                  opacity: _fadeText,
                  child: Text(
                    "FlashQuiz",
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.2,
                      color: mainTextColor,
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: _fadeText,
                  child: Text(
                    "Sharpen your mind ⚡",
                    style: TextStyle(fontSize: 16, color: subTextColor),
                  ),
                ),
                const SizedBox(height: 50),
                FadeTransition(
                  opacity: _fadeText,
                  child: SizedBox(
                    width: 150,
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                      minHeight: 4,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _glowCircle(double size) {
    final glowColor = widget.isDarkMode
        ? Colors.white.withOpacity(0.1)
        : Colors.white.withOpacity(0.12);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: glowColor,
        boxShadow: [
          BoxShadow(
            color: Colors.white.withOpacity(0.15),
            blurRadius: 25,
            spreadRadius: 15,
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    // ⚡ Match color to dark/light mode
    final gradient = widget.isDarkMode
        ? const RadialGradient(
            colors: [Color(0xFF3A2F5C), Color(0xFF6A57A1)],
            center: Alignment.center,
            radius: 1.0,
          )
        : const RadialGradient(
            colors: [Color(0xFFF5E8FF), Color(0xFFBFA5E6)],
            center: Alignment.center,
            radius: 1.0,
          );

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: gradient,
        boxShadow: [
          BoxShadow(
            color:
                (widget.isDarkMode
                        ? const Color(0xFF6A57A1)
                        : const Color(0xFFcbb7f3))
                    .withOpacity(0.6),
            blurRadius: 25,
            spreadRadius: 6,
          ),
        ],
      ),
      child: const Icon(
        Icons.flash_on_rounded,
        color: Color(0xFFFFFFFF),
        size: 60,
      ),
    );
  }
}
