import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TutorialPopup extends StatefulWidget {
  final VoidCallback onSkip;

  const TutorialPopup({super.key, required this.onSkip});

  static const String dontShowAgainKey = 'tutorial_shown';

  static Future<bool> shouldShowTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(dontShowAgainKey) ?? false);
  }

  static Future<void> setDontShowAgain(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(dontShowAgainKey, value);
  }

  static Future<void> markTutorialSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(dontShowAgainKey, true);
  }

  @override
  State<TutorialPopup> createState() => _TutorialPopupState();
}

class _TutorialPopupState extends State<TutorialPopup> {
  final PageController _controller = PageController(
    initialPage: 0,
  );

  int _currentPage = 0;
  final bool _dontShowAgain = false;

  final List<Widget> _pages = [
    const _TutorialPage(
      description:
          'First, listen carefully to the sound pronounced by the game.\n\nAfter listening to the sound, focus on the letter highlighted in the box.\n\nThis is the letter you need to match with the pronounced sound.',
      image: 'assets/images/tutorial_1.webp',
    ),
    const _TutorialPage(
      description:
          'Decide if the highlighted letter matches the pronounced sound.\n\nTap \'Correct\' if it matches or \'Incorrect\' if it doesn’t.',
      image: 'assets/images/tutorial_1.webp',
      additionalImage:
          'assets/images/game_switch.webp',
    ),
    const _TutorialPage(
      description:
          'Correct answers move you to the next step, and incorrect answers let you try again!',
      image: '',
    ),
  ];

  void _nextPage() async {
    if (_dontShowAgain) {
      await TutorialPopup.setDontShowAgain(true);
    }

    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onSkip();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return SafeArea(
      child: Center(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Stack(
            children: [
              Container(
                constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
                padding: const EdgeInsets.all(16),
                width: 320,
                decoration: BoxDecoration(
                  color: const Color(0x0D898989),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x17FFFFFF), width: 2),
                  backgroundBlendMode: BlendMode.darken,
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromARGB(20, 255, 255, 255),
                      offset: Offset(0, 2),
                      blurRadius: 4,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'HOW TO PLAY',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontFamily: 'Rubik',
                        decoration: TextDecoration.none,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 1,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Color.fromRGBO(255, 255, 255, 0), // 0%
                            Color(0xFFFFFFFF), // ~46.57%
                            Color.fromRGBO(255, 255, 255, 0), // ~100.31%
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Flexible PageView to prevent overflow
                    Flexible(
                      child: PageView.builder(
                        controller: _controller,
                        onPageChanged:
                            (index) => setState(() => _currentPage = index),
                        itemCount: _pages.length,
                        itemBuilder: (_, i) => _pages[i],
                      ),
                    ),
                    // Page Indicator
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .spaceBetween,
                      children: [
                        const SizedBox(
                          width: 80,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            _pages.length,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 8,
                              ),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    _currentPage == index
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.3),
                              ),
                            ),
                          ),
                        ),

                        // Bottom Button (Right-Aligned)
                        TextButton(
                          onPressed: _nextPage,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                8,
                              ), // Rounded corners
                            ),
                          ),
                          child: Row(
                            mainAxisSize:
                                MainAxisSize
                                    .min, // Ensure the button adjusts to its content
                            children: [
                              Text(
                                _currentPage == _pages.length - 1
                                    ? 'Play' 
                                    : 'Next', 
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(
                                width: 8,
                              ), 
                              Icon(
                                _currentPage == _pages.length - 1
                                    ? Icons
                                        .play_arrow
                                    : Icons
                                        .arrow_forward,
                                color: Colors.white,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      width: 26,
                      height: 26, 
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 1,
                          strokeAlign: BorderSide.strokeAlignOutside,
                        ),
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.close_sharp,
                          color: Colors.white,
                          size: 16,
                        ),
                        onPressed: widget.onSkip,
                        tooltip: 'Close',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ),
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

class _TutorialPage extends StatelessWidget {
  final String description;
  final String image;
  final String? additionalImage;

  const _TutorialPage({
    required this.description,
    required this.image,
    this.additionalImage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.none,
                fontFamily: 'Rubik',
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (image.isNotEmpty) 
          SizedBox(
            width: 120,
            height: 70,
            child: Image.asset(image, fit: BoxFit.contain),
          ),
        if (additionalImage != null) ...[
          const SizedBox(height: 8),
          SizedBox(
            width: 100,
            height: 60,
            child: Image.asset(additionalImage!, fit: BoxFit.contain),
          ),
        ],
      ],
    );
  }
}
