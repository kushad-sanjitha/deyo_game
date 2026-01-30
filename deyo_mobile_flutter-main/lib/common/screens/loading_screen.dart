import 'package:flutter/material.dart';

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Lottie animation
                SizedBox(
                  width: 100,
                  height: 100,
                  child: Image.asset(
                    'assets/images/bird-2.webp',
                  ),
                ),
                const SizedBox(height: 30),

                const SizedBox(
                  width: 220, 
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Color.fromARGB(255, 70, 169, 255),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}