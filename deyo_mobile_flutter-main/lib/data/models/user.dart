import 'dart:convert';

class User {
  final String id;
  final String name;
  final String email;
  final String? fluttermoji;
  final DateTime? lastUpdated;
  final Map<String, dynamic> currentLevel;
  final int currentScore;
  final int totalScore;
  final int currentRound;
  final String? profilePicture;
  final bool? isLevelCompleted;
  final bool? isGameCompleted;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.fluttermoji,
    this.lastUpdated,
    required this.currentLevel,
    required this.currentScore,
    required this.totalScore,
    required this.currentRound,
    this.profilePicture,
    this.isLevelCompleted,
    this.isGameCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'fluttermoji': fluttermoji,
      'lastUpdated': lastUpdated?.toIso8601String(),
      'currentLevel': currentLevel,
      'currentScore': currentScore,
      'totalScore': totalScore,
      'currentRound': currentRound,
      'profilePicture': profilePicture,
      'isLevelCompleted': isLevelCompleted,
      'isGameCompleted': isGameCompleted,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      fluttermoji: map['fluttermoji'],
      lastUpdated: map['lastUpdated'] != null
          ? DateTime.parse(map['lastUpdated'])
          : null,
      currentLevel: map['currentLevel'] != null
          ? Map<String, dynamic>.from(map['currentLevel'])
          : <String, dynamic>{},
      currentScore: map['currentScore'] ?? 0,
      totalScore: map['totalScore'] ?? 0,
      currentRound: map['currentRound'] ?? 0,
      profilePicture: map['profilePicture'] ?? '',
      isLevelCompleted: map['isLevelCompleted'] ?? false,
      isGameCompleted: map['isGameCompleted'] ?? false,
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? fluttermoji,
    DateTime? lastUpdated,
    Map<String, dynamic>? currentLevel,
    int? currentScore,
    int? totalScore,
    int? currentRound,
    bool? isLevelCompleted,
    bool? isGameCompleted,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      fluttermoji: fluttermoji ?? this.fluttermoji,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      currentLevel: currentLevel ?? this.currentLevel,
      currentScore: currentScore ?? this.currentScore,
      totalScore: totalScore ?? this.totalScore,
      currentRound: currentRound ?? this.currentRound,
      isLevelCompleted: isLevelCompleted ?? this.isLevelCompleted,
      isGameCompleted: isGameCompleted ?? this.isGameCompleted,
    );
  }
}
