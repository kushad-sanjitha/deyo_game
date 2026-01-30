import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> globalNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Global');
final GlobalKey<NavigatorState> gamesNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Games');
final GlobalKey<NavigatorState> leaderboardNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Ranks');
final GlobalKey<NavigatorState> profileNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Profile');
final GlobalKey<NavigatorState> settingsNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'Settings');

final GlobalKey bottomNavBarKey = GlobalKey(debugLabel: 'btn_app_bar');