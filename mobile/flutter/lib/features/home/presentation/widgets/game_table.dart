import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/card_dealer_theme.dart';

typedef GameTableSeat = ({
  int number,
  String name,
  int delivered,
  bool selected,
  bool receiving,
});

class GameTable extends StatelessWidget {
  const GameTable({
    required this.seats,
    required this.deckStatus,
    required this.deckDetail,
    required this.operating,
    required this.hasError,
    required this.onSeatPressed,
    super.key,
  });

  final List<GameTableSeat> seats;
  final String deckStatus;
  final String? deckDetail;
  final bool operating;
  final bool hasError;
  final ValueChanged<int>? onSeatPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = MediaQuery.sizeOf(context).shortestSide >= 600;
        final width = wide
            ? constraints.maxWidth
            : math.min(constraints.maxWidth, 390.0);
        final seatWidth = math.min(width * 0.31, wide ? 156.0 : 114.0);
        final seatHeight = math.max(
          68.0,
          MediaQuery.textScalerOf(context).scale(14) * 3 + 25,
        );
        final height = math.max(wide ? 330.0 : 390.0, seatHeight * 5.6);
        final ovalInsetX = seatWidth * 0.26;
        final ovalInsetY = seatHeight * 0.32;
        final ovalRadius = Radius.elliptical(
          (width - ovalInsetX * 2) / 2,
          (height - ovalInsetY * 2) / 2,
        );

        return Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  left: ovalInsetX,
                  right: ovalInsetX,
                  top: ovalInsetY,
                  bottom: ovalInsetY,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: CardDealerTheme.featureGradient,
                      borderRadius: BorderRadius.all(ovalRadius),
                      border: Border.all(
                        color: colors.primary.withAlpha(100),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shadow.withAlpha(68),
                          blurRadius: 28,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: math.min(250.0, width - seatWidth * 2),
                  child: _Deck(
                    status: deckStatus,
                    detail: deckDetail,
                    operating: operating,
                    hasError: hasError,
                  ),
                ),
                for (var index = 0; index < seats.length; index++)
                  _positionSeat(index, width, height, seatWidth, seatHeight),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _positionSeat(
    int index,
    double width,
    double height,
    double seatWidth,
    double seatHeight,
  ) {
    final seat = seats[index];
    final angle = math.pi * 2 * index / seats.length - math.pi / 2;
    final paired = seats.length > 6;
    final rows = (seats.length + 1) ~/ 2;
    final row = index < rows ? index : seats.length - index - 1;
    final fraction = row / (rows - 1);
    final inset = 0.16 * (2 * fraction - 1).abs();
    return Positioned(
      left:
          (paired
              ? (index < rows ? 1 - inset : inset)
              : (1 + math.cos(angle)) / 2) *
          (width - seatWidth),
      top:
          (paired ? fraction : (1 + math.sin(angle)) / 2) *
          (height - seatHeight),
      width: seatWidth,
      height: seatHeight,
      child: _Seat(
        seat: seat,
        onPressed: onSeatPressed == null
            ? null
            : () => onSeatPressed!(seat.number),
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({required this.seat, required this.onPressed});

  final GameTableSeat seat;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = seat.receiving
        ? colors.secondary
        : seat.selected
        ? colors.primary
        : colors.outlineVariant;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(
        color: accent,
        width: seat.receiving || seat.selected ? 2 : 1,
      ),
    );
    return Semantics(
      label: '${seat.name}, ${seat.delivered} cartas entregadas',
      selected: seat.selected,
      child: Material(
        color: seat.selected ? colors.primaryContainer : colors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          customBorder: shape,
          overlayColor: CardDealerTheme.interactionOverlay,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    seat.name,
                    style: theme.textTheme.labelLarge,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        seat.selected
                            ? Icons.check_circle_outline
                            : Icons.style_outlined,
                        size: 14,
                        color: seat.selected || seat.receiving
                            ? accent
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          seat.delivered.toString(),
                          style: theme.textTheme.labelMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Deck extends StatelessWidget {
  const _Deck({
    required this.status,
    required this.detail,
    required this.operating,
    required this.hasError,
  });

  final String status;
  final String? detail;
  final bool operating;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = hasError ? colors.error : colors.secondary;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.style_outlined, color: accent, size: 36),
        const SizedBox(height: 6),
        Text(
          'Mazo de robo',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: operating || hasError ? accent : colors.onSurfaceVariant,
            ),
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 4),
          Text(
            detail!,
            style: theme.textTheme.labelMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
