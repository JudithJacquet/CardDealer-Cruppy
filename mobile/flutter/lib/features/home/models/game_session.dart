import 'demo_game.dart';

enum GameOperation {
  mixOnly,
  dealOnly,
  mixAndDeal;

  bool get includesMix => this != dealOnly;
  bool get includesDeal => this != mixOnly;
}

enum OperationPhase { mixing, dealing, drawPending, drawing, complete, failed }

enum GameActivityKind {
  initial,
  remix,
  round,
  playerRequest,
  commonRequest,
  refill,
}

// Logical output position. The physical angle is a separate calibration value.
const commonCardPosition = 0;

enum CardDrawStage { started, confirmed }

typedef CardDrawUpdate = ({CardDrawStage stage, int position});

typedef GameConfiguration = ({
  GameOperation operation,
  DemoGame game,
  DealDistribution distribution,
});

typedef GameExecution = ({
  OperationPhase phase,
  int dealtCards,
  int? totalCards,
  int? lastRecipient,
  Map<int, int> deliveredByTarget,
});

typedef GameActivity = ({
  GameActivityKind kind,
  GameOperation? operation,
  GameExecution result,
  DateTime finishedAt,
});

class GameSession {
  const GameSession({
    required this.configuration,
    required this.startedAt,
    required this.execution,
    this.activity = const [],
    this.selectedPlayer,
  });

  final GameConfiguration configuration;
  final DateTime startedAt;
  final GameExecution execution;
  final List<GameActivity> activity;
  final int? selectedPlayer;

  bool get isBusy => switch (execution.phase) {
    OperationPhase.mixing ||
    OperationPhase.dealing ||
    OperationPhase.drawPending ||
    OperationPhase.drawing => true,
    OperationPhase.complete || OperationPhase.failed => false,
  };
  bool get hasCompletedDeal => activity.any(
    (entry) =>
        entry.operation?.includesDeal == true &&
        entry.result.phase == OperationPhase.complete,
  );

  bool get canRequestCards => !isBusy && hasCompletedDeal;
  bool get canRequestCommonCard {
    final limit = configuration.game.communityCardLimit;
    return canRequestCards && (limit == null || communityCardsInHand < limit);
  }

  int get communityCardsInHand {
    var count = 0;
    for (final entry in activity.reversed) {
      if (entry.operation?.includesDeal == true &&
          entry.result.phase == OperationPhase.complete) {
        break;
      }
      count += entry.result.deliveredByTarget[commonCardPosition] ?? 0;
    }
    return count;
  }

  bool get canDealAgain => !isBusy && configuration.operation.includesDeal;
  GameActivity? get initialActivity => activity.isEmpty ? null : activity.first;
  String get name => configuration.operation.includesDeal
      ? configuration.game.displayName
      : 'Sesión de mezcla';

  int cardsDeliveredTo(int target) {
    var delivered = isBusy ? execution.deliveredByTarget[target] ?? 0 : 0;
    for (final entry in activity) {
      delivered += entry.result.deliveredByTarget[target] ?? 0;
    }
    return delivered;
  }

  GameSession copyWith({
    GameExecution? execution,
    GameActivity? completedActivity,
    int? selectedPlayer,
  }) => GameSession(
    configuration: configuration,
    startedAt: startedAt,
    execution: execution ?? this.execution,
    activity: completedActivity == null
        ? activity
        : List.unmodifiable([...activity, completedActivity]),
    selectedPlayer: selectedPlayer ?? this.selectedPlayer,
  );
}
