import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/cruppy_layout.dart';
import '../bloc/home_bloc.dart';
import '../models/game_session.dart';
import 'current_game_page.dart';
import 'game_setup_page.dart';
import 'widgets/game_widgets.dart';

class GamesPage extends StatelessWidget {
  const GamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final session = state.currentSession;
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 912),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                Text(
                  'Partidas',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 20),
                if (session != null) ...[
                  _ActiveSession(session: session),
                  const SizedBox(height: 24),
                ],
                CruppySplit(
                  main: _GamesSection(
                    title: 'Historial',
                    children: [
                      if (state.history.isEmpty)
                        const CruppySurface(
                          child: Text('Todavía no hay partidas finalizadas.'),
                        ),
                      for (final entry in state.history)
                        _HistoryCard(session: entry),
                    ],
                  ),
                  aside: _GamesSection(
                    title: 'Configuraciones guardadas',
                    children: [
                      if (state.savedConfigurations.isEmpty)
                        const CruppySurface(
                          child: Text(
                            'Todavía no hay configuraciones guardadas.',
                          ),
                        ),
                      if (!state.canPrepare &&
                          state.savedConfigurations.isNotEmpty)
                        const Text(
                          'Finalizá la partida en curso para usar otra configuración.',
                        ),
                      for (final configuration in state.savedConfigurations)
                        _SavedConfigurationCard(
                          configuration: configuration,
                          canUse: state.canPrepare,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GamesSection extends StatelessWidget {
  const _GamesSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        for (final child in children) ...[const SizedBox(height: 12), child],
      ],
    );
  }
}

class _ActiveSession extends StatelessWidget {
  const _ActiveSession({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = switch (session.execution.phase) {
      OperationPhase.mixing => 'Mezclando',
      OperationPhase.dealing => 'Repartiendo',
      OperationPhase.drawPending => 'Solicitud pendiente',
      OperationPhase.drawing => 'Extrayendo carta',
      OperationPhase.complete => 'Disponible',
      OperationPhase.failed => 'Error simulado',
    };
    return CruppySurface(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Partida en curso', style: theme.textTheme.labelMedium),
          const SizedBox(height: 4),
          Text(session.name, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          _ConfigurationDetails(configuration: session.configuration),
          const SizedBox(height: 8),
          Text('$status · Simulación', style: theme.textTheme.labelMedium),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () =>
                Navigator.of(context).push<void>(CurrentGamePage.route()),
            icon: const Icon(Icons.play_arrow_outlined),
            label: const Text('Volver a la mesa'),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = MaterialLocalizations.of(
      context,
    ).formatShortDate(session.startedAt);
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(session.name, style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Inicio: $date · Simulación',
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          _ConfigurationDetails(configuration: session.configuration),
        ],
      ),
    );
  }
}

class _ConfigurationDetails extends StatelessWidget {
  const _ConfigurationDetails({required this.configuration});

  final GameConfiguration configuration;

  @override
  Widget build(BuildContext context) {
    final game = configuration.game;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (configuration.operation.includesDeal) ...[
          Text('${game.optionName} · ${game.players} jugadores', style: style),
          if (game.cardsPerPlayer case final cards?)
            Text(
              '$cards cartas por jugador · ${configuration.distribution.label}',
              style: style,
            ),
        ],
        Text(configuration.operation.label, style: style),
      ],
    );
  }
}

class _SavedConfigurationCard extends StatelessWidget {
  const _SavedConfigurationCard({
    required this.configuration,
    required this.canUse,
  });

  final GameConfiguration configuration;
  final bool canUse;

  @override
  Widget build(BuildContext context) {
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            configuration.game.displayName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          _ConfigurationDetails(configuration: configuration),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              OutlinedButton(
                onPressed: canUse ? () => _use(context) : null,
                child: const Text('Usar'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push<void>(
                  MaterialPageRoute<void>(
                    builder: (_) => SavedConfigurationEditPage(
                      configuration: configuration,
                    ),
                  ),
                ),
                child: const Text('Editar'),
              ),
              TextButton(
                onPressed: () => _confirmDelete(context),
                child: const Text('Eliminar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _use(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    if (!bloc.state.canPrepare ||
        !bloc.state.savedConfigurations.contains(configuration)) {
      return;
    }
    bloc.add(HomeSavedConfigurationSelected(configuration));
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const GameSetupPage()),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar configuración'),
        content: Text(
          '¿Eliminar «${configuration.game.displayName}» de las configuraciones guardadas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<HomeBloc>().add(
        HomeSavedConfigurationDeleted(configuration),
      );
    }
  }
}
