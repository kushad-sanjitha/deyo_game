import 'dart:async';
import 'dart:math';

import 'package:deyo_mobile/presentation/games/echo_match/components/audio_controller.dart';
import 'package:deyo_mobile/presentation/games/echo_match/components/popup_manager.dart';
import 'package:deyo_mobile/presentation/games/echo_match/components/scoring_system.dart';
import 'package:deyo_mobile/presentation/games/echo_match/components/timer_controller.dart';
import 'package:deyo_mobile/presentation/games/echo_match/services/game_service.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum GamePopupType {
  none,
  tutorial,
  pause,
  feedbackWrong,
  feedbackCorrect,
  gameOver,
  levelComplete
}

class SingleGameSessionProvider extends ChangeNotifier {
  final UserProvider userProvider;
  final GameTimerController _timerController;
  final GameAudioController _audioController;
  final GamePopupManager _popupManager;

  List<Map<String, dynamic>> levels = [];
  Map<String, dynamic>? currentLevel;
  Map<String, dynamic>? roundData;

  int currentLevelIndex = 0;
  int currentRound = 1;
  int currentScore = 0;
  int highScore = 0;
  int remainingTime = 0;
  int currentLevelName = 1;

  bool isPaused = false;
  bool isPlaying = false;
  bool isAnswering = false;
  bool soundPlayed = false;
  bool isLoadingNextLevel = false;
  bool isDisposed = false;

  String? highlightedLetter;
  double _loadingProgress = 0.0;
  bool isLoading = false;

  List<bool> _roundMatchPlan = [];
  int _matchCount = 0;
  int _nonMatchCount = 0;

  int currentAttempt = 1;     // starts at 1 each round
  int currentStreak = 0;      // resets when wrong
  Stopwatch? roundTimer;      // measure time per round


  SingleGameSessionProvider({
    required this.userProvider,
  })  : _timerController = GameTimerController(),
        _audioController = GameAudioController(),
        _popupManager = GamePopupManager();

  double get loadingProgress => _loadingProgress;
  GamePopupType? get activePopup => _popupManager.activePopup;

  // --- Initialization ---
  Future<void> initData(Map<String, dynamic> game) async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    isLoading = true;
    notifyListeners();

    try {
      levels = List<Map<String, dynamic>>.from(game['levels'] ?? []);
      if (levels.isNotEmpty) {
        _initUserGameProgress();
        final audioUrl = levels[0]['audioUrl'];
        if (audioUrl != null && audioUrl is String && audioUrl.isNotEmpty) {
          await _audioController.preloadAudio(audioUrl);
        }
      }
    } catch (e) {
      debugPrint('Error loading game data: $e');
    }

