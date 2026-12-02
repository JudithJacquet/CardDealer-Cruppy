import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

abstract final class CardDealerColors {
  static const black = Color(0xFF09090B);
  static const background = Color(0xFF211A2C);
  static const backgroundSecondary = Color(0xFF292137);
  static const card = Color(0xFF352A49);
  static const elevatedCard = Color(0xFF423454);
  static const border = Color(0xFF554765);
  static const lilac = Color(0xFFB58CFF);
  static const lilacLight = Color(0xFFD5C2FF);
  static const pink = Color(0xFFFF77C8);
  static const pinkSoft = Color(0xFFFFC1E5);
  static const text = Color(0xFFFFFFFF);
  static const textMuted = Color(0xFFD1C6DF);
}

abstract final class CardDealerTheme {
  static const systemUi = SystemUiOverlayStyle.light;
  static final interactionOverlay = _overlay(CardDealerColors.lilac);

  static const pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [CardDealerColors.backgroundSecondary, CardDealerColors.background],
  );
  static const _primaryActionGradient = LinearGradient(
    colors: [CardDealerColors.lilac, CardDealerColors.pink],
  );
  static final featureGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.alphaBlend(
        CardDealerColors.lilac.withAlpha(38),
        CardDealerColors.elevatedCard,
      ),
      Color.alphaBlend(
        CardDealerColors.pink.withAlpha(22),
        CardDealerColors.card,
      ),
    ],
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: CardDealerColors.lilac,
          brightness: Brightness.dark,
        ).copyWith(
          primary: CardDealerColors.lilac,
          onPrimary: CardDealerColors.background,
          primaryContainer: Color.alphaBlend(
            CardDealerColors.lilac.withAlpha(32),
            CardDealerColors.elevatedCard,
          ),
          onPrimaryContainer: CardDealerColors.lilacLight,
          secondary: CardDealerColors.pink,
          onSecondary: CardDealerColors.background,
          secondaryContainer: Color.alphaBlend(
            CardDealerColors.pink.withAlpha(34),
            CardDealerColors.elevatedCard,
          ),
          onSecondaryContainer: CardDealerColors.pinkSoft,
          surface: CardDealerColors.card,
          surfaceContainerLow: CardDealerColors.backgroundSecondary,
          surfaceContainerHigh: CardDealerColors.elevatedCard,
          onSurface: CardDealerColors.text,
          onSurfaceVariant: CardDealerColors.textMuted,
          outlineVariant: CardDealerColors.border,
        ),
    scaffoldBackgroundColor: CardDealerColors.background,
    splashFactory: InkRipple.splashFactory,
    splashColor: CardDealerColors.lilac.withAlpha(34),
    highlightColor: Colors.transparent,
    focusColor: CardDealerColors.lilac.withAlpha(48),
    hoverColor: CardDealerColors.lilac.withAlpha(20),
    textTheme:
        const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 38,
            height: 1.1,
            letterSpacing: -1.4,
            fontWeight: FontWeight.w700,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            height: 1.2,
            letterSpacing: -0.45,
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
          bodyMedium: TextStyle(fontSize: 14, height: 1.45),
          labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ).apply(
          bodyColor: CardDealerColors.text,
          displayColor: CardDealerColors.text,
        ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: CardDealerColors.lilac,
        foregroundColor: CardDealerColors.background,
        disabledBackgroundColor: CardDealerColors.border,
        disabledForegroundColor: CardDealerColors.textMuted,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        backgroundBuilder: (_, states, child) {
          if (states.contains(WidgetState.disabled)) {
            return child ?? const SizedBox.shrink();
          }
          return Ink(
            decoration: const BoxDecoration(gradient: _primaryActionGradient),
            child: child,
          );
        },
      ).copyWith(overlayColor: _overlay(CardDealerColors.background)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: CardDealerColors.text,
        iconColor: CardDealerColors.pink,
        disabledForegroundColor: CardDealerColors.textMuted,
        disabledIconColor: CardDealerColors.textMuted,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: CardDealerColors.border),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ).copyWith(overlayColor: interactionOverlay),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(overlayColor: interactionOverlay),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(overlayColor: interactionOverlay),
    ),
    navigationBarTheme: NavigationBarThemeData(
      overlayColor: interactionOverlay,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: CardDealerColors.lilac,
      selectionColor: CardDealerColors.lilac.withAlpha(64),
      selectionHandleColor: CardDealerColors.lilac,
    ),
    chipTheme: ChipThemeData(
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return BorderSide(color: CardDealerColors.border.withAlpha(160));
        }
        return BorderSide(
          color: states.contains(WidgetState.selected)
              ? CardDealerColors.lilac
              : CardDealerColors.border,
        );
      }),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: CardDealerColors.pink,
      linearTrackColor: CardDealerColors.border,
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: CardDealerColors.backgroundSecondary,
      foregroundColor: CardDealerColors.text,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
    ),
  );

  static WidgetStateProperty<Color?> _overlay(Color color) {
    return WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return Colors.transparent;
      if (states.contains(WidgetState.pressed)) return color.withAlpha(34);
      if (states.contains(WidgetState.focused)) return color.withAlpha(48);
      if (states.contains(WidgetState.hovered)) return color.withAlpha(20);
      return null;
    });
  }
}
