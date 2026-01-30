import 'package:flutter/material.dart';

class GameProgressBar extends StatelessWidget {
  final int current;
  final int total;

  const GameProgressBar({
    super.key,
    required this.current,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        double maxWidth = 250;
        double progress = current / total;

        return SizedBox(
          width: maxWidth,
          height: 20,
          child: Stack(
            children: [
              Container(
                width: maxWidth,
                height: 20,
                decoration: BoxDecoration(
                  // color: const Color.fromARGB(185, 224, 224, 224),
                  border: Border.all(
                    color: const Color.fromARGB(255, 224, 224, 224),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Container(
                width: maxWidth * progress,
                height: 18,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.22, -0.39),
                    radius: 5.0,
                    colors: [
                      const Color(0xFF1981FF).withOpacity(0.6),
                      const Color(0xFF003DB8).withOpacity(0.6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              Center(
                child: Text(
                  '$current / $total',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.start,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
