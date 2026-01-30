import 'package:deyo_mobile/presentation/games/echo_match/screens/game_screen.dart';
import 'package:deyo_mobile/presentation/home/widgets/game_card.dart';
import 'package:deyo_mobile/presentation/home/widgets/user_profile_header.dart';
import 'package:deyo_mobile/providers/games/games_provider.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

class GameIndexPage extends StatefulWidget {
  const GameIndexPage({super.key});

  @override
  State<GameIndexPage> createState() => _GameIndexPageState();
}

class _GameIndexPageState extends State<GameIndexPage> {
  @override
  Widget build(BuildContext context) {
    //final user = context.read<UserProvider>().user;
    print('GameIndexPage: Building scaffold');
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: Stack(
        children: [
          const Positioned.fill(child: _HeaderBackground()),
          Consumer<UserProvider>(builder: (context, userProvider, _) {
            final user = userProvider.user;
            return Column(
              children: [
                userProvider.isUserLoading
                    ? Shimmer.fromColors(
                        baseColor: Colors.grey.shade200,
                        highlightColor: Colors.grey.shade100,
                        period: const Duration(milliseconds: 1500),
                        child: Container(
                          height: 100,
                          color: Colors.grey.shade200,
                        ),
                      )
                    : UserProfileHeader(
                        name: user.name,
                        profilePicture: user.profilePicture,
                      ),
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: const _GamesList(),
                  ),
                ),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _HeaderBackground extends StatelessWidget {
  const _HeaderBackground();

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/header-bg.webp',
      fit: BoxFit.contain,
      alignment: Alignment.topCenter,
    );
  }
}

class _GamesList extends StatelessWidget {
  const _GamesList();

  @override
  Widget build(BuildContext context) {
    return Consumer<GamesProvider>(
      builder: (context, gameProvider, _) {
        final games = gameProvider.games;

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: games.isEmpty
              ? ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: 1,
                  itemBuilder: (context, index) => Shimmer.fromColors(
                    baseColor: Colors.grey.shade200,
                    highlightColor: Colors.grey.shade100,
                    period: const Duration(milliseconds: 1500),
                    child: Container(
                      height: 220,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: games.length,
                  itemBuilder: (context, index) {
                    final game = games[index];
                    return GameCard(
                      title: game.name,
                      imageUrl: game.banner,
                      onPlay: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GameScreen(game: game.toMap()),
                          ),
                        );
                      },
                    );
                  },
                ),
        );
      },
    );
  }
}
