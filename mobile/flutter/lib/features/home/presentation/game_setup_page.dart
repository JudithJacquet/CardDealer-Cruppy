import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/cruppy_layout.dart';
import '../bloc/home_bloc.dart';
import '../models/demo_game.dart';
import '../models/game_session.dart';
import 'game_confirmation_page.dart';
import 'widgets/game_widgets.dart';

class GameSetupPage extends StatelessWidget {
  const GameSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) => CruppyFlowPage(
        title: 'Preparar partida',
        children: [
          CruppySurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Operación inicial', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final operation in GameOperation.values)
                      ChoiceChip(
                        label: Text(operation.label),
                        selected: state.operation == operation,
                        onSelected: (_) => context.read<HomeBloc>().add(
                          HomeOperationSelected(operation),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (state.operation.includesDeal) ...[
            const SizedBox(height: 20),
            CruppySplit(
              main: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Elegí un juego', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _GameOptions(state: state),
                ],
              ),
              aside: _DealOptions(
                game: state.selectedGame,
                distribution: state.distribution,
                onNameChanged: (name) =>
                    context.read<HomeBloc>().add(HomeCustomNameChanged(name)),
                onPlayerCountAdjusted: (delta) => context.read<HomeBloc>().add(
                  HomePlayerCountAdjusted(delta),
                ),
                onPlayerNameChanged: (player, name) => context
                    .read<HomeBloc>()
                    .add(HomePlayerNameChanged(player, name)),
                onCardsPerPlayerAdjusted: (delta) => context
                    .read<HomeBloc>()
                    .add(HomeCardsPerPlayerAdjusted(delta)),
                onDistributionChanged: (distribution) => context
                    .read<HomeBloc>()
                    .add(HomeDistributionSelected(distribution)),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: state.canContinue
                ? () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const GameConfirmationPage(),
                      ),
                    );
                  }
                : null,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Continuar'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: const Text('Volver'),
          ),
        ],
      ),
    );
  }
}

class _GameOptions extends StatelessWidget {
  const _GameOptions({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact =
            constraints.maxWidth >= 360 &&
            MediaQuery.textScalerOf(context).scale(16) <= 20;
        final width = compact
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final game in state.games)
              SizedBox(
                width: width,
                child: GameOptionCard(
                  game: game,
                  selected: game.id == state.selectedGameId,
                  compact: compact,
                  onSelect: () =>
                      context.read<HomeBloc>().add(HomeGameSelected(game.id)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DealOptions extends StatelessWidget {
  const _DealOptions({
    required this.game,
    required this.distribution,
    required this.onNameChanged,
    required this.onPlayerCountAdjusted,
    required this.onPlayerNameChanged,
    required this.onCardsPerPlayerAdjusted,
    required this.onDistributionChanged,
  });

  final DemoGame game;
  final DealDistribution distribution;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<int> onPlayerCountAdjusted;
  final void Function(int player, String name) onPlayerNameChanged;
  final ValueChanged<int> onCardsPerPlayerAdjusted;
  final ValueChanged<DealDistribution> onDistributionChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (game.isCustom) ...[
            TextFormField(
              initialValue: game.name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nombre de la partida',
                helperText: 'Requerido para continuar',
              ),
              onChanged: onNameChanged,
            ),
            const SizedBox(height: 16),
          ],
          GameQuantityStepper(
            label: 'Jugadores',
            value: game.players,
            onDecrease: game.canDecreasePlayers
                ? () => onPlayerCountAdjusted(-game.playerStep)
                : null,
            onIncrease: game.canIncreasePlayers
                ? () => onPlayerCountAdjusted(game.playerStep)
                : null,
          ),
          for (final player in game.playerNumbers)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextFormField(
                key: ValueKey((game.id, player)),
                initialValue: game.playerNames[player],
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: 'Jugador $player',
                  hintText: 'Nombre del jugador',
                ),
                onChanged: (name) => onPlayerNameChanged(player, name),
              ),
            ),
          const SizedBox(height: 8),
          if (game.isCustom)
            GameQuantityStepper(
              label: 'Cartas por jugador',
              value: game.cardsPerPlayer,
              onDecrease: game.canDecreaseCards
                  ? () => onCardsPerPlayerAdjusted(-1)
                  : null,
              onIncrease: game.canIncreaseCards
                  ? () => onCardsPerPlayerAdjusted(1)
                  : null,
            )
          else
            Text(
              '${game.cardsPerPlayer} cartas ${game.hasCommunityCards ? 'privadas ' : ''}por jugador',
              style: theme.textTheme.bodyMedium,
            ),
          if (game.hasCommunityCards)
            const Text('5 comunitarias: flop (3), turn (1) y river (1).'),
          const SizedBox(height: 12),
          Text('Modalidad de reparto', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final option in DealDistribution.values)
                ChoiceChip(
                  key: ValueKey(option),
                  label: Text(option.label),
                  showCheckmark: false,
                  avatar: Icon(
                    option == distribution
                        ? Icons.check_circle_outline
                        : Icons.radio_button_unchecked,
                    size: 18,
                  ),
                  selected: option == distribution,
                  onSelected: (selected) {
                    if (selected) onDistributionChanged(option);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SavedConfigurationEditPage extends StatefulWidget {
  const SavedConfigurationEditPage({required this.configuration, super.key});

  final GameConfiguration configuration;

  @override
  State<SavedConfigurationEditPage> createState() =>
      _SavedConfigurationEditPageState();
}

class _SavedConfigurationEditPageState
    extends State<SavedConfigurationEditPage> {
  late DemoGame _game;
  late GameOperation _operation;
  late DealDistribution _distribution;

  @override
  void initState() {
    super.initState();
    final game = widget.configuration.game;
    _game = game.withPlayerCount(game.players);
    _operation = widget.configuration.operation;
    _distribution = widget.configuration.distribution;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final updated = (
      game: _game,
      operation: _operation,
      distribution: _distribution,
    );
    final canSave = _game.isComplete && updated != widget.configuration;
    return CruppyFlowPage(
      title: 'Editar configuración',
      children: [
        Text(_game.optionName, style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        Text('Operación inicial', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final operation in GameOperation.values.where(
              (value) => value.includesDeal,
            ))
              ChoiceChip(
                label: Text(operation.label),
                selected: _operation == operation,
                onSelected: (_) => setState(() => _operation = operation),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _DealOptions(
          game: _game,
          distribution: _distribution,
          onNameChanged: (name) =>
              setState(() => _game = _game.copyWith(name: name)),
          onPlayerCountAdjusted: (delta) => setState(
            () => _game = _game.copyWith(players: _game.players + delta),
          ),
          onPlayerNameChanged: (player, name) => setState(() {
            _game = _game.copyWith(
              playerNames: {..._game.playerNames, player: name},
            );
          }),
          onCardsPerPlayerAdjusted: (delta) => setState(() {
            _game = _game.copyWith(
              cardsPerPlayer: (_game.cardsPerPlayer ?? 0) + delta,
            );
          }),
          onDistributionChanged: (distribution) =>
              setState(() => _distribution = distribution),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: canSave
              ? () {
                  context.read<HomeBloc>().add(
                    HomeSavedConfigurationUpdated(
                      widget.configuration,
                      updated,
                    ),
                  );
                  Navigator.of(context).pop();
                }
              : null,
          child: const Text('Guardar cambios'),
        ),
      ],
    );
  }
}
