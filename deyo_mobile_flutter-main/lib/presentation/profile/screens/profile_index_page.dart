import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/profile/screens/user_profile.dart';
import 'package:flutter/material.dart';

class ProfileIndexPage extends StatefulWidget {
  static const index = 1;
  const ProfileIndexPage({super.key});

  @override
  State<ProfileIndexPage> createState() => _ProfileIndexPageState();
}

class _ProfileIndexPageState extends State<ProfileIndexPage> {
  final UserProfile _profileHomePage = const UserProfile();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: profileNavigatorKey,
      onGenerateRoute: (RouteSettings settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (BuildContext context) {
            if (settings.name == '/') {
              return _profileHomePage;
            }
            return _profileHomePage;
          },
        );
      },
    );
  }
}