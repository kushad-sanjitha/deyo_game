

import 'package:flutter/material.dart';

class TrapezoidClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(16, 0); // Top left, inset for slant
    path.lineTo(size.width, 0); // Top right
    path.lineTo(size.width - 16, size.height); // Bottom right, inset for slant
    path.lineTo(0, size.height); // Bottom left
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}