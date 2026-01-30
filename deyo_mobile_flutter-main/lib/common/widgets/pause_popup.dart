import 'dart:ui';

import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:flutter/material.dart';

class PauseDialog extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onHome;

  const PauseDialog({
    super.key,
    required this.onResume,
    required this.onRestart,
    required this.onHome,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: 280,
          padding: const EdgeInsets.only(top: 20, bottom: 30, left: 16, right: 16),
          decoration: BoxDecoration(
            color: const Color(0x0D898989),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x17FFFFFF), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(20, 255, 255, 255),
                blurRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'GAME PAUSED',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  decoration: TextDecoration.none,
                  fontFamily: 'Rubik',
                ),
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
              const SizedBox(height: 18),
              SizedBox(
                width: 180,
                height: 40,
                child: PrimaryButton(label: 'Resume', onPressed: onResume, icon: Icons.play_arrow_rounded),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: 180,
                height: 40,
                child: PrimaryButton(label: 'Restart', onPressed: onRestart, icon: Icons.restart_alt_rounded),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: 180,
                height: 40,
                child: PrimaryButton(label: 'Home', onPressed: onHome, icon: Icons.home_filled),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