    isLoading = false;
    startGame();
  }

  void _initUserGameProgress() {
    final userCurrentLevel = userProvider.user.currentLevel;

    final currentGameId = userCurrentLevel['game'];
    if (currentGameId == null) {
      final firstLevel = levels.firstWhere(
        (l) => l['level'] == 1,
        orElse: () => levels.isNotEmpty ? levels[0] : {},
      );
      currentLevelIndex = levels.indexOf(firstLevel);
      currentLevel = firstLevel['config'];
      currentLevelName = firstLevel['level'] ?? 1;
      currentRound = 1;
      currentScore = 0;
      highScore = 0;
      remainingTime = currentLevel?['timeLimit'] ?? 0;
      return;
    }

    // Otherwise, use the user's current level info
    currentLevelIndex = levels.indexWhere(
      (l) => l['_id'] == userCurrentLevel['_id'],
    );
    if (currentLevelIndex == -1) currentLevelIndex = 0;

    currentLevel = userCurrentLevel['config'];
    currentLevelName = userCurrentLevel['level'];
    currentRound = userProvider.user.currentRound;
    currentScore = userProvider.user.currentScore;
    highScore = userProvider.user.totalScore;
    remainingTime = currentLevel?['timeLimit'];

    _initializeRoundMatchPlan();
  }

  void _initializeRoundMatchPlan() {
    final totalRounds = currentLevel?['totalRounds'] ?? 1;
    final matchRounds = (totalRounds / 2).floor();
    _matchCount = 0;
    _nonMatchCount = 0;
    _roundMatchPlan = List<bool>.generate(totalRounds, (index) {
      if (index < matchRounds) return true;
      return false;
    });
    _roundMatchPlan.shuffle(Random());
  }

  void setLoadingProgress(double value) {
    _loadingProgress = value.clamp(0.0, 1.0);
    notifyListeners();
  }

  // --- Game Lifecycle ---
  Future<void> startGame() async {
    isPlaying = true;
    soundPlayed = false;
    await loadRoundData();
    _startTimer();
  }

  Future<void> pauseGame() async {
    if (!isPaused) {
      isPaused = true;
      _timerController.stop();
      _audioController.pause();
      await updateUserProfile();
      notifyListeners();
    }
  }

  void resumeGame(BuildContext context) {
    if (isPaused) {
      isPaused = false;
      _startTimer();
      _audioController.resume();
      Navigator.of(context, rootNavigator: true).maybePop();
      notifyListeners();
    }
  }

  Future<void> restartGame(BuildContext context) async {
    Navigator.of(context, rootNavigator: true).maybePop();
    _timerController.stop();

    currentScore = 0;
    currentRound = 1;
    remainingTime = currentLevel?['timeLimit'] ?? 0;
    isPaused = false;
    soundPlayed = false;
    _initializeRoundMatchPlan();
    updateUserProfile();
    await loadRoundData();
    _startTimer();
  }

  // --- Timer Control ---
  // void _startTimer() {
  //   print('remainingTime111 $remainingTime');
  //   _timerController.start(
  //     duration: remainingTime,
  //     onTick: (timeLeft) {
  //        print('timeLeft $timeLeft');
  //       remainingTime = timeLeft;
  //       notifyListeners();
  //     },
  //     onComplete: () {
  //       pauseGame();
  //       showPopup(GamePopupType.gameOver);
  //     },
  //   );
  // }

  void _startTimer() {
    _timerController.start(
      duration: remainingTime,
      onTick: (timeLeft) {
        if (isDisposed) return;
        remainingTime = timeLeft;
        notifyListeners();
      },
      onComplete: () {
        if (isDisposed || isPaused || _popupManager.activePopup != null) return;
        pauseGame();
        showPopup(GamePopupType.gameOver);
      },
    );
  }

  // --- Round & Audio ---
  Future<void> loadRoundData() async {
    try {
      final levelId = levels[currentLevelIndex]['_id'];
      roundData = await GameService().fetchRoundData(levelId, currentRound);
      //final letters = roundData?['letters'] ?? [];
      final letters = List<String>.from(roundData?['letters'] ?? []);
      final correctLetter = roundData?['sound']?.toString();

      // if (letters.isNotEmpty) {
      //   highlightedLetter = letters[Random().nextInt(letters.length)];
      // }

      if (letters.isNotEmpty && correctLetter != null) {
        final shouldMatch = currentRound <= _roundMatchPlan.length
            ? _roundMatchPlan[currentRound - 1]
            : false;

        if (shouldMatch &&
            _matchCount < (currentLevel?['totalRounds'] / 2).floor()) {
          highlightedLetter = correctLetter;
          _matchCount++;
        } else if (_nonMatchCount <
            (currentLevel?['totalRounds'] -
                (currentLevel?['totalRounds'] / 2).floor())) {
          final nonCorrectLetters =
              letters.where((letter) => letter != correctLetter).toList();
          if (nonCorrectLetters.isNotEmpty) {
            highlightedLetter =
                nonCorrectLetters[Random().nextInt(nonCorrectLetters.length)];
            _nonMatchCount++;
          } else {
            highlightedLetter = letters[Random().nextInt(letters.length)];
          }
        } else {
          highlightedLetter = letters[Random().nextInt(letters.length)];
        }
      } else {
        highlightedLetter = letters.isNotEmpty
            ? letters[Random().nextInt(letters.length)]
            : null;
      }

      _audioController.play(roundData?['audioUrl'], onComplete: () {
        soundPlayed = true;
        notifyListeners();
      });
    } catch (e) {
      debugPrint('Error loading round data: $e');
    }
    notifyListeners();
  }

  void replayAudio() {
    if (roundData == null) return;

    final String? audioUrl = roundData?['audioUrl'];
    if (audioUrl == null || audioUrl.isEmpty) return;

    _audioController.stop();
    _audioController.play(audioUrl, onComplete: () {
      soundPlayed = true;
      notifyListeners();
    });

    soundPlayed = false;
    notifyListeners();
  }

  // --- Answer Handling ---
  Future<void> handleAnswer(
      bool userPressedCorrect, BuildContext context) async {
    if (isAnswering) return;
    isAnswering = true;

    try {
      final isCorrect = roundData?['sound'] == highlightedLetter;
      final correct = (userPressedCorrect == isCorrect);

      // measure time taken for this attempt
      final timeTaken = roundTimer?.elapsed.inSeconds ?? 0;
      final timeLimit = currentLevel?['timeLimit'] ?? 30;
      final baseScore = currentLevel?['score'] as int;

      if (correct) {
        final earnedScore = ScoringSystem.calculate(
          baseScore: baseScore,
          attempt: currentAttempt,
          timeTaken: timeTaken,
          timeLimit: timeLimit,
          streak: currentStreak + 1, // adding 1 since this one is correct
        );

        currentScore += earnedScore;
        if (currentScore > highScore) highScore = currentScore;

        currentStreak++; // streak goes up
        showPopup(GamePopupType.feedbackCorrect);

        await Future.delayed(const Duration(milliseconds: 800));
        if (isDisposed) return;

        if (currentRound < (currentLevel?['totalRounds'] ?? 1)) {
          currentRound++;
          await resetForNextRound();
        } else {
          await handleLevelComplete();
        }
      } else {
        // wrong answer → increase attempt count, reset streak
        currentAttempt++;
        currentStreak = 0;

        showPopup(GamePopupType.feedbackWrong);

        await Future.delayed(const Duration(milliseconds: 800));
        if (isDisposed) return;

        await resetForNextRound();
      }
    } catch (e) {
      debugPrint('Answer handling error: $e');
    } finally {
      isAnswering = false;
      notifyListeners();
    }
  }

  Future<void> resetForNextRound() async {
    currentAttempt = 1;              // reset attempts
    roundTimer = Stopwatch()..start(); // start time tracking
    remainingTime = currentLevel?['timeLimit'];
    soundPlayed = false;
    isPaused = false;
    await loadRoundData();
    _startTimer();
  }
  //  if (currentRound >= currentLevel?['totalRounds'] &&
  //       currentLevelIndex < levels.length - 1) {
  //     currentLevelIndex++;
  //     currentLevel = levels[currentLevelIndex]['config'];
  //     currentRound = 1;
  //     currentScore = 0;
  //     remainingTime = currentLevel?['timeLimit'];
  //     soundPlayed = false;
  //     startGame();
  //   }

  void goToNextLevel() async {
    if (currentRound >= currentLevel?['totalRounds'] &&
        currentLevelIndex < levels.length - 1) {
      isLoadingNextLevel = true;
      notifyListeners();

      // Simulate loading or do any async loading here if needed
      await Future.delayed(const Duration(
          milliseconds: 500)); // Optional: replace with real loading

      currentLevelIndex++;
      currentLevel = levels[currentLevelIndex]['config'];
      currentRound = 1;
      currentScore = 0;
      remainingTime = currentLevel?['timeLimit'];
      soundPlayed = false;

      isLoadingNextLevel = false;
      notifyListeners();

      await updateUserProfile();

      startGame();
    } else {
      notifyListeners();
    }
  }

  Future<void> handleLevelComplete() async {
    _timerController.stop();
    isPlaying = false;

    // if (currentLevelIndex < levels.length - 1) {
    //   currentLevelIndex++;
    //   currentLevel = levels[currentLevelIndex]['config'];
    //   currentRound = 1;
    //   remainingTime = currentLevel?['timeLimit'];
    // }
    notifyListeners();
    print('handleLevelComplete: trigger notifyListeners');
    await updateUserProfile();
    //debugPrintStack()
    print('handleLevelComplete: User profile updated');
    Future.delayed(const Duration(milliseconds: 800), () {
      showPopup(GamePopupType.levelComplete);
    });
    print('handleLevelComplete: Popup shown');
  }

  // --- Profile Sync ---
  Future<void> updateUserProfile() async {
    try {
      final isLevelCompleted =
          currentRound >= (currentLevel?['totalRounds'] ?? 1);
      await userProvider.updateUserProfile({
        'currentLevel': levels[currentLevelIndex]['_id'],
        'currentScore': currentScore,
        'totalScore': highScore,
        'currentRound': currentRound,
        'isLevelCompleted': isLevelCompleted,
      }, null);
    } catch (e) {
      debugPrint('Failed to update user profile: $e');
    }
  }

  // --- Popup Management ---
  void showPopup(GamePopupType type) {
    print('showPopup: Type=$type');
    pauseGame();
    _popupManager.show(type);
    notifyListeners();
  }

  void hidePopup() {
    _popupManager.hide();
    notifyListeners();
  }

  // void checkAndShowTutorial() async {
  //   bool shouldShow = await TutorialPopup.shouldShowTutorial();

  //   if (shouldShow) {
  //    showPopup(GamePopupType.tutorial);
  //   } else {
  //     startGame();
  //   }
  // }

  // --- Cleanup ---
  @override
  void dispose() {
    isDisposed = true;
    _audioController.dispose();
    _timerController.dispose();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }
}
