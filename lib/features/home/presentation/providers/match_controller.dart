import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/models/racha_models.dart';
import '../../data/mock_racha_repository.dart';

enum HomeViewMode { swipe, list }

class MatchState {
  const MatchState({
    required this.matches,
    required this.joinedIds,
    required this.ignoredIds,
    required this.viewMode,
  });

  final List<RachaMatch> matches;
  final Set<String> joinedIds;
  final Set<String> ignoredIds;
  final HomeViewMode viewMode;

  MatchState copyWith({
    List<RachaMatch>? matches,
    Set<String>? joinedIds,
    Set<String>? ignoredIds,
    HomeViewMode? viewMode,
  }) {
    return MatchState(
      matches: matches ?? this.matches,
      joinedIds: joinedIds ?? this.joinedIds,
      ignoredIds: ignoredIds ?? this.ignoredIds,
      viewMode: viewMode ?? this.viewMode,
    );
  }
}

class MatchController extends StateNotifier<MatchState> {
  MatchController(MockRachaRepository repository)
    : super(
        MatchState(
          matches: repository.getHomeMatches(),
          joinedIds: <String>{},
          ignoredIds: <String>{},
          viewMode: HomeViewMode.swipe,
        ),
      );

  void toggleMode() {
    final next = state.viewMode == HomeViewMode.swipe
        ? HomeViewMode.list
        : HomeViewMode.swipe;
    state = state.copyWith(viewMode: next);
  }

  void favorite(String id) {
    state = state.copyWith(
      matches: [
        for (final item in state.matches)
          if (item.id == id) item.copyWith(isFavorite: !item.isFavorite) else item,
      ],
    );
  }

  void join(String id) {
    final updatedJoined = {...state.joinedIds, id};
    state = state.copyWith(joinedIds: updatedJoined);
  }

  void ignore(String id) {
    final ignored = {...state.ignoredIds, id};
    state = state.copyWith(ignoredIds: ignored);
  }

  void undoIgnore(String id) {
    final ignored = {...state.ignoredIds}..remove(id);
    state = state.copyWith(ignoredIds: ignored);
  }

  void cancelPresence(String id) {
    final updatedJoined = {...state.joinedIds}..remove(id);
    state = state.copyWith(joinedIds: updatedJoined);
  }

  void createMatch(RachaMatch match) {
    state = state.copyWith(matches: [match, ...state.matches], joinedIds: {
      ...state.joinedIds,
      match.id,
    });
  }
}

final mockRepositoryProvider = Provider<MockRachaRepository>((ref) {
  return MockRachaRepository();
});

final matchControllerProvider = StateNotifierProvider<MatchController, MatchState>(
  (ref) {
    return MatchController(ref.watch(mockRepositoryProvider));
  },
);

final discoverMatchesProvider = Provider<List<RachaMatch>>((ref) {
  final state = ref.watch(matchControllerProvider);
  return state.matches.where((m) => !state.ignoredIds.contains(m.id)).toList();
});

final joinedMatchesProvider = Provider<List<RachaMatch>>((ref) {
  final state = ref.watch(matchControllerProvider);
  return state.matches.where((m) => state.joinedIds.contains(m.id)).toList();
});

final pastMatchesProvider = Provider<List<RachaMatch>>((ref) {
  final all = ref.watch(matchControllerProvider).matches;
  return all.where((m) => m.dateTime.isBefore(DateTime.now())).toList();
});

final notificationProvider = Provider<List<String>>((ref) {
  final joined = ref.watch(joinedMatchesProvider);
  if (joined.isEmpty) {
    return const ['Ative o swipe para entrar em um racha em segundos.'];
  }
  return <String>[
    'Novo jogador entrou em ${joined.first.title}',
    'Faltam 2 jogadores para fechar seu proximo jogo',
    'Partida em menos de 24h: confirme sua presenca',
  ];
});
