import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/card_dealer_theme.dart';
import '../../../../app/widgets/cruppy_layout.dart';
import '../../bloc/home_bloc.dart';
import '../../models/device_diagnostics.dart';
import '../../models/game_session.dart';

class GameDeviceStatus extends StatelessWidget {
  const GameDeviceStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Estado del dispositivo', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          BlocSelector<HomeBloc, HomeState, HomeDeviceStatus>(
            selector: (state) => state.deviceStatus,
            builder: (context, status) => HomeConnectionBadge(status: status),
          ),
          const SizedBox(height: 8),
          Text('La ejecución es simulada.', style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class ActiveGameCard extends StatelessWidget {
  const ActiveGameCard({
    required this.session,
    required this.onPressed,
    super.key,
  });

  final GameSession session;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Partida en curso', style: theme.textTheme.labelMedium),
          Text(session.name, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.play_arrow_outlined),
            label: const Text('Retomar partida'),
          ),
        ],
      ),
    );
  }
}

class HomeConnectionBadge extends StatelessWidget {
  const HomeConnectionBadge({
    required this.status,
    this.disconnectedLabel = 'Sin conexión',
    super.key,
  });

  final HomeDeviceStatus status;
  final String disconnectedLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (label, icon, background, foreground) = switch (status) {
      HomeDeviceStatus.disconnected => (
        disconnectedLabel,
        Icons.link_off_outlined,
        colors.surface,
        colors.onSurfaceVariant,
      ),
      HomeDeviceStatus.searching => (
        'Buscando…',
        Icons.search_outlined,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      HomeDeviceStatus.connected => (
        'Conectado',
        Icons.link_outlined,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: colors.outlineVariant),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: foreground),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeGameCard extends StatelessWidget {
  const HomeGameCard({required this.onPrepare, super.key});

  final VoidCallback onPrepare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return CruppySurface(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Nueva partida',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ExcludeSemantics(
                child: Icon(
                  Icons.style_outlined,
                  color: colors.secondary,
                  size: 48,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Elegí UNO, Truco o Póker y prepará el reparto.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onPrepare,
            icon: const Icon(Icons.arrow_forward, size: 20),
            label: const Text('Preparar partida'),
          ),
        ],
      ),
    );
  }
}

class HomeDiagnosticsCard extends StatelessWidget {
  const HomeDiagnosticsCard({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocSelector<HomeBloc, HomeState, DiagnosticSummary>(
      selector: (state) => state.diagnostics.summary,
      builder: (context, summary) => Card(
        margin: EdgeInsets.zero,
        color: theme.colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          overlayColor: CardDealerTheme.interactionOverlay,
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.monitor_heart_outlined,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Diagnóstico · ${summary.label}',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.description,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
