import 'package:deyo_mobile/presentation/profile/widgets/current_games.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';
import 'package:provider/provider.dart';

class UserProfile extends StatelessWidget {
  const UserProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: appBar(context),
      body: Consumer<UserProvider>(
        builder: (context, userProvider, _) {
          final user = userProvider.user;

          return SingleChildScrollView(
            child: Column(
              // crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      height: 220,
                      margin:
                          const EdgeInsets.only(left: 20, top: 0, right: 20),
                      width: MediaQuery.of(context).size.width,
                      // padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                          color: Color(0xFFDDF4FF),
                          borderRadius: BorderRadius.all(Radius.circular(24))),
                    ),
                    Positioned(
                      bottom: -30,
                      left: 0,
                      right: 0,
                      child: FluttermojiCircleAvatar(
                        backgroundColor: Colors.transparent,
                        radius: 130,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // User Name
                Center(
                  child: Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
                const SizedBox(height: 4),

                // User Email
                Center(
                  child: Text(
                    user.email,
                    style: const TextStyle(fontSize: 16, color: Colors.black54),
                  ),
                ),
                const SizedBox(height: 30),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Current Games',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: CurrentGames(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

AppBar appBar(BuildContext context) {
  return AppBar(
    title: const Text(
      'My Profile',
      style: TextStyle(
        color: Colors.black,
        fontSize: 22,
        fontWeight: FontWeight.bold,
      ),
    ),
    backgroundColor: Colors.transparent,
    elevation: 0.0,
    centerTitle: true,
    // actions: [
    //   Padding(
    //     padding: const EdgeInsets.only(right: 15),
    //     child: GestureDetector(
    //       // onTap: () => showAvatarCustomizerSheet(context),
    //       onTap: () => globalNavigatorKey.currentState?.pushNamed('/edit-profile',
    //         arguments: {
    //           'user': context.read<UserProvider>().user,
    //         },
    //       ),
    //       child: const RoundedIconButton(svgAsset: 'assets/icons/Edit.svg'),
    //     ),
    //   ),
    // ],
  );
}
