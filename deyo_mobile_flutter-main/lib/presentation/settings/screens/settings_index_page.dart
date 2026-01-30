import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/settings/screens/edit_profile.dart';
import 'package:deyo_mobile/presentation/settings/screens/game_settings_screen.dart';
import 'package:flutter/material.dart';

class SettingsIndexPage extends StatefulWidget {
  static const index = 1;
  const SettingsIndexPage({super.key});

  @override
  State<SettingsIndexPage> createState() => _SettingsIndexPageState();
}

class _SettingsIndexPageState extends State<SettingsIndexPage> {
  final GameSettingsScreen _settingsHomePage = const GameSettingsScreen();
  final EditProfile _editProfilePage = const EditProfile();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: settingsNavigatorKey,
      onGenerateRoute: (RouteSettings settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (BuildContext context) {
            if (settings.name == '/') {
              return _settingsHomePage;
            } else if (settings.name == '/edit_profile') {
              return _editProfilePage;
            }
            return _settingsHomePage;
          },
        );
      },
    );
  }
}