import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/branding/cruppy_mark.dart';
import '../../../app/widgets/cruppy_layout.dart';
import '../../home/bloc/home_bloc.dart';
import '../../home/models/dealer_device.dart';
import '../../home/models/game_session.dart';
import '../../home/presentation/widgets/home_cards.dart';
import 'device_diagnostics_page.dart';

class EquipmentPage extends StatelessWidget {
  const EquipmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        final device = state.connectedDevice;
        final session = state.currentSession;
        final String operationalStatus;
        if (device == null) {
          operationalStatus = 'Sin datos de operación';
        } else if (session?.isBusy == true) {
          operationalStatus = 'Ocupado · Simulación';
        } else if (session?.execution.phase == OperationPhase.failed) {
          operationalStatus = 'Error · Simulación';
        } else {
          operationalStatus = 'Disponible · Simulación';
        }

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 912),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                Text('Equipo', style: theme.textTheme.headlineLarge),
                const SizedBox(height: 8),
                Text(
                  'Conexión simulada · Diagnóstico: ${state.diagnostics.summary.label}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                CruppySplit(
                  main: _ConnectionCard(state: state),
                  aside: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DealerCard(
                        device: device,
                        operationalStatus: operationalStatus,
                      ),
                      if (device != null &&
                          (device.batteryPercentage != null ||
                              device.powerStatus != null)) ...[
                        const SizedBox(height: 16),
                        _PowerCard(device: device),
                      ],
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const DeviceDiagnosticsPage(),
                          ),
                        ),
                        icon: const Icon(Icons.monitor_heart_outlined),
                        label: const Text('Abrir diagnóstico'),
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

class _ConnectionCard extends StatelessWidget {
  const _ConnectionCard({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    final theme = Theme.of(context);
    final searching = state.deviceStatus == HomeDeviceStatus.searching;
    final device = state.connectedDevice;
    final results = state.discoveredDevices;
    return CruppySurface(
      featured: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Conexión', style: theme.textTheme.titleLarge),
              HomeConnectionBadge(
                status: state.deviceStatus,
                disconnectedLabel: 'Desconectado',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (device != null) ...[
            Text(device.name, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () =>
                  bloc.add(const HomeDeviceDisconnectionRequested()),
              icon: const Icon(Icons.link_off_outlined),
              label: const Text('Desconectar'),
            ),
          ] else ...[
            FilledButton.icon(
              onPressed: searching
                  ? null
                  : () => bloc.add(const HomeDeviceSearchRequested()),
              icon: const Icon(Icons.search_outlined),
              label: Text(
                searching ? 'Buscando dispositivos…' : 'Buscar dispositivos',
              ),
            ),
            if (searching) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(
                semanticsLabel: 'Búsqueda simulada',
              ),
            ] else if (state.deviceSearchFailed) ...[
              const SizedBox(height: 12),
              const Text('No se pudo completar la búsqueda.'),
            ] else if (results != null) ...[
              const SizedBox(height: 12),
              if (results.isEmpty)
                const Text('No se encontraron dispositivos.')
              else ...[
                Text(
                  'Dispositivos encontrados',
                  style: theme.textTheme.titleMedium,
                ),
                for (final result in results)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(result.name),
                    subtitle: const Text('Disponible para conectar'),
                    trailing: TextButton(
                      onPressed: () =>
                          bloc.add(HomeDeviceConnectionRequested(result.id)),
                      child: const Text('Conectar'),
                    ),
                  ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _DealerCard extends StatelessWidget {
  const _DealerCard({required this.device, required this.operationalStatus});

  final DealerDevice? device;
  final String operationalStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final model = device?.model;
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(cruppyName, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (model != null) Text('Modelo: $model'),
          Text('Firmware: ${device?.firmwareVersion ?? 'Sin datos'}'),
          Text('Estado operativo: $operationalStatus'),
        ],
      ),
    );
  }
}

class _PowerCard extends StatelessWidget {
  const _PowerCard({required this.device});

  final DealerDevice device;

  @override
  Widget build(BuildContext context) {
    final battery = device.batteryPercentage;
    final power = device.powerStatus;
    return CruppySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Alimentación', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (battery != null) Text('Batería: $battery %'),
          if (power != null) Text(power),
        ],
      ),
    );
  }
}
