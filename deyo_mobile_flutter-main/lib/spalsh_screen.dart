import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _spinnerController;
  late AnimationController _rippleController;

  late Animation<double> _scaleAnimation;

  bool _isFilling = false;
  final spinnerColor = const Color(0xFF1EBCFF);
  final double spinnerSize = 24.0;

  @override
  void initState() {
    super.initState();

    _spinnerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 100.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOutCubic),
    );

    Future.delayed(const Duration(seconds: 3), () async {
      final user = FirebaseAuth.instance.currentUser;

      print('Current user: $user');

      //if (!mounted) return;
      setState(() {
        _isFilling = true;
      });
      _spinnerController.stop();
      _rippleController.forward();
      await Future.delayed(const Duration(seconds: 2)); // Keep ripple animation
      if (!mounted) return;
      Navigator.pushReplacementNamed(
        context,
        user != null ? '/home' : '/onboarding',
      );
    });
  }

  @override
  void dispose() {
    _spinnerController.dispose();
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final spinnerY = screenSize.height - 48 - spinnerSize / 2;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background_frame.webp',
              fit: BoxFit.cover,
            ),
          ),
          Align(
            alignment: const Alignment(0, -0.3),
            child: Image.asset('assets/images/deyo_logo.webp', width: 230),
          ),
          if (_isFilling)
            AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (_, __) {
                double size = _scaleAnimation.value * spinnerSize;

                return Positioned(
                  left: screenSize.width / 2 - size / 2,
                  top: spinnerY - size / 2,
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      color: spinnerColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                );
              },
            ),
          if (!_isFilling)
            Positioned(
              bottom: 88,
              left: 0,
              right: 0,
              child: Center(
                child: RotationTransition(
                  turns: _spinnerController,
                  child: CircularProgressIndicator(
                    color: spinnerColor,
                    strokeWidth: 5,
                  ),
                ),
              ),
            ),
          if (!_isFilling)
            Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Image.asset('assets/images/powered.png', height: 23))
        ],
      ),
    );
  }
}
