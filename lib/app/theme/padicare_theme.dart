import 'package:material_ui/material_ui.dart';

/// Palet identitas PadiCare: hijau pertanian + aksen teal teknologi AI.
@immutable
class PadiCarePalette extends ThemeExtension<PadiCarePalette> {
  const PadiCarePalette({
    required this.scaffold,
    required this.cardBorder,
    required this.heroGradient,
    required this.brandGradient,
    required this.aiAccent,
    required this.aiSoft,
    required this.harvest,
    required this.harvestSoft,
    required this.accepted,
    required this.unsure,
    required this.foreign,
    required this.notLeaf,
    required this.navBar,
    required this.navBorder,
    required this.navShadow,
    required this.navActivePill,
    required this.heroOnColor,
  });

  final Color scaffold;
  final Color cardBorder;
  final List<Color> heroGradient;
  final List<Color> brandGradient;
  final Color aiAccent;
  final Color aiSoft;
  final Color harvest;
  final Color harvestSoft;
  final Color accepted;
  final Color unsure;
  final Color foreign;
  final Color notLeaf;
  final Color navBar;
  final Color navBorder;
  final Color navShadow;
  final Color navActivePill;
  final Color heroOnColor;

  static const light = PadiCarePalette(
    scaffold: Color(0xFFF2F8F0),
    cardBorder: Color(0xFFDCEADB),
    heroGradient: [Color(0xFF14532D), Color(0xFF15803D), Color(0xFF0F766E)],
    brandGradient: [Color(0xFF15803D), Color(0xFF0F766E)],
    aiAccent: Color(0xFF0D9488),
    aiSoft: Color(0xFFD6F5F0),
    harvest: Color(0xFFB45309),
    harvestSoft: Color(0xFFFEF3C7),
    accepted: Color(0xFF15803D),
    unsure: Color(0xFFB45309),
    foreign: Color(0xFFC2410C),
    notLeaf: Color(0xFF475569),
    navBar: Color(0xFFFFFFFF),
    navBorder: Color(0xFFD6E6D8),
    navShadow: Color(0x2410281C),
    navActivePill: Color(0xFFDCFCE7),
    heroOnColor: Color(0xFFFFFFFF),
  );

  static const dark = PadiCarePalette(
    scaffold: Color(0xFF09110D),
    cardBorder: Color(0xFF24382C),
    heroGradient: [Color(0xFF0E3B24), Color(0xFF14603A), Color(0xFF0D5C58)],
    brandGradient: [Color(0xFF1E9E5A), Color(0xFF14B8A6)],
    aiAccent: Color(0xFF2DD4BF),
    aiSoft: Color(0xFF113E3A),
    harvest: Color(0xFFFBBF24),
    harvestSoft: Color(0xFF4A3208),
    accepted: Color(0xFF4ADE80),
    unsure: Color(0xFFFBBF24),
    foreign: Color(0xFFFB923C),
    notLeaf: Color(0xFF94A3B8),
    navBar: Color(0xFF101C16),
    navBorder: Color(0xFF264232),
    navShadow: Color(0x66000000),
    navActivePill: Color(0xFF1A3A29),
    heroOnColor: Color(0xFFFFFFFF),
  );

  @override
  PadiCarePalette copyWith({
    Color? scaffold,
    Color? cardBorder,
    List<Color>? heroGradient,
    List<Color>? brandGradient,
    Color? aiAccent,
    Color? aiSoft,
    Color? harvest,
    Color? harvestSoft,
    Color? accepted,
    Color? unsure,
    Color? foreign,
    Color? notLeaf,
    Color? navBar,
    Color? navBorder,
    Color? navShadow,
    Color? navActivePill,
    Color? heroOnColor,
  }) {
    return PadiCarePalette(
      scaffold: scaffold ?? this.scaffold,
      cardBorder: cardBorder ?? this.cardBorder,
      heroGradient: heroGradient ?? this.heroGradient,
      brandGradient: brandGradient ?? this.brandGradient,
      aiAccent: aiAccent ?? this.aiAccent,
      aiSoft: aiSoft ?? this.aiSoft,
      harvest: harvest ?? this.harvest,
      harvestSoft: harvestSoft ?? this.harvestSoft,
      accepted: accepted ?? this.accepted,
      unsure: unsure ?? this.unsure,
      foreign: foreign ?? this.foreign,
      notLeaf: notLeaf ?? this.notLeaf,
      navBar: navBar ?? this.navBar,
      navBorder: navBorder ?? this.navBorder,
      navShadow: navShadow ?? this.navShadow,
      navActivePill: navActivePill ?? this.navActivePill,
      heroOnColor: heroOnColor ?? this.heroOnColor,
    );
  }

