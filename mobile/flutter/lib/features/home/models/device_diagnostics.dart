enum DiagnosticComponent {
  daokai1('DAOKAI 1'),
  daokai2('DAOKAI 2'),
  tcrt5000('TCRT5000'),
  as5600('AS5600'),
  dc1('Motor DC 1', actuator: true),
  dc2('Motor DC 2', actuator: true),
  dc3('Motor DC 3', actuator: true),
  dc4('Motor DC 4', actuator: true),
  stepper('NEMA 17 / TMC2209', actuator: true),
  buzzer('Buzzer', actuator: true);

  const DiagnosticComponent(this.label, {this.actuator = false});

  final String label;
  final bool actuator;
}

enum DiagnosticStatus {
  untested('Sin probar'),
  testing('Probando…'),
  ok('OK'),
  error('Error'),
  unavailable('No disponible'),
  simulation('Simulación');

  const DiagnosticStatus(this.label);
  final String label;
}

enum DiagnosticSummary {
  operational('Operativo', 'Todas las pruebas requeridas están confirmadas.'),
  warning('Advertencia', 'Hay un componente con error.'),
  disconnected('Desconectado', 'El hardware no se puede verificar.'),
  pending('Pendiente', 'Todavía faltan pruebas requeridas.'),
  simulation(
    'Simulación',
    'La conexión de demostración no verifica el hardware.',
  );

  const DiagnosticSummary(this.label, this.description);
  final String label;
  final String description;
}

class DeviceDiagnostics {
  const DeviceDiagnostics({
    required this.connected,
    required this.simulated,
    this.results = const {},
  });

  final bool connected;
  final bool simulated;
  final Map<DiagnosticComponent, DiagnosticStatus> results;

  DiagnosticStatus statusOf(DiagnosticComponent component) =>
      results[component] ?? DiagnosticStatus.unavailable;

  DiagnosticSummary get summary {
    if (!connected) return DiagnosticSummary.disconnected;
    if (simulated) return DiagnosticSummary.simulation;
    if (results.containsValue(DiagnosticStatus.error)) {
      return DiagnosticSummary.warning;
    }
    if (DiagnosticComponent.values.every(
      (item) => statusOf(item) == DiagnosticStatus.ok,
    )) {
      return DiagnosticSummary.operational;
    }
    return DiagnosticSummary.pending;
  }
}
