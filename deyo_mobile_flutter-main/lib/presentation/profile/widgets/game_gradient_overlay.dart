import 'package:flutter/material.dart';

class GameGradientOverlay extends StatelessWidget {
  const GameGradientOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white,
            Color.fromARGB(255, 255, 255, 255),
            Color.fromARGB(255, 255, 255, 255),
            Color.fromARGB(0, 255, 255, 255),
          ],
        ),
      ),
    );
  }
}
