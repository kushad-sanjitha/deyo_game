import 'package:deyo_mobile/common/widgets/background_wrapper.dart';
import 'package:deyo_mobile/common/widgets/error_dialog.dart';
import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:deyo_mobile/common/widgets/social_button.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/auth/widgets/auth_loading_screen_wrapper.dart';
import 'package:deyo_mobile/providers/auth/auth_user_provider.dart';
import 'package:flutter/material.dart';
import 'package:deyo_mobile/common/widgets/custom_text_field.dart';
import 'package:provider/provider.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? nameError;
  String? emailError;
  String? passwordError;

  Future<void> _showErrorDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ErrorDialog(message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthUserProvider>(context);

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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            SocialButton(
                              type: SocialType.google,
                              onPressed: () async {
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
                          hintText: 'Name',
                          iconAsset: 'assets/icons/Profile.svg',
                          controller: nameController,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Name is required';
                            }
                            return null;
                          },
                        ),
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
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                PrimaryButton(
                    label: "Create Account",
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => const AuthLoadingScreenWrapper(),
                          ),
                        );

                        await authProvider.register(
                          emailController.text.trim(),
                          passwordController.text.trim(),
                          nameController.text.trim(),
                        );
                      }
                    }),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Have an account? '),
                    GestureDetector(
                      onTap: () {
                        globalNavigatorKey.currentState!
                            .pushReplacementNamed('/login');
                      },
                      child: const Text(
                        'Login',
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
    );
  }
}

AppBar appBar() {
  return AppBar(
    title: const Text(
      'Let\'s Get Started',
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
