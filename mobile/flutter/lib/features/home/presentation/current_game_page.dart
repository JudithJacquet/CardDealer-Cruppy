import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/cruppy_layout.dart';
import '../bloc/home_bloc.dart';
import '../models/game_session.dart';
import 'widgets/game_table.dart';
import 'widgets/game_widgets.dart';
import 'widgets/home_cards.dart';

class CurrentGamePage extends StatelessWidget {
  const CurrentGamePage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const CurrentGamePage());

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeBloc, HomeState>(
      listenWhen: (previous, current) =>
          previous.currentSession != null && current.currentSession == null,
      listener: (context, _) => Navigator.of(context).maybePop(),
      builder: (context, state) {
        final session = state.currentSession;
        return CruppyFlowPage(
          title: 'Partida actual',
          children: session == null
              ? const [Text('No hay una partida activa.')]
              : [
                  _SessionHeader(
                    session: session,
                    deviceStatus: state.deviceStatus,
                  ),
                  const SizedBox(height: 16),
                  _SessionTable(session: session),
                  if (session.configuration.operation.includesDeal)
                    Text(
                      'Los números indican cartas entregadas por asiento.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  const SizedBox(height: 16),
                  _RequestActions(session: session),
                  const SizedBox(height: 8),
                  _OperationGrid(
                    children: [
                      _OperationTile(
                        onPressed: session.canDealAgain
                            ? () => _confirmRound(context, session)
                            : null,
                        icon: const Icon(Icons.style_outlined),
                        label: const Text('Repartir'),
                      ),
                      _OperationTile(
                        onPressed: session.isBusy
                            ? null
                            : () => _confirmRemix(context),
                        icon: const Icon(Icons.shuffle),
                        label: const Text('Mezclar nuevamente'),
                      ),
                      _OperationTile(
                        onPressed: session.isBusy
                            ? null
                            : () => _confirmRefill(context),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Reponer mazo'),
                      ),
                      if (session.hasCompletedDeal)
                        _OperationTile(
                          onPressed: state.canSaveCurrentConfiguration
                              ? () => context.read<HomeBloc>().add(
                                  const HomeConfigurationSaved(),
                                )
                              : null,
                          icon: const Icon(Icons.bookmark_border),
                          label: Text(
                            state.savedConfigurations.contains(
                                  session.configuration,
                                )
                                ? 'Configuración guardada'
                                : 'Guardar configuración',
                          ),
                        ),
                      _OperationTile(
                        onPressed: session.isBusy
                            ? null
                            : () => _confirmFinish(context),
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text('Finalizar partida'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _RecentActivity(session: session),
                ],
        );
      },
    );
  }

  Future<void> _confirmRound(BuildContext context, GameSession session) async {
    final configuration = session.configuration;
    final game = configuration.game;
    await _confirmAction(
      context,
      title: 'Repartir nueva mano',
      message:
          '${game.cardsPerPlayer} cartas por jugador · ${game.totalCards} en total. '
          '${configuration.distribution.label}. Se usará la configuración confirmada.',
      confirmLabel: 'Simular reparto',
      event: const HomeRoundConfirmed(),
    );
  }

  Future<void> _confirmRemix(BuildContext context) {
    return _confirmAction(
      context,
      title: 'Mezclar nuevamente',
      message:
          'Para repetir una mezcla real, retirá el mazo y recargá las tolvas '
          'manualmente. Esta acción solo simula la mezcla.',
      confirmLabel: 'Simular mezcla',
      event: const HomeRemixRequested(),
    );
  }

  Future<void> _confirmRefill(BuildContext context) {
    return _confirmAction(
      context,
      title: 'Reponer mazo',
      message:
          'Para una reposición real, separá y prepará manualmente las cartas '
          'que se puedan reutilizar según el juego. Cargalas en el depósito o usá '
          'las tolvas si deben pasar por el mezclador. Este registro es simulado '
          'y no reparte cartas.',
      confirmLabel: 'Registrar reposición',
      event: const HomeDeckRefillRecorded(),
    );
  }

  Future<void> _confirmFinish(BuildContext context) {
    return _confirmAction(
      context,
      title: 'Finalizar partida',
      message: 'La sesión se cerrará y quedará en Historial.',
      confirmLabel: 'Finalizar',
      event: const HomeGameFinished(),
    );
  }

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    required HomeEvent event,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<HomeBloc>().add(event);
    }
  }
}

class _OperationGrid extends StatelessWidget {
  const _OperationGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
        final columns = isTablet
            ? ((constraints.maxWidth + spacing) / 155).floor().clamp(2, 4)
            : 2;
        final width =
            ((constraints.maxWidth - (columns - 1) * spacing) / columns)
                .clamp(0.0, 184.0)
                .toDouble();
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: columns * width + (columns - 1) * spacing,
            child: Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                for (final child in children)
                  SizedBox(width: width, child: child),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OperationTile extends StatelessWidget {
  const _OperationTile({
    required this.onPressed,
    required this.icon,
    required this.label,
  });

  final VoidCallback? onPressed;
  final Icon icon;
  final Text label;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: TextButton(
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(icon.icon, size: 18),
            const SizedBox(width: 8),
            Expanded(child: label),
          ],
        ),
      ),
    );
  }
}

