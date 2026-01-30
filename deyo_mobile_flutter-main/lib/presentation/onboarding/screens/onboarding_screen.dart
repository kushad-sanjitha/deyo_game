import 'dart:developer';

import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:deyo_mobile/common/widgets/secondary_button.dart';
import 'package:deyo_mobile/deyo_app.dart';
import 'package:flutter/material.dart';
import '../data/onboarding_data.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  void _onNext() {
    if (_currentIndex < onboardingData.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pushNamed(context, '/signin');
    }
  }

  void _onSkip() {
    _pageController.jumpToPage(onboardingData.length - 1);
  }

  @override
  Widget build(BuildContext context) {

    final isLast = _currentIndex == onboardingData.length - 1;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Image.asset('assets/images/background_frame.webp', fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: onboardingData.length,
                    onPageChanged: (index) =>
                        setState(() => _currentIndex = index),
                    itemBuilder: (context, index) {
                      final item = onboardingData[index];
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(item.imagePath, width: 300),
                          const SizedBox(height: 40),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24.0,
                            ),
                            child: Text(
                              item.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4B4B4B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32.0,
                            ),
                            child: Text(
                              item.subtitle,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.black54,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                if (!isLast) ...[
                  const SizedBox(height: 24),
                  // Next button
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF496EFD), Color(0xFF61C3EA)],
                        transform: GradientRotation(134.68 * 3.1416 / 180),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x21000000),
                          offset: Offset(0, 5.87),
                          blurRadius: 4.89,
                        ),
                        BoxShadow(
                          color: Color(0xFF496EFD),
                          offset: Offset(0, 2),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      color: Colors.white,
                      onPressed: _onNext,
                    ),
                  ),
                  const SizedBox(height: 24),

                  TextButton(
                    onPressed: _onSkip,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ] else ...[
                  // Final screen buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        PrimaryButton(
                          label: "get started",
                          onPressed: () {
                            Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.signup);
                            // globalNavigatorKey.currentState!
                            //     .pushReplacementNamed('/signup');
                          },
                        ),
                        const SizedBox(height: 12),
                        SecondaryButton(
                          label: "I ALREADY HAVE AN ACCOUNT",
                          borderColor: const Color.fromARGB(255, 214, 214, 214),
                          textColor: const Color(0xFF496EFD),
                          onPressed: () {
                            log("I ALREADY HAVE AN ACCOUNT");
                            Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.login);
                            // globalNavigatorKey.currentState!
                            //     .pushReplacementNamed('/login');
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
