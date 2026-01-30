import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class PressableIconButton extends StatefulWidget {
  final String iconAsset;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final double iconSize;
  final Color backgroundColor;
  final Color shadowColor;

  const PressableIconButton({
    super.key,
    required this.iconAsset,
    required this.onPressed,
    this.width = 64,
    this.height = 60,
    this.iconSize = 28,
    this.backgroundColor = const Color(0xFF01B1F8),
    this.shadowColor = const Color.fromARGB(255, 0, 58, 192),
  });

  @override
  State<PressableIconButton> createState() => _PressableIconButtonState();
}

class _PressableIconButtonState extends State<PressableIconButton> {
  static const double _shadowHeight = 8.0;
  double _position = _shadowHeight;

  @override
  Widget build(BuildContext context) {
    final double topLayerHeight = widget.height - _shadowHeight;

    return GestureDetector(
      onTapDown: (_) => setState(() => _position = 0),
      onTapUp: (_) {
        setState(() => _position = _shadowHeight);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _position = _shadowHeight),
      child: SizedBox(
        height: widget.height,
        width: widget.width,
        child: Stack(
          children: [
            // Bottom shadow layer
            Positioned(
              bottom: 0,
              child: Container(
                height: topLayerHeight,
                width: widget.width,
                decoration: BoxDecoration(
                  color: widget.shadowColor,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            // Top (main button) layer
            AnimatedPositioned(
              duration: const Duration(milliseconds: 70),
              curve: Curves.easeInOut,
              bottom: _position,
              child: Container(
                height: topLayerHeight,
                width: widget.width,
                decoration: BoxDecoration(
                  color: widget.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      width: 2,
                      color: const Color.fromARGB(31, 255, 255, 255),
                    ),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF01B1F8), Color(0xFF013FE6)],
                  ),
                ),
                child: Center(
                  child: svgWithShadow(
                    assetName: widget.iconAsset,
                    width: widget.iconSize,
                    height: widget.iconSize,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget svgWithShadow({
  required String assetName,
  double width = 40,
  double height = 40,
  Color color = Colors.white,
  double blurRadius = 5,
  Offset offset = const Offset(1, 2),
}) {
  return Stack(
    children: [
      Positioned(
        left: offset.dx,
        top: offset.dy,
        child: SvgPicture.asset(
          assetName,
          width: width,
          height: height,
          color: Colors.black.withOpacity(0.5),
        ),
      ),
      SvgPicture.asset(
        assetName,
        width: width,
        height: height,
        color: color,
      ),
    ],
  );
}
