import '../data/home_demo_data.dart';
import '../models/dealer_device.dart';
import '../models/demo_game.dart';
import '../models/game_session.dart';

class HomeRepository {
  const HomeRepository({required HomeDemoData data}) : _data = data;

  final HomeDemoData _data;

  List<DemoGame> get games => _data.games;

  Future<List<DealerDevice>> scanDemoDevices() => _data.scanDevices();

  Future<void> simulateMix() => _data.mixCards();

  Stream<CardDrawUpdate> simulateDraw(int position) async* {
    await _data.acceptCardRequest();
    yield (stage: CardDrawStage.started, position: position);
    await _data.dealCards(1).first;
    yield (stage: CardDrawStage.confirmed, position: position);
  }

  Stream<DealProgress> simulateDeal(
    DemoGame game,
    DealDistribution distribution,
  ) {
    final cardsPerPlayer = game.cardsPerPlayer;
    final total = game.totalCards;
    if (cardsPerPlayer == null || total == null || !game.isComplete) {
      throw ArgumentError.value(game, 'game', 'Incomplete deal configuration');
    }
    return _data.dealCards(total).map((dealtCards) {
      final index = dealtCards - 1;
      final playerIndex = switch (distribution) {
        DealDistribution.roundRobin => index % game.players,
        DealDistribution.groupedByPlayer => index ~/ cardsPerPlayer,
      };
      return (dealtCards: dealtCards, playerNumber: playerIndex + 1);
    });
  }
}