  @override
  PadiCarePalette lerp(ThemeExtension<PadiCarePalette>? other, double t) {
    if (other is! PadiCarePalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    List<Color> mixList(List<Color> a, List<Color> b) => [
      for (var i = 0; i < a.length && i < b.length; i++) mix(a[i], b[i]),
    ];
    return PadiCarePalette(
      scaffold: mix(scaffold, other.scaffold),
      cardBorder: mix(cardBorder, other.cardBorder),
      heroGradient: mixList(heroGradient, other.heroGradient),
      brandGradient: mixList(brandGradient, other.brandGradient),
      aiAccent: mix(aiAccent, other.aiAccent),
      aiSoft: mix(aiSoft, other.aiSoft),
      harvest: mix(harvest, other.harvest),
      harvestSoft: mix(harvestSoft, other.harvestSoft),
      accepted: mix(accepted, other.accepted),
      unsure: mix(unsure, other.unsure),
      foreign: mix(foreign, other.foreign),
      notLeaf: mix(notLeaf, other.notLeaf),
      navBar: mix(navBar, other.navBar),
      navBorder: mix(navBorder, other.navBorder),
      navShadow: mix(navShadow, other.navShadow),
      navActivePill: mix(navActivePill, other.navActivePill),
      heroOnColor: mix(heroOnColor, other.heroOnColor),
    );
  }
}

extension PadiThemeContext on BuildContext {
  PadiCarePalette get padi =>
      Theme.of(this).extension<PadiCarePalette>() ?? PadiCarePalette.light;
}

/// Identitas visual PadiCare: hijau daun yang tenang, aksen teal AI,
/// dan aksen panen (emas) untuk peringatan.
class PadiCareTheme {
  const PadiCareTheme._();

  static const fontFamily = 'PlusJakartaSans';

