enum DemoGameId { uno, truco, poker, custom }

enum DealDistribution { roundRobin, groupedByPlayer }

typedef DealProgress = ({int dealtCards, int playerNumber});

class DemoGame {
  const DemoGame({
    required this.id,
    required this.name,
    required this.players,
    required int? cardsPerPlayer,
    this.playerNames = const {},
  }) : _cardsPerPlayer = cardsPerPlayer;

  static const minPlayers = 2;

  final DemoGameId id;
  final String name;
  final int players;
  final int? _cardsPerPlayer;
  final Map<int, String> playerNames;

  int get maxPlayers => switch (id) {
    DemoGameId.uno => 8,
    DemoGameId.poker => 10,
    DemoGameId.truco || DemoGameId.custom => 6,
  };
  int get playerStep => id == DemoGameId.truco ? 2 : 1;
  int? get cardsPerPlayer => switch (id) {
    DemoGameId.uno => 7,
    DemoGameId.truco => 3,
    DemoGameId.poker => 2,
    DemoGameId.custom => _cardsPerPlayer,
  };
  bool get hasCommunityCards => id == DemoGameId.poker;
  int? get communityCardLimit => hasCommunityCards ? 5 : null;

  bool allowsPlayers(int count) =>
      count >= minPlayers &&
      count <= maxPlayers &&
      (count - minPlayers) % playerStep == 0;

  DemoGame withPlayerCount(int count) {
    final bounded = count.clamp(minPlayers, maxPlayers).toInt();
    final normalized = bounded - (bounded - minPlayers) % playerStep;
    return players == normalized ? this : copyWith(players: normalized);
  }

  Iterable<int> get playerNumbers =>
      Iterable<int>.generate(players, (index) => index + 1);

  String playerName(int number) {
    final name = playerNames[number]?.trim();
    return name == null || name.isEmpty ? 'Jugador $number' : name;
  }

  bool get isCustom => id == DemoGameId.custom;
  String get optionName => isCustom ? 'PERSONALIZADO' : name;
  String get displayName => name.trim().isEmpty ? optionName : name.trim();

  bool get canDecreasePlayers => allowsPlayers(players - playerStep);
  bool get canIncreasePlayers => allowsPlayers(players + playerStep);
  bool get canDecreaseCards => isCustom && (cardsPerPlayer ?? 0) > 1;
  bool get canIncreaseCards => isCustom;

  bool get isComplete =>
      allowsPlayers(players) &&
      (cardsPerPlayer ?? 0) > 0 &&
      (!isCustom || name.trim().isNotEmpty);

  int? get totalCards {
    final cards = cardsPerPlayer;
    return cards == null ? null : players * cards;
  }

  DemoGame copyWith({
    String? name,
    int? players,
    int? cardsPerPlayer,
    Map<int, String>? playerNames,
  }) {
    return DemoGame(
      id: id,
      name: name ?? this.name,
      players: players ?? this.players,
      cardsPerPlayer: cardsPerPlayer ?? this.cardsPerPlayer,
      playerNames: playerNames ?? this.playerNames,
    );
  }
}
