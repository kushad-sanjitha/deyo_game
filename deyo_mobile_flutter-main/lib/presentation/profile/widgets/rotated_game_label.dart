import 'package:deyo_mobile/presentation/profile/widgets/trapezoid_clipper.dart';
import 'package:flutter/material.dart';

class RotatedGameLabel extends StatelessWidget {
  final String name;

  const RotatedGameLabel({super.key, required this.name});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.04,
      child: ClipPath(
        clipper: TrapezoidClipper(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
          color: Colors.black,
          child: Text(
            name.toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