  static ThemeData light() {
    const palette = PadiCarePalette.light;
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF15803D),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFDCFCE7),
      onPrimaryContainer: Color(0xFF14532D),
      secondary: Color(0xFF0F766E),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFCCFBF1),
      onSecondaryContainer: Color(0xFF134E4A),
      tertiary: Color(0xFFB45309),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFEF3C7),
      onTertiaryContainer: Color(0xFF78350F),
      error: Color(0xFFDC2626),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF991B1B),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF10241A),
      surfaceDim: Color(0xFFD8E5D9),
      surfaceBright: Color(0xFFFBFDF9),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF6FBF4),
      surfaceContainer: Color(0xFFF0F7EE),
      surfaceContainerHigh: Color(0xFFE9F2E7),
      surfaceContainerHighest: Color(0xFFE1ECDF),
      onSurfaceVariant: Color(0xFF456052),
      outline: Color(0xFF7C9A89),
      outlineVariant: Color(0xFFD3E2D8),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFF1B2E24),
      onInverseSurface: Color(0xFFECF7EF),
      inversePrimary: Color(0xFF86EFAC),
      surfaceTint: Color(0xFF15803D),
    );
    return _build(scheme: scheme, palette: palette, scaffold: palette.scaffold);
  }

  static ThemeData dark() {
    const palette = PadiCarePalette.dark;
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF4ADE80),
      onPrimary: Color(0xFF052E16),
      primaryContainer: Color(0xFF14532D),
      onPrimaryContainer: Color(0xFFBBF7D0),
      secondary: Color(0xFF2DD4BF),
      onSecondary: Color(0xFF042F2E),
      secondaryContainer: Color(0xFF115E59),
      onSecondaryContainer: Color(0xFFCCFBF1),
      tertiary: Color(0xFFFBBF24),
      onTertiary: Color(0xFF451A03),
      tertiaryContainer: Color(0xFF78350F),
      onTertiaryContainer: Color(0xFFFDE68A),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF7F1D1D),
      onErrorContainer: Color(0xFFFECACA),
      surface: Color(0xFF132019),
      onSurface: Color(0xFFE6F3E9),
      surfaceDim: Color(0xFF09110D),
      surfaceBright: Color(0xFF24382C),
      surfaceContainerLowest: Color(0xFF060C09),
      surfaceContainerLow: Color(0xFF0F1A14),
      surfaceContainer: Color(0xFF14241C),
      surfaceContainerHigh: Color(0xFF1A2E23),
      surfaceContainerHighest: Color(0xFF21382B),
      onSurfaceVariant: Color(0xFFA7C4B0),
      outline: Color(0xFF6B8A79),
      outlineVariant: Color(0xFF2B4636),
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: Color(0xFFE6F3E9),
      onInverseSurface: Color(0xFF132019),
      inversePrimary: Color(0xFF15803D),
      surfaceTint: Color(0xFF4ADE80),
    );
    return _build(scheme: scheme, palette: palette, scaffold: palette.scaffold);
  }

  static ThemeData _build({
    required ColorScheme scheme,
    required PadiCarePalette palette,
    required Color scaffold,
  }) {
    final baseText =
        Typography.material2021(
          platform: TargetPlatform.android,
          colorScheme: scheme,
        ).black.apply(
          fontFamily: fontFamily,
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );
    final text = baseText.copyWith(
      displaySmall: baseText.displaySmall?.copyWith(
        fontSize: 34,
        height: 1.12,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontSize: 27,
        height: 1.18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontSize: 22,
        height: 1.22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontSize: 19,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.3,
        fontWeight: FontWeight.w700,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontSize: 14.5,
        height: 1.35,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        fontSize: 14.5,
        height: 1.5,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        fontSize: 12.5,
        height: 1.45,
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontSize: 15,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0,
      ),
      labelMedium: baseText.labelMedium?.copyWith(
        fontSize: 12.5,
        height: 1.2,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: baseText.labelSmall?.copyWith(
        fontSize: 11.5,
        height: 1.2,
        fontWeight: FontWeight.w600,
      ),
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: scheme.outlineVariant, width: 1.2),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: text,
      primaryTextTheme: text,
      extensions: [palette],
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        surfaceTintColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 62,
        titleSpacing: 16,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.cardBorder),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: text.labelLarge,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          disabledBackgroundColor: scheme.onSurface.withValues(alpha: 0.12),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.42),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: text.labelLarge,
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary.withValues(alpha: 0.38)),
          disabledForegroundColor: scheme.onSurface.withValues(alpha: 0.4),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.8),
        ),
        disabledBorder: inputBorder.copyWith(
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.6),
          ),
        ),
        labelStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        floatingLabelStyle: text.labelMedium?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w700,
        ),
        hintStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.72),
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        helperStyle: text.bodySmall,
        errorStyle: text.bodySmall?.copyWith(
          color: scheme.error,
          fontWeight: FontWeight.w600,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        disabledColor: scheme.surfaceContainerHigh,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: text.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: text.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        showCheckmark: true,
        checkmarkColor: scheme.primary,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          textStyle: WidgetStatePropertyAll(
            text.labelMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primaryContainer
                : scheme.surface,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : scheme.outlineVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 4,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        dragHandleColor: scheme.outlineVariant,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
        subtitleTextStyle: text.bodySmall,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SoftPageTransitionsBuilder(),
          TargetPlatform.iOS: _SoftPageTransitionsBuilder(),
          TargetPlatform.macOS: _SoftPageTransitionsBuilder(),
          TargetPlatform.windows: _SoftPageTransitionsBuilder(),
          TargetPlatform.linux: _SoftPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Transisi halaman ringan: fade + geser halus ke atas.
class _SoftPageTransitionsBuilder extends PageTransitionsBuilder {
  const _SoftPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.035),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
