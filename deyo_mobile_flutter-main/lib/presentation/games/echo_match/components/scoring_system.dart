import 'dart:math';

class ScoringSystem {
  static int getAttemptMultiplier(int attempt) {
    if (attempt == 1) return 100; // 100%
    if (attempt == 2) return 70;
    if (attempt == 3) return 40;
    return 0;
  }

  static double getTimeMultiplier(int timeTaken, int timeLimit) {
    final ratio = (timeLimit - timeTaken) / timeLimit;
    return max(0.5, ratio); // at least 50% of score
  }

  static double getStreakMultiplier(int streak) {
    return min(1 + (streak - 1) * 0.1, 1.5); // +10% per streak, max ×1.5
  }

  static int calculate({
    required int baseScore,
    required int attempt,
    required int timeTaken,
    required int timeLimit,
    required int streak,
  }) {
    final attemptMultiplier = getAttemptMultiplier(attempt) / 100;
    final timeMultiplier = getTimeMultiplier(timeTaken, timeLimit);
    final streakMultiplier = getStreakMultiplier(streak);

    return (baseScore * attemptMultiplier * timeMultiplier * streakMultiplier).floor();
  }
}
