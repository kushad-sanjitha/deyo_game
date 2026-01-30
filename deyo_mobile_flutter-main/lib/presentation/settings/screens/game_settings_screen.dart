import 'package:deyo_mobile/common/widgets/secondary_button.dart';
import 'package:deyo_mobile/common/widgets/success_dialog.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/settings/widgets/settings_tile.dart';
import 'package:deyo_mobile/providers/auth/auth_user_provider.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class GameSettingsScreen extends StatelessWidget {
  const GameSettingsScreen({super.key});

  Future<void> _showSuccessDialog(BuildContext context, String message) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => SuccessDialog(message: message),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);

    if (await launchUrl(uri, mode: LaunchMode.inAppWebView)) return;

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return;
    }
    throw 'Could not launch $url';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthUserProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: appBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              // Settings list
              Expanded(
                child: ListView(
                  children: [
                    const SectionHeader(title: 'Account'),
                    SettingsTile(
                      title: 'Profile',
                      onTap: () => globalNavigatorKey.currentState?.pushNamed(
                        '/edit-profile',
                        arguments: {
                          'user': context.read<UserProvider>().user,
                        },
                      ),
                    ),
                    SettingsTile(
                      title: 'Reset Game Progress',
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Reset Game Progress'),
                            content: const Text(
                                'Are you sure you want to reset game progress?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  await context
                                      .read<UserProvider>()
                                      .updateUserProfile({
                                    'currentLevel': null,
                                    'currentScore': 0,
                                    'currentRound': 1,
                                  }, null);
                                  Navigator.of(context).pop();
                                  _showSuccessDialog(
                                    context,
                                    'Game progress reset successfully',
                                  );
                                },
                                child: const Text('Reset',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const SectionHeader(title: 'Support'),
                    SettingsTile(
                      title: 'Terms & Conditions',
                      onTap: () => _launchUrl(
                        'https://wisby.lk/terms-and-condition.html',
                      ),
                    ),
                    SettingsTile(
                      title: 'Privacy Policy',
                      onTap: () => _launchUrl(
                        'https://wisby.lk/privacy-policy.html',
                      ),
                    ),
                    const SizedBox(height: 24),
                    SecondaryButton(
                      label: "SIGN OUT",
                      borderColor: const Color.fromARGB(255, 214, 214, 214),
                      textColor: const Color(0xFF496EFD),
                      icon: Icons.logout,
                      onPressed: () {
                        authProvider.logout().then((_) {
                          globalNavigatorKey.currentState!.pushReplacementNamed(
                            '/login',
                          );
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    const Center(
                      child: Text(
                        'v1.0.0',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

AppBar appBar(BuildContext context) {
  return AppBar(
    title: const Text(
      'Settings',
      style: TextStyle(
        color: Colors.black,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
    backgroundColor: Colors.transparent,
    elevation: 0.0,
    centerTitle: true,
  );
}

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.black54,
          fontFamily: 'Rubik',
        ),
      ),
    );
  }
}
