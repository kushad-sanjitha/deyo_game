import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:deyo_mobile/common/widgets/feedback_popup.dart';
import 'package:deyo_mobile/common/widgets/game_control_action_button.dart';
import 'package:deyo_mobile/common/widgets/game_over_popup.dart';
import 'package:deyo_mobile/common/widgets/handle_answer_action_button.dart';
import 'package:deyo_mobile/common/screens/loading_screen.dart';
import 'package:deyo_mobile/common/widgets/pause_popup.dart';
import 'package:deyo_mobile/common/widgets/tutorial_popup.dart';
import 'package:deyo_mobile/presentation/games/echo_match/providers/single_game_session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class GameContent extends StatefulWidget {
  const GameContent({super.key});

  @override
  State<GameContent> createState() => _GameContentState();
}

class _GameContentState extends State<GameContent> {
  bool _isDialogShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkAndShowPopup();
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  Future<void> _handlePopup(GamePopupType popupType) async {
    switch (popupType) {
      case GamePopupType.pause:
        _showPauseDialog();
        break;
      case GamePopupType.feedbackWrong:
        _showFeedbackWrongDialog();
        break;
      case GamePopupType.feedbackCorrect:
        _showFeedbackCorrectDialog();
        break;
      case GamePopupType.gameOver:
        _showGameOverDialog();
        break;
      case GamePopupType.tutorial:
        _showTutorialPopup();
        break;
      case GamePopupType.levelComplete:
        _showLevelCompleteDialog();
        break;
      case GamePopupType.none:
        throw UnimplementedError();
    }
  }

  void _checkAndShowPopup() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameProvider = Provider.of<SingleGameSessionProvider>(
        context,
        listen: false,
      );
      final popup = gameProvider.activePopup;

