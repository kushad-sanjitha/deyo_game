import 'dart:convert';

class Game {
  final String id;
  final String name;
  final String description;
  final String status;
  final List<Map<String, dynamic>> levels;
  final String banner;

  Game({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.levels,
    required this.banner,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'status': status,
      'levels': levels,
      'banner': banner,
    };
  }

  factory Game.fromMap(Map<String, dynamic> map) {
    return Game(
      id: map['_id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      status: map['status'] ?? '',
      levels: List<Map<String, dynamic>>.from(map['levels'] ?? []),
      banner: map['banner'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory Game.fromJson(String source) => Game.fromMap(json.decode(source));

  Game copyWith({
    String? id,
    String? name,
    String? description,
    String? status,
    List<Map<String, dynamic>>? levels,
    String? banner,
  }) {
    return Game(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      levels: levels ?? this.levels,
      banner: banner ?? this.banner,
    );
  }
}