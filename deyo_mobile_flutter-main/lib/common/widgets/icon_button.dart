import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RoundedIconButton extends StatelessWidget {
  final IconData? icon;
  final String? svgAsset;
  final Color iconColor;
  final Color backgroundColor;
  final double size;

  const RoundedIconButton({
    super.key,
    this.icon,
    this.svgAsset,
    this.iconColor = const Color(0xFF1779DA),
    this.backgroundColor = const Color.fromARGB(26, 77, 151, 249),
    this.size = 44,
  }) : assert(icon != null || svgAsset != null, 'Either icon or svgAsset must be provided');

  @override
  Widget build(BuildContext context) {
    Widget iconWidget;
    if (svgAsset != null) {
      iconWidget = SvgPicture.asset(
        svgAsset!,
        color: iconColor,
        width: size * 0.5,
        height: size * 0.5,
      );
    } else {
      iconWidget = Icon(
        icon,
        color: iconColor,
        size: size * 0.4,
        weight: 10.0,
      );
    }

    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: size,
          width: size,
          child: Center(child: iconWidget),
        ),
      ),
    );
  }
}