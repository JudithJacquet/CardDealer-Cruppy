import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/card_dealer_theme.dart';
import '../../../../app/widgets/cruppy_layout.dart';
import '../../models/demo_game.dart';
import '../../models/game_session.dart';

extension GameArtwork on DemoGameId {
  IconData get icon => switch (this) {
    DemoGameId.uno => Icons.looks_one_outlined,
    DemoGameId.truco => Icons.style_outlined,
    DemoGameId.poker => Icons.casino_outlined,
    DemoGameId.custom => Icons.tune_outlined,
  };

  (Color, Color) colors(ColorScheme scheme) => switch (this) {
    DemoGameId.uno => (scheme.secondaryContainer, scheme.onSecondaryContainer),
    DemoGameId.truco => (scheme.primaryContainer, scheme.onPrimaryContainer),
    DemoGameId.poker => (scheme.surfaceContainerHigh, scheme.secondary),
    DemoGameId.custom => (scheme.surfaceContainerHigh, scheme.primary),
  };
}

extension DealDistributionLabel on DealDistribution {
  String get label => switch (this) {
    DealDistribution.roundRobin => 'Carta por carta',
    DealDistribution.groupedByPlayer => 'Todas por jugador',
  };
}

extension GameOperationLabel on GameOperation {
  String get label => switch (this) {
    GameOperation.mixOnly => 'Solo mezclar',
    GameOperation.dealOnly => 'Solo repartir',
    GameOperation.mixAndDeal => 'Mezclar y repartir',
  };
}

class GameQuantityStepper extends StatelessWidget {
  const GameQuantityStepper({
    required this.label,
    required this.value,
    required this.onDecrease,
    required this.onIncrease,
    super.key,
  });

  final String label;
  final int? value;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: textTheme.titleMedium),
        Row(
          children: [
            Semantics(
              label: 'Disminuir $label',
              child: IconButton(
                onPressed: onDecrease,
                icon: const Icon(Icons.remove),
              ),
            ),
            Expanded(
              child: Text(
                value?.toString() ?? 'Por definir',
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
            ),
            Semantics(
              label: 'Aumentar $label',
              child: IconButton(
                onPressed: onIncrease,
                icon: const Icon(Icons.add),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class GameOptionCard extends StatelessWidget {
  const GameOptionCard({
    required this.game,
    required this.selected,
    required this.onSelect,
    required this.compact,
    super.key,
  });

  final DemoGame game;
  final bool selected;
  final VoidCallback onSelect;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (iconBackground, accent) = game.id.colors(colors);
    final shape = RoundedRectangleBorder(
      side: BorderSide(
        color: selected ? colors.primary : colors.outlineVariant,
      ),
      borderRadius: BorderRadius.circular(16),
    );
    final icon = _GameIcon(
      icon: game.id.icon,
      background: iconBackground,
      color: accent,
    );
    final label = Text(game.optionName, style: theme.textTheme.titleMedium);
    final selection = Icon(
      selected ? Icons.check_circle : Icons.radio_button_unchecked,
      color: selected ? colors.primary : colors.onSurfaceVariant,
      size: 20,
    );

    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? colors.primaryContainer : colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onSelect,
          customBorder: shape,
          overlayColor: CardDealerTheme.interactionOverlay,
          splashColor: theme.splashColor,
          highlightColor: theme.highlightColor,
          focusColor: theme.focusColor,
          hoverColor: theme.hoverColor,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: compact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [icon, selection],
                      ),
                      const SizedBox(height: 12),
                      label,
                    ],
                  )
                : Row(
                    children: [
                      icon,
                      const SizedBox(width: 12),
                      Expanded(child: label),
                      selection,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class GameSummary extends StatelessWidget {
  const GameSummary({
    required this.configuration,
    this.featured = false,
    super.key,
  });

  final GameConfiguration configuration;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final game = configuration.game;
    final operation = configuration.operation;
    final (iconBackground, accent) = game.id.colors(colors);
    return CruppySurface(
      featured: featured,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _GameIcon(
                icon: operation.includesDeal ? game.id.icon : Icons.shuffle,
                background: operation.includesDeal
                    ? iconBackground
                    : colors.primaryContainer,
                color: operation.includesDeal
                    ? accent
                    : colors.onPrimaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuración de demostración',
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      operation.includesDeal
                          ? game.displayName
                          : 'Sesión de mezcla',
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SummaryRow('Operación', operation.label),
          if (operation.includesDeal) ...[
            if (game.isCustom) _SummaryRow('Juego', game.optionName),
            _SummaryRow('Jugadores', game.players.toString()),
            Text(game.playerNumbers.map(game.playerName).join(' · ')),
            _SummaryRow(
              game.hasCommunityCards
                  ? 'Privadas por jugador'
                  : 'Cartas por jugador',
              game.cardsPerPlayer?.toString() ?? 'Por definir',
            ),
            _SummaryRow(
              game.hasCommunityCards ? 'Total de privadas' : 'Total de cartas',
              game.totalCards?.toString() ?? 'Por definir',
            ),
            if (game.hasCommunityCards)
              const _SummaryRow('Comunitarias', '5 · Flop 3, turn 1, river 1'),
            _SummaryRow(
              'Modalidad de reparto',
              configuration.distribution.label,
            ),
          ],
          const Divider(height: 20),
          const _SummaryRow('Ejecución', 'Simulación'),
        ],
      ),
    );
  }
}

class _GameIcon extends StatelessWidget {
  const _GameIcon({
    required this.icon,
    required this.background,
    required this.color,
  });

  final IconData icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 24, color: color),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
