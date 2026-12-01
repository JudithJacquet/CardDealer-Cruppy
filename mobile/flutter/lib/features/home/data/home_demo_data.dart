import '../models/dealer_device.dart';
import '../models/demo_game.dart';

class HomeDemoData {
  const HomeDemoData();

  static const _games = [
    DemoGame(id: DemoGameId.uno, name: 'UNO', players: 4, cardsPerPlayer: 7),
    DemoGame(
      id: DemoGameId.truco,
      name: 'Truco paraguayo',
      players: 4,
      cardsPerPlayer: 3,
    ),
    DemoGame(
      id: DemoGameId.poker,
      name: "Póker Texas Hold'em",
      players: 4,
      cardsPerPlayer: 2,
    ),
    DemoGame(
      id: DemoGameId.custom,
      name: '',
      players: DemoGame.minPlayers,
      cardsPerPlayer: null,
    ),
  ];

  List<DemoGame> get games => _games;

  Future<List<DealerDevice>> scanDevices() => Future.delayed(
    const Duration(milliseconds: 900),
    () => const [
      DealerDevice(id: 'cruppy-demo', name: 'Cruppy de demostración'),
    ],
  );

  Future<void> mixCards() =>
      Future<void>.delayed(const Duration(milliseconds: 900));

  Future<void> acceptCardRequest() =>
      Future<void>.delayed(const Duration(milliseconds: 160));

  Stream<int> dealCards(int totalCards) {
    return Stream<int>.periodic(
      const Duration(milliseconds: 140),
      (index) => index + 1,
    ).take(totalCards);
  }
}
