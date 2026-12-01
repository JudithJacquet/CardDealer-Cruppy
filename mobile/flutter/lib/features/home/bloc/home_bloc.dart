import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/dealer_device.dart';
import '../models/device_diagnostics.dart';
import '../models/demo_game.dart';
import '../models/game_session.dart';
import '../repository/home_repository.dart';

sealed class HomeEvent {
  const HomeEvent();
}

final class HomeGameSelected extends HomeEvent {
  const HomeGameSelected(this.gameId);

  final DemoGameId gameId;
}

final class HomePlayerCountAdjusted extends HomeEvent {
  const HomePlayerCountAdjusted(this.delta);

  final int delta;
}

final class HomeCardsPerPlayerAdjusted extends HomeEvent {
  const HomeCardsPerPlayerAdjusted(this.delta);

  final int delta;
}

final class HomeCustomNameChanged extends HomeEvent {
  const HomeCustomNameChanged(this.name);

  final String name;
}

final class HomePlayerNameChanged extends HomeEvent {
  const HomePlayerNameChanged(this.player, this.name);

  final int player;
  final String name;
}

final class HomeDistributionSelected extends HomeEvent {
  const HomeDistributionSelected(this.distribution);

  final DealDistribution distribution;
}

final class HomeOperationSelected extends HomeEvent {
  const HomeOperationSelected(this.operation);

  final GameOperation operation;
}

final class HomeOperationConfirmed extends HomeEvent {
  const HomeOperationConfirmed();
}

final class HomeRoundConfirmed extends HomeEvent {
  const HomeRoundConfirmed();
}

final class HomeRemixRequested extends HomeEvent {
  const HomeRemixRequested();
}

final class HomePlayerSeatSelected extends HomeEvent {
  const HomePlayerSeatSelected(this.player);

  final int player;
}

final class HomePlayerCardRequested extends HomeEvent {
  const HomePlayerCardRequested();
}

final class HomeCommonCardRequested extends HomeEvent {
  const HomeCommonCardRequested();
}

final class HomeDeckRefillRecorded extends HomeEvent {
  const HomeDeckRefillRecorded();
}

final class HomeGameFinished extends HomeEvent {
  const HomeGameFinished();
}

final class HomeConfigurationSaved extends HomeEvent {
  const HomeConfigurationSaved();
}

final class HomeSavedConfigurationSelected extends HomeEvent {
  const HomeSavedConfigurationSelected(this.configuration);

  final GameConfiguration configuration;
}

final class HomeSavedConfigurationUpdated extends HomeEvent {
  const HomeSavedConfigurationUpdated(this.original, this.updated);

  final GameConfiguration original;
  final GameConfiguration updated;
}

final class HomeSavedConfigurationDeleted extends HomeEvent {
  const HomeSavedConfigurationDeleted(this.configuration);

  final GameConfiguration configuration;
}

final class HomeDeviceSearchRequested extends HomeEvent {
  const HomeDeviceSearchRequested();
}

final class HomeDeviceConnectionRequested extends HomeEvent {
  const HomeDeviceConnectionRequested(this.deviceId);

  final String deviceId;
}

final class HomeDeviceDisconnectionRequested extends HomeEvent {
  const HomeDeviceDisconnectionRequested();
}

enum HomeDeviceStatus { disconnected, searching, connected }

class HomeState {
  const HomeState({
    required this.games,
    required this.selectedGameId,
    this.distribution = DealDistribution.roundRobin,
    this.operation = GameOperation.dealOnly,
    this.currentSession,
    this.history = const [],
    this.savedConfigurations = const [],
    this.deviceStatus = HomeDeviceStatus.disconnected,
    this.discoveredDevices,
    this.connectedDevice,
    this.deviceSearchFailed = false,
  });

  final List<DemoGame> games;
  final DemoGameId selectedGameId;
  final DealDistribution distribution;
  final GameOperation operation;
  final GameSession? currentSession;
  final List<GameSession> history;
  final List<GameConfiguration> savedConfigurations;
  final HomeDeviceStatus deviceStatus;

  DeviceDiagnostics get diagnostics => DeviceDiagnostics(
    connected: deviceStatus == HomeDeviceStatus.connected,
    simulated: true,
  );
  final List<DealerDevice>? discoveredDevices;
  final DealerDevice? connectedDevice;
  final bool deviceSearchFailed;

