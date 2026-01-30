import 'dart:async';
import 'package:deyo_mobile/data/repository/auth/auth_repository_impl.dart';
import 'package:deyo_mobile/data/repository/game/game_repository_impl.dart';
import 'package:deyo_mobile/data/repository/user/user_repository_impl.dart';
import 'package:deyo_mobile/data/sources/auth/auth_firebase_service.dart';
import 'package:deyo_mobile/data/sources/game/game_service.dart';
import 'package:deyo_mobile/data/sources/user/user_service.dart';
import 'package:deyo_mobile/domain/usecases/auth/change_password.dart';
import 'package:deyo_mobile/domain/usecases/auth/sigin.dart';
import 'package:deyo_mobile/domain/usecases/auth/signout.dart';
import 'package:deyo_mobile/domain/usecases/auth/signup.dart';
import 'package:deyo_mobile/domain/usecases/game/get_games.dart';
import 'package:deyo_mobile/domain/usecases/user/get_all_users.dart';
import 'package:deyo_mobile/domain/usecases/user/get_user.dart';
import 'package:deyo_mobile/domain/usecases/user/update_user.dart';
import 'package:deyo_mobile/domain/usecases/user/update_user_avatar.dart';
import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/auth/screens/sign_in_screen.dart';
import 'package:deyo_mobile/presentation/auth/screens/sign_up_screen.dart';
import 'package:deyo_mobile/presentation/home/screens/home_screen.dart';
import 'package:deyo_mobile/presentation/onboarding/screens/onboarding_screen.dart';
import 'package:deyo_mobile/presentation/profile/screens/change_password.dart';
import 'package:deyo_mobile/presentation/settings/screens/edit_profile.dart';
import 'package:deyo_mobile/providers/auth/auth_user_provider.dart';
import 'package:deyo_mobile/providers/games/games_provider.dart';
import 'package:deyo_mobile/providers/user/all_users_provider.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:deyo_mobile/spalsh_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:is_first_run/is_first_run.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppRoutes {
  static const home = '/home';
  static const login = '/login';
  static const onboarding = '/onboarding';
  static const signup = '/signup';
  static const editProfile = '/edit-profile';
  static const changePassword = '/change-password';
  static const splash = '/';
}

class DeyoApp extends StatefulWidget {
  const DeyoApp({super.key});

  @override
  State<DeyoApp> createState() => _DeyoAppState();

  static _DeyoAppState of(BuildContext context) =>
      context.findAncestorStateOfType<_DeyoAppState>()!;
}

class _DeyoAppState extends State<DeyoApp> {
  late StreamSubscription<User?> _sub;
  late final AuthService authService;
  late final UserService userService;
  late final GameService gameService;
  late final AuthRepositoryImpl authRepository;
  late final UserRepositoryImpl userRepository;
  late final GameRepositoryImpl gameRepository;
  late final UserRepositoryImpl allUsersRepository;

  @override
  void initState() {
    super.initState();
    authService = AuthService();
    userService = UserService();
    gameService = GameService();
    authRepository = AuthRepositoryImpl(authService);
    userRepository = UserRepositoryImpl(userService);
    gameRepository = GameRepositoryImpl(gameService);
    allUsersRepository = UserRepositoryImpl(userService);

    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      print('Initializing app...');
      // Ensure SharedPreferences is initialized (for IsFirstRun)
      await SharedPreferences.getInstance();

      // Reload Firebase user if needed
      await FirebaseAuth.instance.currentUser?.reload();

      // Listen to auth state changes
      _sub = FirebaseAuth.instance.authStateChanges().listen((user) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          routeUserForAuth(user);
          FlutterNativeSplash
              .remove(); // Remove splash screen once routing is determined
        });
        FlutterNativeSplash.remove();
      });
    } catch (e, stackTrace) {
      debugPrint('Error initializing app: $e\nStack trace: $stackTrace');
      // Navigate to login screen as fallback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        globalNavigatorKey.currentState?.pushReplacementNamed(AppRoutes.login);
        FlutterNativeSplash.remove();
      });
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthUserProvider(
              signIn: SignInWithEmail(authRepository),
              signUp: SignUpWithEmail(authRepository),
              signOut: SignOut(authRepository),
              changePassword: ChangePassword(authRepository)),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(
            getUser: GetUser(userRepository),
            updateUser: UpdateUser(userRepository),
            updateUserAvatar: UpdateUserAvatar(userRepository),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => GamesProvider(
            getGames: GetGames(gameRepository),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => AllUsersProvider(
            getAllUsers: GetAllUsers(allUsersRepository),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'DEYO',
        navigatorKey: globalNavigatorKey,
        debugShowCheckedModeBanner: false,
        onGenerateRoute: getMaterialPageRouteSettings(),
        theme: ThemeData(
          fontFamily: 'Rubik',
          textTheme: const TextTheme(bodyMedium: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }

  Widget _getPageRoutes(BuildContext context, RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.onboarding:
        return const OnboardingScreen();
      case AppRoutes.login:
        return const SignInScreen();
      case AppRoutes.editProfile:
        return const EditProfile();
      case AppRoutes.signup:
        return const SignUpScreen();
      case AppRoutes.home:
        return const HomeScreen();
      case AppRoutes.changePassword:
        return const ChangePasswordScreen();
      default:
        return const SplashScreen();
    }
  }

  MaterialPageRoute Function(RouteSettings settings)
      getMaterialPageRouteSettings() {
    return (RouteSettings settings) {
      return MaterialPageRoute(
        settings: settings,
        builder: (BuildContext context) => _getPageRoutes(context, settings),
      );
    };
  }

  static void routeUserForAuth(User? user) async {
    if (user != null) {
      if (user.displayName != null && user.displayName!.isNotEmpty) {
        bool isFirstRun = await IsFirstRun.isFirstCall();

        if (isFirstRun) {
          globalNavigatorKey.currentState!.pushReplacementNamed('/home');

          await IsFirstRun.reset();
        }
      }
    } else {
        globalNavigatorKey.currentState!.pushReplacementNamed('/onboarding');
    }
  }
}
