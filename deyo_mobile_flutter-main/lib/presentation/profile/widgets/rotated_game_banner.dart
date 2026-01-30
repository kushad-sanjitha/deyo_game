import 'package:flutter/material.dart';

class RotatedGameBanner extends StatelessWidget {
  final String imageUrl;

  const RotatedGameBanner({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.06,
      child: Image.network(
        imageUrl,
        width: 170,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.none,
      ),
    );
  }
}