class _SessionHeader extends StatelessWidget {
  const _SessionHeader({required this.session, required this.deviceStatus});

  final GameSession session;
  final HomeDeviceStatus deviceStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final operation = session.configuration.operation;
    final game = session.configuration.game;
    final initial = session.initialActivity?.result;
    final initialStatus = switch (initial?.phase) {
      null => 'En curso',
      OperationPhase.failed => 'Falló',
      _ =>
        operation.includesDeal
            ? '${initial!.dealtCards} cartas entregadas'
            : 'Completada',
    };
    final commonCards = session.cardsDeliveredTo(commonCardPosition);
    final communityLimit = operation.includesDeal
        ? game.communityCardLimit
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(session.name, style: theme.textTheme.titleLarge),
            HomeConnectionBadge(status: deviceStatus),
            const Text('Simulación'),
          ],
        ),
        if (operation.includesDeal)
          Text('${game.optionName} · ${game.players} jugadores'),
        const SizedBox(height: 4),
        Text('Inicio: ${operation.label} · $initialStatus'),
        if (communityLimit case final limit?)
          Text(
            'Comunitarias de esta mano: ${session.communityCardsInHand}/$limit',
          )
        else if (commonCards > 0)
          Text('Cartas comunes entregadas: $commonCards'),
      ],
    );
  }
}

