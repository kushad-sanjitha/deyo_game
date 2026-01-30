import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum SocialType { google, facebook }

class SocialButton extends StatelessWidget {
  final SocialType type;
  final VoidCallback onPressed;

  const SocialButton({super.key, required this.type, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isGoogle = type == SocialType.google;

    final backgroundColor =
        isGoogle ? const Color(0xFFEBEBEB) : const Color(0xFF1877F2);
    final textColor = isGoogle ? Colors.black : Colors.white;
    final iconAsset =
        isGoogle ? 'assets/icons/google.svg' : 'assets/icons/facebook.svg';

    final boxShadows =
        isGoogle
            ? const [
              BoxShadow(
                color: Color(0xFFB4B4B4), // #B4B4B4
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ]
            : const [
              BoxShadow(
                color: Color(0xFF115CBC), // #115CBC
                offset: Offset(0, 4),
                blurRadius: 0,
              ),
            ];

    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: boxShadows,
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          icon: SvgPicture.asset(iconAsset, height: 30, width: 30),
          label: Text(
            isGoogle ? "Google" : "Facebook",
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }
}
