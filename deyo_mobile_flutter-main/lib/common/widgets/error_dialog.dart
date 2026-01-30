import 'dart:ui';

import 'package:deyo_mobile/common/widgets/primary_button.dart' show PrimaryButton;
import 'package:flutter/material.dart';

class ErrorDialog extends StatelessWidget {
  final String message;
  final VoidCallback? onDismiss;

  const ErrorDialog({super.key, required this.message, this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: 280,
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0x0D898989),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x17FFFFFF), width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color.fromARGB(20, 255, 255, 255),
                blurRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error,
                color: Colors.red,
                size: 40,
              ),
              const SizedBox(height: 12),
              const Text(
                'ERROR',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  fontFamily: 'Rubik',
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                height: 1,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Color.fromRGBO(255, 255, 255, 0),
                      Color(0xFFFFFFFF),
                      Color.fromRGBO(255, 255, 255, 0),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                  fontFamily: 'Rubik',
                  decoration: TextDecoration.none,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: 120,
                height: 40,
                child: PrimaryButton(
                  label: 'OK',
                  fontSize: 14,
                  onPressed: () {
                    Navigator.of(context).pop();
                    onDismiss?.call();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}