import 'package:flutter/material.dart';

class SecondaryButton extends StatelessWidget {
  final String label;
  final Color borderColor;
  final Color textColor;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? backgroundColor;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.borderColor,
    required this.textColor,
    required this.onPressed,
    this.backgroundColor,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        key: key,
        margin: const EdgeInsets.symmetric(vertical: 0),
        height: 46,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor),
          color: backgroundColor ?? Colors.white,
          boxShadow: [
            BoxShadow(
              color: borderColor.withOpacity(0.38),
              offset: const Offset(0, 15.65),
              blurRadius: 25.43,
            ),
            BoxShadow(
              color: borderColor,
              offset: const Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) Icon(icon, color: textColor, size: 20),
                  if (icon != null) const SizedBox(width: 8),
                  Text(
                    label,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
