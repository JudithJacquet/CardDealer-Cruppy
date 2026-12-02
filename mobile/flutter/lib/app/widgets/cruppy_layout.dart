import 'package:material_ui/material_ui.dart';

import '../theme/card_dealer_theme.dart';

class CruppyBackdrop extends StatelessWidget {
  const CruppyBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion(
      value: CardDealerTheme.systemUi,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: CardDealerTheme.pageGradient),
        child: child,
      ),
    );
  }
}

class CruppySurface extends StatelessWidget {
  const CruppySurface({required this.child, this.featured = false, super.key});

  final Widget child;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(featured ? 24 : 16),
      decoration: BoxDecoration(
        color: colors.surface,
        gradient: featured ? CardDealerTheme.featureGradient : null,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withAlpha(featured ? 60 : 35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class CruppySplit extends StatelessWidget {
  const CruppySplit({required this.main, required this.aside, super.key});

  final Widget main;
  final Widget aside;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [main, const SizedBox(height: 16), aside],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: main),
            const SizedBox(width: 24),
            Expanded(flex: 2, child: aside),
          ],
        );
      },
    );
  }
}

class CruppyFlowPage extends StatelessWidget {
  const CruppyFlowPage({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: CruppyBackdrop(
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 912),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
