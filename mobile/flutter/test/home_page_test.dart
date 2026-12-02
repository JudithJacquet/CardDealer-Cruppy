import 'dart:async';

import 'package:carddealer/app/card_dealer_app.dart';
import 'package:carddealer/features/home/bloc/home_bloc.dart';
import 'package:carddealer/features/home/data/home_demo_data.dart';
import 'package:carddealer/features/home/models/demo_game.dart';
import 'package:carddealer/features/home/models/game_session.dart';
import 'package:carddealer/features/home/presentation/current_game_page.dart';
import 'package:carddealer/features/home/presentation/game_setup_page.dart';
import 'package:carddealer/features/home/presentation/widgets/game_widgets.dart';
import 'package:carddealer/features/home/repository/home_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

    final second = find.byKey(const ValueKey(DealDistribution.groupedByPlayer));
    final first = find.byKey(const ValueKey(DealDistribution.roundRobin));

    expect(first, findsOneWidget);
    expect(second, findsOneWidget);
    final scrollable = find.ancestor(
      of: second,
      matching: find.byType(Scrollable),
    );

    expect(scrollable, findsOneWidget);
    await tester.ensureVisible(second);
    await tester.pumpAndSettle();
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
      CardDealerApp(homeRepository: _ControlledDrawRepository()),
    );

    expect(find.text('Nueva partida'), findsOneWidget);
    await tester.tap(find.text('Preparar partida'));
    await tester.pumpAndSettle();

    final setup = find.byType(GameSetupPage);
    final bloc = BlocProvider.of<HomeBloc>(tester.element(setup));
    final truco = find.widgetWithText(GameOptionCard, 'Truco paraguayo');
    await tester.ensureVisible(truco);
    await tester.pumpAndSettle();
    await tester.tap(truco);
    await tester.pumpAndSettle();

    final summary = find.byType(GameSummary);
    expect(summary, findsNothing);

    Future<void> revealInPage(Finder page, Finder target) async {
      final scrollable = find.descendant(
        of: page,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
          description: 'vertical page scrollable',
        ),
      );
      expect(scrollable, findsOneWidget);
      await tester.scrollUntilVisible(target, 200, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
    }

    final continueButton = find.text('Continuar');
    await revealInPage(setup, continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: summary, matching: find.text('3')),
      findsOneWidget,
    );
    final confirmButton = find.text('Confirmar · Solo repartir');
    expect(confirmButton, findsOneWidget);

    Future<GameSession> waitForCompletedDeal(int activityCount) async {
      await tester.pumpAndSettle();
      final session = bloc.state.currentSession;
      expect(session, isNotNull);
      expect(session!.activity, hasLength(activityCount));
      expect(session.execution.phase, OperationPhase.complete);
      expect(
        session.activity.last.result.dealtCards,
        session.configuration.game.totalCards,
      );
      return session;
    }

    await tester.ensureVisible(confirmButton);
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    final started = await waitForCompletedDeal(1);

    final currentGame = find.byType(CurrentGamePage);
    expect(currentGame, findsOneWidget);
    final available = find.descendant(
      of: currentGame,
      matching: find.text('Disponible'),
    );
    expect(available, findsOneWidget);

    final newDeal = find.text('Repartir');
    await revealInPage(currentGame, newDeal);
    await tester.tap(newDeal);
    await tester.pumpAndSettle();
    final simulateDeal = find.text('Simular reparto');
    expect(simulateDeal.hitTestable(), findsOneWidget);
    await tester.tap(simulateDeal);
    final completed = await waitForCompletedDeal(2);

    expect(completed.activity.last.kind, GameActivityKind.round);
    expect(completed.startedAt, started.startedAt);
    expect(currentGame, findsOneWidget);
    expect(find.text('Preparar partida'), findsNothing);

    await tester.pageBack();
    await tester.pumpAndSettle();
    final resume = find.text('Retomar partida');
    expect(resume, findsOneWidget);
    await tester.ensureVisible(resume);
    await tester.pumpAndSettle();
    await tester.tap(resume);
    await tester.pumpAndSettle();

    expect(currentGame, findsOneWidget);
    expect(available, findsOneWidget);
    expect(bloc.state.currentSession, same(completed));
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
