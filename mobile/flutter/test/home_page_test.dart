import 'dart:async';

import 'package:carddealer/app/card_dealer_app.dart';
import 'package:carddealer/features/home/bloc/home_bloc.dart';
import 'package:carddealer/features/home/data/home_demo_data.dart';
import 'package:carddealer/features/home/models/demo_game.dart';
import 'package:carddealer/features/home/models/game_session.dart';
import 'package:carddealer/features/home/presentation/widgets/game_widgets.dart';
import 'package:carddealer/features/home/repository/home_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Modalidad estable en Preparar partida con ancho reducido', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 800);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const CardDealerApp(homeRepository: HomeRepository(data: HomeDemoData())),
    );
    await tester.tap(find.text('Preparar partida'));
    await tester.pumpAndSettle();

    final second = find.widgetWithText(ChoiceChip, 'Todas por jugador');
    final first = find.widgetWithText(ChoiceChip, 'Carta por carta');
    await tester.scrollUntilVisible(second, 250);
    final firstBefore = tester.getTopLeft(first);
    final secondBefore = tester.getTopLeft(second);
    await tester.tap(second);
    await tester.pumpAndSettle();

    expect(tester.widget<ChoiceChip>(first).selected, isFalse);
    expect(tester.widget<ChoiceChip>(second).selected, isTrue);
    expect(tester.getTopLeft(first), firstBefore);
    expect(tester.getTopLeft(second), secondBefore);
    expect(tester.takeException(), isNull);
  });

  test(
    'Editar y eliminar una configuración conserva la sesión y el historial',
    () async {
      final bloc = HomeBloc(repository: _ControlledDrawRepository());
      addTearDown(bloc.close);

      Future<HomeState> next(
        bool Function(HomeState) accepts,
        HomeEvent event,
      ) {
        final changed = bloc.stream.firstWhere(accepts);
        bloc.add(event);
        return changed;
      }

      final started = await next(
        (state) => state.currentSession?.hasCompletedDeal == true,
        const HomeOperationConfirmed(),
      );
      final session = started.currentSession!;
      final saved = await next(
        (state) => state.savedConfigurations.isNotEmpty,
        const HomeConfigurationSaved(),
      );
      final original = saved.savedConfigurations.single;
      final edited = await next(
        (state) => state.savedConfigurations.single.game.players == 5,
        HomeSavedConfigurationUpdated(original, (
          game: original.game.copyWith(players: 5),
          operation: original.operation,
          distribution: DealDistribution.groupedByPlayer,
        )),
      );
      expect(edited.currentSession, same(session));
      expect(session.configuration.game.players, original.game.players);

      final finished = await next(
        (state) => state.currentSession == null,
        const HomeGameFinished(),
      );
      final configuration = finished.savedConfigurations.single;
      final loaded = await next(
        (state) => state.selectedGame.players == 5,
        HomeSavedConfigurationSelected(configuration),
      );
      expect(loaded.distribution, DealDistribution.groupedByPlayer);

      final deleted = await next(
        (state) => state.savedConfigurations.isEmpty,
        HomeSavedConfigurationDeleted(configuration),
      );
      expect(deleted.history.single, same(session));
      expect(deleted.history.single.configuration, original);
    },
  );

  test(
    'Las solicitudes individuales esperan la confirmación del destino',
    () async {
      final repository = _ControlledDrawRepository();
      final bloc = HomeBloc(repository: repository);
      addTearDown(() async {
        await repository.updates?.close();
        await bloc.close();
      });

      Future<HomeState> phase(OperationPhase phase) => bloc.stream.firstWhere(
        (state) => state.currentSession?.execution.phase == phase,
      );

      final initialDeal = phase(OperationPhase.complete);
      bloc.add(const HomeOperationConfirmed());
      final initial = (await initialDeal).currentSession!;
      final selected = bloc.stream.firstWhere(
        (state) => state.currentSession?.selectedPlayer == 2,
      );
      bloc.add(const HomePlayerSeatSelected(2));
      await selected;

      final playerPending = phase(OperationPhase.drawPending);
      bloc.add(const HomePlayerCardRequested());
      expect(
        (await playerPending).currentSession!.cardsDeliveredTo(2),
        initial.cardsDeliveredTo(2),
      );

      bloc.add(const HomeCommonCardRequested());
      final drawing = phase(OperationPhase.drawing);
      repository.updates!.add((stage: CardDrawStage.started, position: 2));
      expect(
        (await drawing).currentSession!.cardsDeliveredTo(2),
        initial.cardsDeliveredTo(2),
      );
      expect(repository.positions, [2]);

      final playerComplete = phase(OperationPhase.complete);
      repository.updates!.add((stage: CardDrawStage.confirmed, position: 2));
      final afterPlayer = (await playerComplete).currentSession!;
      expect(afterPlayer.cardsDeliveredTo(2), initial.cardsDeliveredTo(2) + 1);
      expect(afterPlayer.cardsDeliveredTo(commonCardPosition), 0);
      await repository.updates!.close();

      final commonPending = phase(OperationPhase.drawPending);
      bloc.add(const HomeCommonCardRequested());
      await commonPending;
      expect(repository.positions, [2, 0]);
      final commonComplete = phase(OperationPhase.complete);
      repository.updates!
        ..add((stage: CardDrawStage.started, position: 0))
        ..add((stage: CardDrawStage.confirmed, position: 0));
      final afterCommon = (await commonComplete).currentSession!;
      expect(afterCommon.cardsDeliveredTo(commonCardPosition), 1);
      expect(afterCommon.cardsDeliveredTo(2), afterPlayer.cardsDeliveredTo(2));
      expect(afterCommon.selectedPlayer, 2);
      await repository.updates!.close();

      final unconfirmedPending = phase(OperationPhase.drawPending);
      bloc.add(const HomeCommonCardRequested());
      await unconfirmedPending;
      final failed = phase(OperationPhase.failed);
      repository.updates!.add((stage: CardDrawStage.started, position: 0));
      await repository.updates!.close();
      final afterFailure = (await failed).currentSession!;
      expect(afterFailure.cardsDeliveredTo(commonCardPosition), 1);
      expect(afterFailure.activity.last.result.phase, OperationPhase.failed);
    },
  );

  testWidgets('Una operación termina sin cerrar la partida activa', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CardDealerApp(homeRepository: HomeRepository(data: HomeDemoData())),
    );

    expect(find.text('Nueva partida'), findsOneWidget);
    await tester.tap(find.text('Preparar partida'));
    await tester.pumpAndSettle();

    final summary = find.byType(GameSummary);
    expect(summary, findsNothing);

    await tester.tap(find.widgetWithText(GameOptionCard, 'Truco paraguayo'));
    await tester.pump();

    expect(summary, findsNothing);

    final continueButton = find.text('Continuar');
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();

    expect(find.text('Tu partida está lista'), findsOneWidget);
    expect(
      find.descendant(of: summary, matching: find.text('3')),
      findsOneWidget,
    );
    final confirmButton = find.text('Confirmar · Solo repartir');
    expect(confirmButton, findsOneWidget);
    expect(find.text('Reparto simulado en curso'), findsNothing);

    await tester.ensureVisible(confirmButton);
    await tester.tap(confirmButton);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Partida actual'), findsOneWidget);
    expect(find.text('Disponible'), findsOneWidget);

    final newDeal = find.text('Repartir');
    await tester.scrollUntilVisible(newDeal, 200);
    await tester.tap(newDeal);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simular reparto'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Partida actual'), findsOneWidget);
    expect(find.text('Preparar partida'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retomar partida'));
    await tester.pumpAndSettle();

    expect(find.text('Partida actual'), findsOneWidget);
    expect(find.text('Disponible'), findsOneWidget);
  });
}

class _ControlledDrawRepository extends HomeRepository {
  _ControlledDrawRepository() : super(data: const HomeDemoData());

  final positions = <int>[];
  StreamController<CardDrawUpdate>? updates;

  @override
  Stream<DealProgress> simulateDeal(
    DemoGame game,
    DealDistribution distribution,
  ) {
    return Stream.fromIterable([
      for (var index = 0; index < game.totalCards!; index++)
        (dealtCards: index + 1, playerNumber: index % game.players + 1),
    ]);
  }

  @override
  Stream<CardDrawUpdate> simulateDraw(int position) {
    positions.add(position);
    final controller = StreamController<CardDrawUpdate>();
    updates = controller;
    return controller.stream;
  }
}
