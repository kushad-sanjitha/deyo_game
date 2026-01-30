import 'package:deyo_mobile/common/widgets/bottom_bar.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/games/echo_match/screens/game_index_page.dart';
import 'package:deyo_mobile/presentation/home/widgets/animated_indexed_stack.dart';
import 'package:deyo_mobile/presentation/home/widgets/init_avatar.dart';
import 'package:deyo_mobile/presentation/leaderboard/screens/leaderboard_index_page.dart';
import 'package:deyo_mobile/presentation/profile/screens/profile_index_page.dart';
import 'package:deyo_mobile/presentation/settings/screens/settings_index_page.dart';
import 'package:deyo_mobile/providers/games/games_provider.dart';
import 'package:deyo_mobile/providers/user/all_users_provider.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final _pages = [
    const GameIndexPage(),
    const LeaderboardIndexPage(),
    const ProfileIndexPage(),
    const SettingsIndexPage(),
  ];

  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    gamesNavigatorKey,
    leaderboardNavigatorKey,
    profileNavigatorKey,
    settingsNavigatorKey,
  ];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      initUserAvatar(context);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      final gamesProvider = context.read<GamesProvider>();
      final allUsersProvider = context.read<AllUsersProvider>();

      await userProvider.fetchUser();
      await gamesProvider.fetchGames();
      await allUsersProvider.fetchAllUsers();
    });
  }

  Future<bool> _systemBackButtonPressed() async {
    // ignore: prefer_typing_uninitialized_variables
    late var currentState;

    if (_navigatorKeys.length > _selectedIndex) {
      currentState = _navigatorKeys[_selectedIndex];
    }
    if (currentState != null && currentState.canPop()) {
      currentState.pop(_navigatorKeys[_selectedIndex].currentContext!);
    } else {
      SystemChannels.platform.invokeMethod<void>('SystemNavigator.pop');
    }
    return Future.value(true);
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _systemBackButtonPressed,
      child: Scaffold(
          backgroundColor: Colors.white,
          bottomNavigationBar: BottomBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              if (index == _selectedIndex) {
                var currentState = _navigatorKeys[index].currentState;
                if (currentState != null) {
                  _navigatorKeys[index].currentState?.popUntil(
                        ModalRoute.withName('/'),
                      );
                }
              }
              setState(() {
                _selectedIndex = index;
              });
            },
          ),
          body: AnimatedIndexedStack(index: _selectedIndex, children: _pages)),
    );
  }
}