class _SessionTable extends StatelessWidget {
  const _SessionTable({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final game = session.configuration.game;
    final execution = session.execution;
    final phase = execution.phase;
    final status = switch (phase) {
      OperationPhase.mixing => 'Mezclando',
      OperationPhase.dealing => 'Repartiendo',
      OperationPhase.drawPending => 'Solicitud pendiente',
      OperationPhase.drawing => 'Extrayendo carta',
      OperationPhase.complete => 'Disponible',
      OperationPhase.failed => 'Error simulado',
    };
    final total = execution.totalCards;
    final recipient = execution.lastRecipient;
    final lastActivity = session.activity.isEmpty
        ? null
        : session.activity.last;
    final detail = switch (phase) {
      OperationPhase.dealing => '${execution.dealtCards} de $total',
      OperationPhase.drawPending || OperationPhase.drawing =>
        recipient == commonCardPosition
            ? 'Salida común · posición 0'
            : recipient == null
            ? null
            : game.playerName(recipient),
      OperationPhase.failed => 'Revisá la actividad',
      OperationPhase.complete => switch (lastActivity?.kind) {
        GameActivityKind.playerRequest => 'Carta entregada',
        GameActivityKind.commonRequest => 'Carta común entregada',
        GameActivityKind.refill => 'Reposición registrada',
        _ => 'Operación completada',
      },
      OperationPhase.mixing => null,
    };
    return GameTable(
      seats: [
        if (session.configuration.operation.includesDeal)
          for (final number in game.playerNumbers)
            (
              number: number,
              name: game.playerName(number),
              delivered: session.cardsDeliveredTo(number),
              selected: session.selectedPlayer == number,
              receiving:
                  session.isBusy &&
                  phase != OperationPhase.drawPending &&
                  recipient == number,
            ),
      ],
      deckStatus: status,
      deckDetail: detail,
      operating: session.isBusy,
      hasError: phase == OperationPhase.failed,
      onSeatPressed: session.canRequestCards
          ? (player) =>
                context.read<HomeBloc>().add(HomePlayerSeatSelected(player))
          : null,
    );
  }
}

class _RequestActions extends StatelessWidget {
  const _RequestActions({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final selected = session.selectedPlayer;
    final bloc = context.read<HomeBloc>();
    final playerButton = FilledButton.icon(
      onPressed: session.canRequestCards && selected != null
          ? () => bloc.add(const HomePlayerCardRequested())
          : null,
      icon: const Icon(Icons.person_outline),
      label: const Text('Pedir carta'),
    );
    final commonButton = OutlinedButton.icon(
      onPressed: session.canRequestCommonCard
          ? () => bloc.add(const HomeCommonCardRequested())
          : null,
      icon: const Icon(Icons.style_outlined),
      label: const Text('Carta común'),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (selected != null) ...[
          Text(
            'Jugador seleccionado: ${session.configuration.game.playerName(selected)}',
          ),
          const SizedBox(height: 8),
        ] else if (session.canRequestCards) ...[
          const Text('Tocá un asiento para elegir al jugador.'),
          const SizedBox(height: 8),
        ] else if (!session.configuration.operation.includesDeal) ...[
          const Text('Esta sesión se confirmó para solo mezclar.'),
          const SizedBox(height: 8),
        ],
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 460) {
              return Row(
                children: [
                  Expanded(child: playerButton),
                  const SizedBox(width: 12),
                  Expanded(child: commonButton),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [playerButton, const SizedBox(height: 8), commonButton],
            );
          },
        ),
      ],
    );
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return ExpansionTile(
      key: const PageStorageKey<String>('table-activity'),
      title: const Text('Actividad reciente'),
      subtitle: Text('${session.activity.length} operaciones registradas'),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      children: [
        if (session.activity.isEmpty)
          const Text('Todavía no hay operaciones registradas.'),
        for (final activity in session.activity.reversed.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '${localizations.formatShortDate(activity.finishedAt)} · '
              '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(activity.finishedAt))}'
              '\n${_description(activity)}',
            ),
          ),
      ],
    );
  }

  String _description(GameActivity activity) {
    final result = activity.result;
    final recipient = result.lastRecipient;
    final label = switch (activity.kind) {
      GameActivityKind.initial => 'Inicio · ${activity.operation?.label}',
      GameActivityKind.remix => 'Nueva mezcla',
      GameActivityKind.round => 'Nuevo reparto',
      GameActivityKind.playerRequest =>
        recipient == null
            ? 'Pedir carta'
            : 'Pedir carta · ${session.configuration.game.playerName(recipient)}',
      GameActivityKind.commonRequest => 'Carta común · posición 0',
      GameActivityKind.refill => 'Reposición manual registrada',
    };
    final failed = result.phase == OperationPhase.failed;
    if (failed) return '$label · Falló';
    if (activity.kind == GameActivityKind.playerRequest ||
        activity.kind == GameActivityKind.commonRequest) {
      return '$label · 1 carta entregada';
    }
    if (result.totalCards != null) {
      return '$label · ${result.dealtCards} cartas entregadas';
    }
    return '$label · Completado';
  }
}
