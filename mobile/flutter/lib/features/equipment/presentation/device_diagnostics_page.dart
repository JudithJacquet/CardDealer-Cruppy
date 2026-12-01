import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/card_dealer_theme.dart';
import '../../../app/widgets/cruppy_layout.dart';
import '../../home/bloc/home_bloc.dart';
import '../../home/models/device_diagnostics.dart';
import '../../home/presentation/widgets/home_cards.dart';

class DeviceDiagnosticsPage extends StatelessWidget {
  const DeviceDiagnosticsPage({super.key});

  static Route<void> route() =>
      MaterialPageRoute<void>(builder: (_) => const DeviceDiagnosticsPage());

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final report = state.diagnostics;
        return CruppyFlowPage(
          title: 'Diagnóstico',
          children: [
            CruppySurface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeConnectionBadge(status: state.deviceStatus),
                  const SizedBox(height: 8),
                  Text(
                    '${report.summary.label} · ${report.summary.description}',
                  ),
                  if (report.simulated) const Text('Conexión simulada'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _DiagnosticGrid(
              title: 'Sensores',
              report: report,
              actuators: false,
            ),
            const SizedBox(height: 16),
            _DiagnosticGrid(
              title: 'Actuadores',
              report: report,
              actuators: true,
            ),
          ],
        );
      },
    );
  }
}

class _DiagnosticGrid extends StatelessWidget {
  const _DiagnosticGrid({
    required this.title,
    required this.report,
    required this.actuators,
  });

  final String title;
  final DeviceDiagnostics report;
  final bool actuators;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final tablet = MediaQuery.sizeOf(context).shortestSide >= 600;
        final columns = tablet ? (constraints.maxWidth >= 720 ? 4 : 3) : 2;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
            const SizedBox(height: 8),
            GridView.count(
              primary: false,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: columns,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              children: [
                for (final component in DiagnosticComponent.values)
                  if (component.actuator == actuators)
                    _DiagnosticTile(
                      component: component,
                      status: report.statusOf(component),
                    ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _DiagnosticTile extends StatelessWidget {
  const _DiagnosticTile({required this.component, required this.status});

  final DiagnosticComponent component;
  final DiagnosticStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final icon = switch (component) {
      DiagnosticComponent.daokai1 ||
      DiagnosticComponent.daokai2 => Icons.sensors,
      DiagnosticComponent.tcrt5000 => Icons.visibility_outlined,
      DiagnosticComponent.as5600 => Icons.rotate_right,
      DiagnosticComponent.buzzer => Icons.volume_up_outlined,
      _ => Icons.settings_outlined,
    };
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        overlayColor: CardDealerTheme.interactionOverlay,
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(component.label),
            content: const Text(
              'Prueba no disponible por BLE. No hay resultados de una prueba real.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: theme.colorScheme.secondary),
              const SizedBox(height: 4),
              Flexible(
                child: Text(
                  component.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              Flexible(
                child: Text(
                  status.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
