import 'dart:developer';

import 'package:deyo_mobile/common/widgets/background_wrapper.dart';
import 'package:deyo_mobile/common/widgets/error_dialog.dart';
import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:deyo_mobile/common/widgets/social_button.dart';
import 'package:deyo_mobile/common/widgets/success_dialog.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/auth/widgets/auth_loading_screen_wrapper.dart';
import 'package:deyo_mobile/providers/auth/auth_user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:deyo_mobile/common/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  String? emailError;

  String? passwordError;

  Future<void> _showErrorDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ErrorDialog(message: message),
    );
  }

  Future<void> _successDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => SuccessDialog(message: message),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.read<AuthUserProvider>();

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar(),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Social buttons
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SocialButton(
                              type: SocialType.google,
                              onPressed: () async {
                                log("google");
                                try {
                                  await authProvider.signInWithGoogle();

                                  print("login sucess");

                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      fullscreenDialog: true,
                                      builder: (_) =>
                                          const AuthLoadingScreenWrapper(),
                                    ),
                                  );
                                } catch (e) {
                                  _showErrorDialog(
                                      context, authProvider.error.toString());

                                  log("google error ${authProvider.error.toString()}");
                                }
                              },
                            ),
                            // const SizedBox(width: 12),
                            // SocialButton(
                            //   type: SocialType.facebook,
                            //   onPressed: () async {
                            //     try {
                            //       print("facebook");
                            //       await authProvider.signInWithFacebook();

                            //       // FirebaseAuth.instance
                            //       //     .authStateChanges()
                            //       //     .listen((user) {
                            //       //   print(user);
                            //       //   // routeUserForAuth(user);
                            //       //   // FlutterNativeSplash.remove();
                            //       // });
                            //     } catch (e) {
                            //       _showErrorDialog(
                            //           context, authProvider.error.toString());
                            //       print("facebook error ${e.toString()}");
                            //       // Error handling is managed by AuthLoadingScreenWrapper
                            //     }
                            //   },
                            // ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        const Text('Or Continue With'),
                        const SizedBox(height: 24),

                        CustomTextField(
                          hintText: 'Email',
                          iconAsset: 'assets/icons/Message.svg',
                          controller: emailController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Email is required';
                            }
                            if (!value.contains('@')) {
                              return 'Enter a valid email';
                            }
                            return null;
                          },
                        ),
                        CustomTextField(
                          hintText: 'Password',
                          iconAsset: 'assets/icons/Lock.svg',
                          controller: passwordController,
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Password is required';
                            }
                            if (value.length < 6) {
                              return 'Min 6 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () async {
                              final email =
                                  await showForgotPasswordDialog(context);
                              await authProvider
                                  .sendPasswordResetEmail(email ?? '');
                              if (email != null && email.isNotEmpty) {
                                log("Password reset email sent to: $email");
                                if (authProvider.error == null) {
                                  _successDialog(context,
                                      'Password reset email sent. Please check your inbox.');
                                }
                              } else {
                                log("No email provided for password reset.");
                              }
                            },
                            child: const Text(
                              'Forget Password',
                              style: TextStyle(
                                  color: Colors.blue,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Sign In Button
                PrimaryButton(
                  label: "Sign In",
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          fullscreenDialog: true,
                          builder: (_) => const AuthLoadingScreenWrapper(),
                        ),
                      );

                      await authProvider.login(
                        emailController.text.trim(),
                        passwordController.text.trim(),
                      );
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Bottom Text
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Don’t have an account? '),
                    GestureDetector(
                      onTap: () {
                        globalNavigatorKey.currentState!.pushReplacementNamed(
                          '/signup',
                        );
                      },
                      child: const Text(
                        'Create',
                        style: TextStyle(
                          color: Color(0xFF496EFD),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                // const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
      // ),
    );
  }
}

AppBar appBar() {
  return AppBar(
    title: const Text(
      'Welcome Back',
      style: TextStyle(
        color: Colors.black,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
    backgroundColor: Colors.transparent,
    elevation: 0.0,
    centerTitle: true,
    automaticallyImplyLeading: false,
    // leading: GestureDetector(
  );
}

Future<String?> showForgotPasswordDialog(BuildContext context) async {
  final TextEditingController emailController = TextEditingController();
  String? email;

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text(
          'Reset Password',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your email address to receive a password reset link.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                hintText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF496EFD),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              email = emailController.text.trim();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Send',
              style: TextStyle(
                color: Color(0xFF496EFD),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      );
    },
  );

  return email;
}