      if (!_isDialogShown && popup != null) {
        _isDialogShown = true;

        _handlePopup(popup).whenComplete(() {
          if (mounted) {
            setState(() {
              _isDialogShown = false;
            });
          }
          Provider.of<SingleGameSessionProvider>(
            // ignore: use_build_context_synchronously
            context,
            listen: false,
          ).hidePopup();
        });
      }
    });
  }

  void _showTutorialPopup() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => TutorialPopup(
          onSkip: () async {
            // Navigator.of(context, rootNavigator: true).pop();
            await TutorialPopup.markTutorialSeen();
            Provider.of<SingleGameSessionProvider>(
              // ignore: use_build_context_synchronously
              context,
              listen: false,
              // ignore: use_build_context_synchronously
            ).resumeGame(context);
          },
        ),
      );
    });
  }

  void _showPauseDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => PauseDialog(
          onResume: () =>
              Provider.of<SingleGameSessionProvider>(context, listen: false)
                  .resumeGame(context),
          onRestart: () =>
              Provider.of<SingleGameSessionProvider>(context, listen: false)
                  .restartGame(context),
          onHome: () {
            Navigator.of(context, rootNavigator: true).pop(); // close dialog
            Navigator.of(context, rootNavigator: true).pop(); // go home
          },
        ),
      );
    });
  }

  void _showFeedbackWrongDialog() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FeedbackPopup.show(
        context,
        imagePath: 'assets/images/feedback/wrong_feedback.webp',
        audioPath: 'audio/feedback/wrong.mp3',
      );
    });
  }

  void _showFeedbackCorrectDialog() async {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FeedbackPopup.show(context);
    });
  }

  void _showGameOverDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => GameOverPopup(
          currentScore: Provider.of<SingleGameSessionProvider>(
            context,
            listen: false,
          ).currentScore,
          highScore: Provider.of<SingleGameSessionProvider>(
            context,
            listen: false,
          ).highScore,
          resultType: ResultType.gameOver,
          onAction: () => Provider.of<SingleGameSessionProvider>(
            context,
            listen: false,
          ).restartGame(context),
          onHome: () {
            Navigator.of(
              context,
              rootNavigator: true,
            ).pop(); // close dialog
            Navigator.of(
              context,
              rootNavigator: true,
            ).pop(); // go to home screen
          },
        ),
      );
    });
  }

  void _showLevelCompleteDialog() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => GameOverPopup(
          currentScore:
              Provider.of<SingleGameSessionProvider>(context, listen: false)
                  .currentScore,
          highScore:
              Provider.of<SingleGameSessionProvider>(context, listen: false)
                  .highScore,
          resultType: ResultType.levelComplete,
          onAction: () {
            // First close the level complete popup…
            Navigator.of(context, rootNavigator: true).pop();
            // …then call goToNextLevel (which no longer pops anything)
            Provider.of<SingleGameSessionProvider>(context, listen: false)
                .goToNextLevel();
          },
          onHome: () {
            Navigator.of(context, rootNavigator: true).pop(); // close dialog
            Navigator.of(context, rootNavigator: true)
                .pop(); // go to home screen
          },
        ),
      );
    });
  }

  Widget _buildBackground(SingleGameSessionProvider gameProvider) {
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CachedNetworkImage(
            imageUrl: gameProvider.currentLevel?['backgroundImage'],
            width: double.infinity,
            height: double.infinity,
            memCacheWidth: 800,
            memCacheHeight: 600,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.black12,
              child: const Center(child: CircularProgressIndicator()),
            ),

            errorWidget: (context, url, error) => const Icon(Icons.error),
            // memCacheWidth: 200,  // Resize in memory (for RAM usage)
            // memCacheHeight: 200, // Resize in memory (for RAM usage)
          ),
          Container(color: Colors.black.withOpacity(0.5)),
        ],
      ),
    );
  }

  Widget _buildRightControls(SingleGameSessionProvider gameProvider) {
    // final audioUrl = gameProvider.roundData?['audioUrl'];

    return Positioned(
      top: 20,
      right: 50,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Replay Button with replay_bg and volume icon
          Stack(
            alignment: Alignment.center,
            children: [
              GameControlActionButton(
                icon: const Icon(
                  Icons.volume_up,
                  color: Colors.white,
                ),
                onPressed: () => gameProvider.replayAudio(),
                gradientColors: const [Color(0xffff727b), Color(0xffA60E70)],
                borderColor: Colors.pinkAccent,
              ),
            ],
          ),
          const SizedBox(width: 8),

          // Help Button with controls_bg and help icon
          Stack(
            alignment: Alignment.center,
            children: [
              GameControlActionButton(
                  icon: const Icon(
                    Icons.help_outline_outlined,
                    color: Colors.white,
                  ),
                  onPressed: () =>
                      gameProvider.showPopup(GamePopupType.tutorial)),
            ],
          ),
          const SizedBox(width: 8),

          // Pause Button with controls_bg and pause icon
          Stack(
            alignment: Alignment.center,
            children: [
              GameControlActionButton(
                  icon: const Icon(
                    Icons.pause,
                    color: Colors.white,
                  ),
                  onPressed: () => gameProvider.showPopup(GamePopupType.pause)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScoreBar(SingleGameSessionProvider gameProvider) {
    return Positioned(
      top: 20,
      left: 20,
      child: Row(
        children: [
          buildScoreWidget('assets/icons/score.svg', gameProvider.currentScore),
          const SizedBox(width: 16),
          buildScoreWidget(
            'assets/icons/score.svg',
            gameProvider.highScore,
            trophy: true,
          ),
        ],
      ),
    );
  }

  Widget buildScoreWidget(String iconPath, int score, {bool trophy = false}) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(iconPath, width: 80, height: 30),
        Text(
          '$score',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            shadows: [
              Shadow(blurRadius: 2, color: Colors.black, offset: Offset(1, 1)),
            ],
          ),
        ),
        if (trophy)
          Positioned(
            left: -10,
            child: SvgPicture.asset(
              'assets/icons/trophy.svg',
              width: 30,
              height: 30,
            ),
          ),
      ],
    );
  }

  Widget _buildGameColumn(SingleGameSessionProvider gameProvider) {
    return Column(
      children: [
        const SizedBox(height: 10),
        Stack(
          children: [
            Text(
              'Level ${gameProvider.currentLevelIndex + 1}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Colors.black,
                    offset: Offset(0, 2),
                    blurRadius: 0,
                  ),
                  Shadow(
                    color: Color(0xCC000000),
                    offset: Offset(0, 2),
                    blurRadius: 1,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 0),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 220,
            ), // Limit bar width here
            child: Container(
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double maxWidth = constraints.maxWidth;
                  double progress = gameProvider.currentRound /
                      gameProvider.currentLevel?['totalRounds'];
                  return Stack(
                    children: [
                      // Fill portion from left
                      Container(
                        width: maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: const RadialGradient(
                            center: Alignment(
                              -0.22,
                              -0.39,
                            ), // Approximates 39.01% x, 30.34% y
                            radius: 1.0, // Covers full container
                            colors: [Color(0xFF2DDCFF), Color(0xFF00B7FF)],
                            stops: [0.0, 1.0],
                          ),
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x66000000), // #00000040
                              offset: Offset(0, 0),
                              blurRadius: 4,
                              spreadRadius: 0,
                              // inset: true,
                            ),
                            BoxShadow(
                              color: Color(0x66000000), // #00000040
                              offset: Offset(0, -1),
                              blurRadius: 0,
                              spreadRadius: 0,
                              // inset: true,
                            ),
                          ],
                        ),
                      ),

                      // Centered progress text
                      Center(
                        child: Text(
                          textAlign: TextAlign.start,
                          '${gameProvider.currentRound}/${gameProvider.currentLevel?['totalRounds']}',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        buildLetterGrid(),
      ],
    );
  }

  Widget buildLetterGrid() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    // Fixed tile size based on screen dimensions
    final tileSize = isLandscape ? screenHeight / 6 : screenWidth / 10;

    return Consumer<SingleGameSessionProvider>(
      builder: (context, gameProvider, _) {
        final letters = gameProvider.roundData?['letters'] ?? [];
        final letterCount = letters.length;

        final crossAxisCount = letterCount <= 4
            ? letterCount
            : isLandscape
                ? min<int>(7, (letterCount / 2).ceil())
                : min<int>(4, (letterCount / 2).ceil());

        // Calculate maxWidth based on crossAxisCount and tileSize, add spacing
        final maxWidth = crossAxisCount * tileSize + (crossAxisCount - 1) * 6;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 6,
                mainAxisSpacing: 6,
                childAspectRatio: 1,
              ),
              itemCount: letterCount,
              itemBuilder: (context, index) {
                final letter = letters[index];
                bool highlight = gameProvider.soundPlayed &&
                    letter == gameProvider.highlightedLetter;
                return buildGridTile(letter, highlight, tileSize);
              },
              padding: const EdgeInsets.all(10),
            ),
            // child: GridView.count(
            //   shrinkWrap: true,
            //   crossAxisCount: crossAxisCount,
            //   crossAxisSpacing: 6,
            //   mainAxisSpacing: 6,
            //   childAspectRatio: 1,
            //   physics: const NeverScrollableScrollPhysics(),
            //   padding: const EdgeInsets.all(10),
            //   children: List.generate(letterCount, (index) {
            //     final letter = letters[index];
            //     bool highlight = gameProvider.soundPlayed &&
            //         letter == gameProvider.highlightedLetter;
            //     return buildGridTile(letter, highlight, tileSize);
            //   }),
            // ),
          ),
        );
      },
    );
  }

  Widget buildGridTile(String letter, bool highlight, double tileSize) {
    return SizedBox(
      width: tileSize,
      height: tileSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: tileSize,
            height: tileSize,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: highlight
                    ? [
                        const Color(0xFFFF751C),
                        const Color(0xFFF3D920)
                      ] // selected tile
                    : [
                        const Color(0xFFAB4DEC),
                        const Color(0xFF5E2AAE)
                      ], // normal tile
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(tileSize * 0.2),
              border: Border.all(
                width: 3,
                color: const Color.fromARGB(31, 255, 255, 255),
              ),
              boxShadow: [
                BoxShadow(
                  color: highlight
                      ? const Color.fromARGB(201, 68, 26, 1)
                      : const Color.fromARGB(202, 49, 1, 68),
                  offset: const Offset(0, 5),
                  blurRadius: 0,
                ),
              ],
            ),
          ),

          // Letter
          Text(
            letter,
            style: TextStyle(
              fontSize: tileSize / 2,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontFamily: 'Rubik',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(SingleGameSessionProvider gameProvider) {
    return Positioned(
      bottom: -10,
      left: 0,
      right: 0,
      child: SizedBox(
        height: 100,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SvgPicture.asset(
                'assets/images/button_bg.svg',
                height: 60,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              bottom: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PressableIconButton(
                    iconAsset: 'assets/icons/correct.svg',
                    onPressed: () => gameProvider.handleAnswer(true, context),
                  ),
                  const SizedBox(width: 20),
                  PressableIconButton(
                    iconAsset: 'assets/icons/wrong.svg',
                    onPressed: () => gameProvider.handleAnswer(false, context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimer(SingleGameSessionProvider gameProvider) {
    final int totalTime = gameProvider.currentLevel?['timeLimit'];
    final int remaining = gameProvider.remainingTime;
    final double progress = remaining / totalTime;

    // print('totalTime $totalTime');
    // print('remaining $remaining');
    // print('progress $progress');

    return Positioned(
      bottom: 10,
      right: 50,
      child: SizedBox(
        width: 70,
        height: 70,
        child: Stack(
          alignment: Alignment.center,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, child) {
                return SizedBox(
                  width: 70,
                  height: 70,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color.fromARGB(255, 70, 169, 255),
                    ),
                  ),
                );
              },
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 2),
                Text(
                  '0:${remaining.toString().padLeft(2, '0')}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 2,
                        color: Colors.black,
                        offset: Offset(1, 1),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SingleGameSessionProvider>(
      builder: (context, game, child) {
        if (game.isLoading ||
            game.currentLevel == null ||
            game.roundData == null ||
            game.isLoadingNextLevel) {
          return const LoadingScreen();
        }

        _checkAndShowPopup();

        return Navigator(
          key: _navigatorKey,
          onGenerateRoute: (_) => MaterialPageRoute(
            builder: (context) => WillPopScope(
              onWillPop: () async {
                bool shouldLeave = await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Exit Game"),
                    content: const Text(
                      "Are you sure you want to leave the game?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text("Cancel"),
                      ),
                      TextButton(
                        onPressed: () {
                          SystemChrome.setPreferredOrientations([
                            DeviceOrientation.portraitUp,
                            DeviceOrientation.portraitDown,
                          ]);
                          Navigator.of(context).pop(true);
                        },
                        child: const Text("Yes"),
                      ),
                    ],
                  ),
                );
                return shouldLeave;
              },
              child: Scaffold(
                body: Stack(
                  children: [
                    _buildBackground(game),
                    _buildRightControls(game),
                    _buildScoreBar(game),
                    _buildGameColumn(game),
                    _buildBottomControls(game),
                    _buildTimer(game),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
