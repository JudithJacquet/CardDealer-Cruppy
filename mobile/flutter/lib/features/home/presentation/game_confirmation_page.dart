import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/cruppy_layout.dart';
import '../bloc/home_bloc.dart';
import 'current_game_page.dart';
import 'widgets/game_widgets.dart';
import 'widgets/home_cards.dart';

class GameConfirmationPage extends StatelessWidget {
  const GameConfirmationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BlocConsumer<HomeBloc, HomeState>(
      listenWhen: (previous, current) =>
          previous.currentSession == null && current.currentSession != null,
      listener: (context, _) {
        if (ModalRoute.of(context)?.isCurrent != true) return;
        Navigator.of(context).pushAndRemoveUntil(
          CurrentGamePage.route(),
          (route) => route.isFirst,
        );
      },
      builder: (context, state) {
        return CruppyFlowPage(
          title: 'Confirmar partida',
          children: [
            Text(
              'Tu partida está lista',
              style: theme.textTheme.headlineLarge,
            ),
            const SizedBox(height: 20),
            CruppySplit(
              main: GameSummary(configuration: state.draft, featured: true),
              aside: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const GameDeviceStatus(),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: state.canContinue
                        ? () => context.read<HomeBloc>().add(
                            const HomeOperationConfirmed(),
                          )
                        : null,
                    icon: const Icon(Icons.play_arrow_outlined),
                    label: Text('Confirmar · ${state.operation.label}'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: const Text('Volver a editar'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