  DemoGame get selectedGame =>
      games.firstWhere((game) => game.id == selectedGameId);
  bool get canPrepare => currentSession == null;
  bool get canContinue =>
      canPrepare && (!operation.includesDeal || selectedGame.isComplete);
  GameConfiguration get draft =>
      (game: selectedGame, operation: operation, distribution: distribution);
  bool get canSaveCurrentConfiguration {
    final session = currentSession;
    return session != null &&
        !session.isBusy &&
        session.hasCompletedDeal &&
        !savedConfigurations.contains(session.configuration);
  }

  HomeState copyWith({
    List<DemoGame>? games,
    DemoGameId? selectedGameId,
    DealDistribution? distribution,
    GameOperation? operation,
    GameSession? currentSession,
    bool clearSession = false,
    List<GameSession>? history,
    List<GameConfiguration>? savedConfigurations,
    HomeDeviceStatus? deviceStatus,
    List<DealerDevice>? discoveredDevices,
    DealerDevice? connectedDevice,
    bool clearConnection = false,
    bool? deviceSearchFailed,
  }) {
    return HomeState(
      games: games ?? this.games,
      selectedGameId: selectedGameId ?? this.selectedGameId,
      distribution: distribution ?? this.distribution,
      operation: operation ?? this.operation,
      currentSession: clearSession
          ? null
          : currentSession ?? this.currentSession,
      history: history ?? this.history,
      savedConfigurations: savedConfigurations ?? this.savedConfigurations,
      deviceStatus: deviceStatus ?? this.deviceStatus,
      discoveredDevices: discoveredDevices ?? this.discoveredDevices,
      connectedDevice: clearConnection
          ? null
          : connectedDevice ?? this.connectedDevice,
      deviceSearchFailed: deviceSearchFailed ?? this.deviceSearchFailed,
    );
  }
}

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required HomeRepository repository})
    : _repository = repository,
      super(
        HomeState(
          games: repository.games,
          selectedGameId: repository.games.first.id,
        ),
      ) {
    on<HomeGameSelected>(_selectGame);
    on<HomePlayerCountAdjusted>(_adjustPlayers);
    on<HomeCardsPerPlayerAdjusted>(_adjustCards);
    on<HomeCustomNameChanged>(_changeCustomName);
    on<HomePlayerNameChanged>(_changePlayerName);
    on<HomeDistributionSelected>((event, emit) {
      if (state.canPrepare) {
        emit(state.copyWith(distribution: event.distribution));
      }
    });
    on<HomeOperationSelected>((event, emit) {
      if (state.canPrepare) emit(state.copyWith(operation: event.operation));
    });
    on<HomeOperationConfirmed>(_runInitialOperation);
    on<HomeRoundConfirmed>((_, emit) async {
      final session = state.currentSession;
      if (session == null || !session.canDealAgain) return;
      final configuration = session.configuration;
      await _runOperation(
        (
          operation: GameOperation.dealOnly,
          game: configuration.game,
          distribution: configuration.distribution,
        ),
        GameActivityKind.round,
        emit,
      );
    });
    on<HomeRemixRequested>((_, emit) async {
      final session = state.currentSession;
      if (session == null || session.isBusy) return;
      final configuration = session.configuration;
      await _runOperation(
        (
          operation: GameOperation.mixOnly,
          game: configuration.game,
          distribution: configuration.distribution,
        ),
        GameActivityKind.remix,
        emit,
      );
    });
    on<HomePlayerSeatSelected>(_selectSeat);
    on<HomePlayerCardRequested>((_, emit) async {
      final player = state.currentSession?.selectedPlayer;
      if (player == null) return;
      await _requestCard(player, GameActivityKind.playerRequest, emit);
    });
    on<HomeCommonCardRequested>((_, emit) async {
      if (state.currentSession?.canRequestCommonCard != true) return;
      await _requestCard(
        commonCardPosition,
        GameActivityKind.commonRequest,
        emit,
      );
    });
    on<HomeDeckRefillRecorded>(_recordRefill);
    on<HomeGameFinished>((_, emit) {
      final session = state.currentSession;
      if (session == null || session.isBusy) return;
      emit(
        state.copyWith(
          clearSession: true,
          history: List.unmodifiable([session, ...state.history]),
        ),
      );
    });
    on<HomeConfigurationSaved>((_, emit) {
      if (!state.canSaveCurrentConfiguration) return;
      emit(
        state.copyWith(
          savedConfigurations: List.unmodifiable([
            state.currentSession!.configuration,
            ...state.savedConfigurations,
          ]),
        ),
      );
    });
    on<HomeSavedConfigurationSelected>((event, emit) {
      if (!state.canPrepare ||
          !state.savedConfigurations.contains(event.configuration)) {
        return;
      }
      final configuration = event.configuration;
      emit(
        state.copyWith(
          games: _replaceGame(
            configuration.game.withPlayerCount(configuration.game.players),
          ),
          selectedGameId: configuration.game.id,
          distribution: configuration.distribution,
          operation: configuration.operation,
        ),
      );
    });
    on<HomeSavedConfigurationUpdated>((event, emit) {
      final index = state.savedConfigurations.indexOf(event.original);
      final updated = event.updated;
      final game = updated.game;
      final originalGame = event.original.game;
      if (index < 0 ||
          !updated.operation.includesDeal ||
          game.id != originalGame.id ||
          !game.isComplete ||
          (!game.isCustom &&
              game.cardsPerPlayer != originalGame.cardsPerPlayer)) {
        return;
      }

      final configurations = state.savedConfigurations.toList();
      configurations[index] = (
        game: game.copyWith(playerNames: Map.unmodifiable(game.playerNames)),
        operation: updated.operation,
        distribution: updated.distribution,
      );
      emit(
        state.copyWith(savedConfigurations: List.unmodifiable(configurations)),
      );
    });
    on<HomeSavedConfigurationDeleted>((event, emit) {
      final configurations = state.savedConfigurations.toList();
      if (!configurations.remove(event.configuration)) return;
      emit(
        state.copyWith(savedConfigurations: List.unmodifiable(configurations)),
      );
    });
    on<HomeDeviceSearchRequested>(_searchDevices);
    on<HomeDeviceConnectionRequested>(_connectDevice);
    on<HomeDeviceDisconnectionRequested>((_, emit) {
      if (state.deviceStatus != HomeDeviceStatus.connected) return;
      emit(
        state.copyWith(
          deviceStatus: HomeDeviceStatus.disconnected,
          clearConnection: true,
        ),
      );
    });
  }

  final HomeRepository _repository;

  void _selectGame(HomeGameSelected event, Emitter<HomeState> emit) {
    if (!state.canPrepare || event.gameId == state.selectedGameId) return;
    for (final game in state.games) {
      if (game.id != event.gameId) continue;
      final previous = state.selectedGame;
      final updated = game.withPlayerCount(previous.players);
      emit(
        state.copyWith(
          selectedGameId: event.gameId,
          games: _replaceGame(
            updated.copyWith(
              playerNames: Map.unmodifiable({
                ...game.playerNames,
                for (final player in updated.playerNumbers)
                  if (player <= previous.players)
                    player: previous.playerNames[player] ?? '',
              }),
            ),
          ),
        ),
      );
      return;
    }
  }

  void _adjustPlayers(HomePlayerCountAdjusted event, Emitter<HomeState> emit) {
    final game = state.selectedGame;
    if (event.delta.abs() != game.playerStep) return;
    final players = game.players + event.delta;
    if (!game.allowsPlayers(players)) return;
    _updateGame(game.copyWith(players: players), emit);
  }

  void _adjustCards(HomeCardsPerPlayerAdjusted event, Emitter<HomeState> emit) {
    if (event.delta != -1 && event.delta != 1) return;
    final game = state.selectedGame;
    final cards = (game.cardsPerPlayer ?? 0) + event.delta;
    if (!game.isCustom || cards < 1) return;
    _updateGame(game.copyWith(cardsPerPlayer: cards), emit);
  }

  void _changeCustomName(HomeCustomNameChanged event, Emitter<HomeState> emit) {
    final game = state.selectedGame;
    if (game.isCustom) _updateGame(game.copyWith(name: event.name), emit);
  }

  void _changePlayerName(HomePlayerNameChanged event, Emitter<HomeState> emit) {
    final game = state.selectedGame;
    if (!game.playerNumbers.contains(event.player)) return;
    _updateGame(
      game.copyWith(
        playerNames: Map.unmodifiable({
          ...game.playerNames,
          event.player: event.name,
        }),
      ),
      emit,
    );
  }

  void _updateGame(DemoGame updated, Emitter<HomeState> emit) {
    if (state.canPrepare && state.operation.includesDeal) {
      emit(state.copyWith(games: _replaceGame(updated)));
    }
  }

  List<DemoGame> _replaceGame(DemoGame updated) => List.unmodifiable([
    for (final game in state.games) game.id == updated.id ? updated : game,
  ]);

  Future<void> _runInitialOperation(
    HomeOperationConfirmed event,
    Emitter<HomeState> emit,
  ) async {
    if (!state.canContinue) return;
    await _runOperation(state.draft, GameActivityKind.initial, emit);
  }

  Future<void> _runOperation(
    GameConfiguration configuration,
    GameActivityKind kind,
    Emitter<HomeState> emit,
  ) async {
    final operation = configuration.operation;
    final GameExecution execution = (
      phase: operation.includesMix
          ? OperationPhase.mixing
          : OperationPhase.dealing,
      dealtCards: 0,
      totalCards: operation.includesDeal ? configuration.game.totalCards : null,
      lastRecipient: null,
      deliveredByTarget: const {},
    );
    final session =
        state.currentSession ??
        GameSession(
          configuration: configuration,
          startedAt: DateTime.now(),
          execution: execution,
        );
    emit(
      state.copyWith(currentSession: session.copyWith(execution: execution)),
    );

    try {
      if (operation.includesMix) {
        await _repository.simulateMix();
        if (emit.isDone) return;
      }
      if (operation.includesDeal) {
        if (operation.includesMix) {
          final active = state.currentSession!;
          emit(
            state.copyWith(
              currentSession: active.copyWith(
                execution: (
                  phase: OperationPhase.dealing,
                  dealtCards: execution.dealtCards,
                  totalCards: execution.totalCards,
                  lastRecipient: execution.lastRecipient,
                  deliveredByTarget: execution.deliveredByTarget,
                ),
              ),
            ),
          );
        }
        await _trackDelivery(
          _repository.simulateDeal(
            configuration.game,
            configuration.distribution,
          ),
          emit,
        );
        if (emit.isDone) return;
      }
      _finishOperation(kind, emit, operation: operation);
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      addError(error, stackTrace);
      _finishOperation(kind, emit, operation: operation, failed: true);
    }
  }

  void _selectSeat(HomePlayerSeatSelected event, Emitter<HomeState> emit) {
    final session = state.currentSession;
    if (session == null || !session.canRequestCards) return;
    if (!session.configuration.game.playerNumbers.contains(event.player)) {
      return;
    }

    if (session.selectedPlayer != event.player) {
      emit(
        state.copyWith(
          currentSession: session.copyWith(selectedPlayer: event.player),
        ),
      );
    }
  }

  Future<void> _requestCard(
    int position,
    GameActivityKind kind,
    Emitter<HomeState> emit,
  ) async {
    final session = state.currentSession;
    if (session == null || !session.canRequestCards) return;
    if (position != commonCardPosition &&
        !session.configuration.game.playerNumbers.contains(position)) {
      return;
    }

    final GameExecution pending = (
      phase: OperationPhase.drawPending,
      dealtCards: 0,
      totalCards: 1,
      lastRecipient: position,
      deliveredByTarget: const {},
    );
    emit(state.copyWith(currentSession: session.copyWith(execution: pending)));
    var confirmed = false;
    try {
      await for (final update in _repository.simulateDraw(position)) {
        if (emit.isDone) return;
        final active = state.currentSession!;
        if (update.position != position) break;
        if (update.stage == CardDrawStage.started &&
            active.execution.phase == OperationPhase.drawPending) {
          emit(
            state.copyWith(
              currentSession: active.copyWith(
                execution: (
                  phase: OperationPhase.drawing,
                  dealtCards: pending.dealtCards,
                  totalCards: pending.totalCards,
                  lastRecipient: position,
                  deliveredByTarget: pending.deliveredByTarget,
                ),
              ),
            ),
          );
        } else if (update.stage == CardDrawStage.confirmed &&
            active.execution.phase == OperationPhase.drawing) {
          confirmed = true;
          break;
        } else {
          break;
        }
      }
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      addError(error, stackTrace);
      confirmed = false;
    }
    if (emit.isDone) return;
    _finishOperation(
      kind,
      emit,
      confirmedPosition: confirmed ? position : null,
      failed: !confirmed,
    );
  }

  Future<void> _trackDelivery(
    Stream<DealProgress> stream,
    Emitter<HomeState> emit,
  ) {
    return emit.forEach<DealProgress>(
      stream,
      onData: (progress) {
        final session = state.currentSession!;
        final execution = session.execution;
        final target = progress.playerNumber;
        return state.copyWith(
          currentSession: session.copyWith(
            execution: (
              phase: execution.phase,
              dealtCards: progress.dealtCards,
              totalCards: execution.totalCards,
              lastRecipient: target,
              deliveredByTarget: Map.unmodifiable({
                ...execution.deliveredByTarget,
                target: (execution.deliveredByTarget[target] ?? 0) + 1,
              }),
            ),
          ),
        );
      },
    );
  }

  void _finishOperation(
    GameActivityKind kind,
    Emitter<HomeState> emit, {
    GameOperation? operation,
    int? confirmedPosition,
    bool failed = false,
  }) {
    final session = state.currentSession!;
    final execution = session.execution;
    final dealtCards = confirmedPosition == null ? execution.dealtCards : 1;
    final incomplete =
        execution.totalCards != null && dealtCards != execution.totalCards;
    final GameExecution result = (
      phase: failed || incomplete
          ? OperationPhase.failed
          : OperationPhase.complete,
      dealtCards: dealtCards,
      totalCards: execution.totalCards,
      lastRecipient: execution.lastRecipient,
      deliveredByTarget: confirmedPosition == null
          ? execution.deliveredByTarget
          : Map.unmodifiable({confirmedPosition: 1}),
    );
    emit(
      state.copyWith(
        currentSession: session.copyWith(
          execution: result,
          completedActivity: (
            kind: kind,
            operation: operation,
            result: result,
            finishedAt: DateTime.now(),
          ),
        ),
      ),
    );
  }

  void _recordRefill(HomeDeckRefillRecorded event, Emitter<HomeState> emit) {
    final session = state.currentSession;
    if (session == null || session.isBusy) return;
    emit(
      state.copyWith(
        currentSession: session.copyWith(
          completedActivity: (
            kind: GameActivityKind.refill,
            operation: null,
            result: (
              phase: OperationPhase.complete,
              dealtCards: 0,
              totalCards: null,
              lastRecipient: null,
              deliveredByTarget: const {},
            ),
            finishedAt: DateTime.now(),
          ),
        ),
      ),
    );
  }

  Future<void> _searchDevices(
    HomeDeviceSearchRequested event,
    Emitter<HomeState> emit,
  ) async {
    if (state.deviceStatus != HomeDeviceStatus.disconnected) return;
    emit(
      state.copyWith(
        deviceStatus: HomeDeviceStatus.searching,
        deviceSearchFailed: false,
      ),
    );

    try {
      final devices = await _repository.scanDemoDevices();
      if (emit.isDone) return;
      emit(
        state.copyWith(
          deviceStatus: HomeDeviceStatus.disconnected,
          discoveredDevices: List.unmodifiable(devices),
        ),
      );
    } catch (error, stackTrace) {
      if (emit.isDone) return;
      addError(error, stackTrace);
      emit(
        state.copyWith(
          deviceStatus: HomeDeviceStatus.disconnected,
          discoveredDevices: const [],
          deviceSearchFailed: true,
        ),
      );
    }
  }

  void _connectDevice(
    HomeDeviceConnectionRequested event,
    Emitter<HomeState> emit,
  ) {
    if (state.deviceStatus != HomeDeviceStatus.disconnected) return;
    for (final device in state.discoveredDevices ?? const <DealerDevice>[]) {
      if (device.id == event.deviceId) {
        emit(
          state.copyWith(
            deviceStatus: HomeDeviceStatus.connected,
            connectedDevice: device,
          ),
        );
        return;
      }
    }
  }
}
