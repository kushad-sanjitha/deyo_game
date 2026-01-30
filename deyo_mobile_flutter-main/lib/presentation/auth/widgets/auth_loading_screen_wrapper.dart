import 'package:deyo_mobile/common/screens/login_loading_screen.dart';
import 'package:deyo_mobile/common/widgets/error_dialog.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/providers/auth/auth_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthLoadingScreenWrapper extends StatelessWidget {
  const AuthLoadingScreenWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthUserProvider>(
      builder: (context, authProvider, _) {
        if (!authProvider.isLoading) {
          Future.microtask(() {
            // ignore: use_build_context_synchronously
            Navigator.of(context).pop(); // Close loading screen

            if (authProvider.currentUser != null) {
              globalNavigatorKey.currentState!.pushReplacementNamed('/home');
            } else {
              showDialog(
                context: context,
                barrierDismissible: true,
                builder: (context) =>
                    ErrorDialog(message: authProvider.error ?? 'Login failed'),
              );
            }
          });
        }

        return const LoginLoadingScreen();
      },
    );
  }
}
