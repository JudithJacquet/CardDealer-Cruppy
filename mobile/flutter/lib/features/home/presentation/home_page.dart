import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/branding/cruppy_mark.dart';
import '../../../app/widgets/cruppy_layout.dart';
import '../../equipment/presentation/equipment_page.dart';
import '../../equipment/presentation/device_diagnostics_page.dart';
import '../bloc/home_bloc.dart';
import '../models/game_session.dart';
import 'current_game_page.dart';
import 'game_setup_page.dart';
import 'games_page.dart';
import 'widgets/home_cards.dart';
import 'widgets/home_navigation.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _selectDestination(int index) {
    if (index < 0 || index > 2 || index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        final isTablet = MediaQuery.sizeOf(context).shortestSide >= 600;
        final useRail = isTablet && viewport.maxWidth >= 960;
        return Scaffold(
          bottomNavigationBar: useRail
              ? null
              : HomeNavigationBar(
                  selectedIndex: _selectedIndex,
                  onSelect: _selectDestination,
                ),
          body: CruppyBackdrop(
            child: SafeArea(
              bottom: useRail,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (useRail)
                    HomeNavigationRail(
                      selectedIndex: _selectedIndex,
                      onSelect: _selectDestination,
                    ),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: const [
                        _HomeContent(),
                        GamesPage(),
                        EquipmentPage(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 912),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          children: [
            const _HomeHeader(),
            const SizedBox(height: 32),
            Semantics(
              header: true,
              child: Text(
                'Tu mesa empieza acá',
                style: theme.textTheme.headlineLarge,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Prepará una partida y dejá que Cruppy haga el resto',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            CruppySplit(
              main: BlocSelector<HomeBloc, HomeState, GameSession?>(
                selector: (state) => state.currentSession,
                builder: (context, session) => session != null
                    ? ActiveGameCard(
                        session: session,
                        onPressed: () => Navigator.of(
                          context,
                        ).push<void>(CurrentGamePage.route()),
                      )
                    : HomeGameCard(
                        onPrepare: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => const GameSetupPage(),
                          ),
                        ),
                      ),
              ),
              aside: HomeDiagnosticsCard(
                onOpen: () => Navigator.of(
                  context,
                ).push<void>(DeviceDiagnosticsPage.route()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: const Center(child: CruppyMark(size: 30)),
            ),
            const SizedBox(width: 8),
            Text(cruppyName, style: theme.textTheme.titleLarge),
          ],
        ),
        BlocSelector<HomeBloc, HomeState, HomeDeviceStatus>(
          selector: (state) => state.deviceStatus,
          builder: (context, status) => Tooltip(
            message: 'Conexión simulada',
            child: HomeConnectionBadge(status: status),
          ),
        ),
      ],
    );
  }
}
