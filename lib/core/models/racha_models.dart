import 'package:flutter/material.dart';

enum MatchType { futsal, society, campo }

enum SkillLevel { iniciante, intermediario, avancado }

enum MatchStatus { confirmado, pendente, completo }

class Player {
  const Player({
    required this.id,
    required this.name,
    required this.position,
    required this.rating,
    required this.presenceRate,
  });

  final String id;
  final String name;
  final String position;
  final double rating;
  final double presenceRate;
}

class MatchReview {
  const MatchReview({
    required this.playerId,
    required this.attended,
    required this.behaviorRating,
  });

  final String playerId;
  final bool attended;
  final int behaviorRating;
}

class RachaMatch {
  const RachaMatch({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.distanceKm,
    required this.type,
    required this.level,
    required this.price,
    required this.slotsTaken,
    required this.totalSlots,
    required this.locationName,
    required this.coverImageUrl,
    required this.players,
    required this.status,
    this.isFavorite = false,
    this.description = '',
  });

  final String id;
  final String title;
  final DateTime dateTime;
  final double distanceKm;
  final MatchType type;
  final SkillLevel level;
  final double price;
  final int slotsTaken;
  final int totalSlots;
  final String locationName;
  final String coverImageUrl;
  final List<Player> players;
  final MatchStatus status;
  final bool isFavorite;
  final String description;

  int get slotsLeft => totalSlots - slotsTaken;

  bool get isFull => slotsTaken >= totalSlots;

  RachaMatch copyWith({
    String? id,
    String? title,
    DateTime? dateTime,
    double? distanceKm,
    MatchType? type,
    SkillLevel? level,
    double? price,
    int? slotsTaken,
    int? totalSlots,
    String? locationName,
    String? coverImageUrl,
    List<Player>? players,
    MatchStatus? status,
    bool? isFavorite,
    String? description,
  }) {
    return RachaMatch(
      id: id ?? this.id,
      title: title ?? this.title,
      dateTime: dateTime ?? this.dateTime,
      distanceKm: distanceKm ?? this.distanceKm,
      type: type ?? this.type,
      level: level ?? this.level,
      price: price ?? this.price,
      slotsTaken: slotsTaken ?? this.slotsTaken,
      totalSlots: totalSlots ?? this.totalSlots,
      locationName: locationName ?? this.locationName,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      players: players ?? this.players,
      status: status ?? this.status,
      isFavorite: isFavorite ?? this.isFavorite,
      description: description ?? this.description,
    );
  }
}

extension MatchTypeX on MatchType {
  String get label {
    switch (this) {
      case MatchType.futsal:
        return 'Futsal';
      case MatchType.society:
        return 'Society';
      case MatchType.campo:
        return 'Campo';
    }
  }

  IconData get icon {
    switch (this) {
      case MatchType.futsal:
        return Icons.sports_soccer;
      case MatchType.society:
        return Icons.grass;
      case MatchType.campo:
        return Icons.stadium;
    }
  }
}

extension SkillLevelX on SkillLevel {
  String get label {
    switch (this) {
      case SkillLevel.iniciante:
        return 'Iniciante';
      case SkillLevel.intermediario:
        return 'Intermediario';
      case SkillLevel.avancado:
        return 'Avancado';
    }
  }
}

extension MatchStatusX on MatchStatus {
  String get label {
    switch (this) {
      case MatchStatus.confirmado:
        return 'Confirmado';
      case MatchStatus.pendente:
        return 'Pendente';
      case MatchStatus.completo:
        return 'Completo';
    }
  }

  Color get color {
    switch (this) {
      case MatchStatus.confirmado:
        return Colors.green;
      case MatchStatus.pendente:
        return Colors.orange;
      case MatchStatus.completo:
        return Colors.blueGrey;
    }
  }
}
