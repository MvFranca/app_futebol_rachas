import '../../../core/models/racha_models.dart';

class MockRachaRepository {
  List<RachaMatch> getHomeMatches() {
    final players = <Player>[
      const Player(
        id: 'p1',
        name: 'Joao Volante',
        position: 'Volante',
        rating: 4.8,
        presenceRate: 0.93,
      ),
      const Player(
        id: 'p2',
        name: 'Lucas Ala',
        position: 'Ala',
        rating: 4.5,
        presenceRate: 0.87,
      ),
      const Player(
        id: 'p3',
        name: 'Rafa Goleiro',
        position: 'Goleiro',
        rating: 4.9,
        presenceRate: 0.96,
      ),
    ];

    return <RachaMatch>[
      RachaMatch(
        id: 'm1',
        title: 'Futebol terca 20h',
        dateTime: DateTime.now().add(const Duration(hours: 6)),
        distanceKm: 1.8,
        type: MatchType.society,
        level: SkillLevel.intermediario,
        price: 18,
        slotsTaken: 7,
        totalSlots: 10,
        locationName: 'Arena Bela Vista',
        coverImageUrl:
            'https://images.unsplash.com/photo-1551958219-acbc608c6377',
        players: players,
        status: MatchStatus.confirmado,
        description:
            'Partida dinamica, sem varzea. Foco em jogo rapido e respeito.',
      ),
      RachaMatch(
        id: 'm2',
        title: 'Pelada quinta 21h30',
        dateTime: DateTime.now().add(const Duration(days: 1, hours: 7)),
        distanceKm: 4.2,
        type: MatchType.futsal,
        level: SkillLevel.iniciante,
        price: 12,
        slotsTaken: 9,
        totalSlots: 10,
        locationName: 'Quadra Centro',
        coverImageUrl:
            'https://images.unsplash.com/photo-1522778119026-d647f0596c20',
        players: players,
        status: MatchStatus.pendente,
        description: 'Jogo leve para todo mundo, foco em diversao.',
      ),
      RachaMatch(
        id: 'm3',
        title: 'Racha sabado 8h',
        dateTime: DateTime.now().add(const Duration(days: 3)),
        distanceKm: 6.5,
        type: MatchType.campo,
        level: SkillLevel.avancado,
        price: 25,
        slotsTaken: 22,
        totalSlots: 22,
        locationName: 'Campo Municipal Norte',
        coverImageUrl:
            'https://images.unsplash.com/photo-1486286701208-1d58e9338013',
        players: players,
        status: MatchStatus.completo,
        description:
            'Partida competitiva para quem quer ritmo alto e compromisso.',
      ),
      RachaMatch(
        id: 'm4',
        title: 'Fut7 domingo 10h',
        dateTime: DateTime.now().add(const Duration(days: 4, hours: 2)),
        distanceKm: 2.3,
        type: MatchType.society,
        level: SkillLevel.intermediario,
        price: 20,
        slotsTaken: 11,
        totalSlots: 14,
        locationName: 'Arena Parque Sul',
        coverImageUrl:
            'https://images.unsplash.com/photo-1579952363873-27f3bade9f55',
        players: players,
        status: MatchStatus.confirmado,
        description: 'Turma pontual. Vaga garantida para quem confirma rapido.',
      ),
    ];
  }
}
