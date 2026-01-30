import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final String? iconAsset;
  final String? color;
  final bool obscureText;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.iconAsset,
    this.color,
    this.obscureText = false,
    required this.controller,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      final fieldKey = GlobalKey<FormFieldState<String>>();
      bool showPassword = obscureText; // Track password visibility

      return FormField<String>(
        key: fieldKey,
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        builder: (field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: color == null
                      ? Colors.white
                      : Color(int.parse(color!)),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: field.hasError
                          ? Colors.red
                          : const Color(0xFF61C3EA),
                      offset: const Offset(0, 1.2),
                      blurRadius: 0,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      if (iconAsset != null)
                        SvgPicture.asset(
                          iconAsset!,
                          height: 23,
                          width: 23,
                          colorFilter: const ColorFilter.mode(
                            Colors.grey,
                            BlendMode.srcIn,
                          ),
                        ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: controller,
                          obscureText: showPassword, // Use the state variable
                          onChanged: (value) {
                            field.didChange(value);
                          },
                          autovalidateMode:
                              AutovalidateMode.onUserInteraction,
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 16,
                          ),
                          decoration: InputDecoration(
                            hintText: hintText,
                            hintStyle: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 16,
                              color: Colors.grey,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      // Add visibility toggle button for password fields
                      if (obscureText)
                        IconButton(
                          icon: Icon(
                            showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            showPassword = !showPassword;
                            field.setState(() {}); // Trigger rebuild
                          },
                        ),
                    ],
                  ),
                ),
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 4),
                  child: Text(
                    field.errorText ?? '',
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
            ],
          );
        },
      );
    });
  }
}