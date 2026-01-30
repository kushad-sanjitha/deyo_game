import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class GameHeader extends StatelessWidget {
  final int level;
  final int score;

  const GameHeader({super.key, required this.level, required this.score});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Level $level',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F3F8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              SvgPicture.asset('assets/icons/high-score.svg', width: 16, height: 16),
              const SizedBox(width: 4),
              Text(
                score.toString(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
