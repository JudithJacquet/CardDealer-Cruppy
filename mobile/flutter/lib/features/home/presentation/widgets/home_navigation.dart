import 'package:material_ui/material_ui.dart';

enum _Destination {
  home('Inicio', Icons.home_outlined),
  games('Partidas', Icons.style_outlined),
  device('Equipo', Icons.devices_other_outlined),
  settings('Ajustes', Icons.settings_outlined);

  const _Destination(this.label, this.icon);

  final String label;
  final IconData icon;

  bool get isAvailable => this != settings;
}

class HomeNavigationBar extends StatelessWidget {
  const HomeNavigationBar({
    required this.selectedIndex,
    required this.onSelect,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelect,
        backgroundColor: colors.surfaceContainerLow,
        indicatorColor: colors.primary,
        elevation: 0,
        height: 72,
        destinations: [
          for (final destination in _Destination.values)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.icon, color: colors.onPrimary),
              enabled: destination.isAvailable,
              label: destination.label,
              tooltip: destination.isAvailable
                  ? null
                  : '${destination.label} · Próximamente',
            ),
        ],
      ),
    );
  }
}

class HomeNavigationRail extends StatelessWidget {
  const HomeNavigationRail({
    required this.selectedIndex,
    required this.onSelect,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: colors.outlineVariant)),
      ),
      child: NavigationRail(
        backgroundColor: colors.surfaceContainerLow,
        indicatorColor: colors.primary,
        labelType: NavigationRailLabelType.all,
        minWidth: 88,
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelect,
        scrollable: true,
        destinations: [
          for (final destination in _Destination.values)
            NavigationRailDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.icon, color: colors.onPrimary),
              label: Text(destination.label),
              disabled: !destination.isAvailable,
            ),
        ],
      ),
    );
  }
}
