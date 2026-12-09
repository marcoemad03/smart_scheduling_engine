import 'package:flutter/material.dart';

/// Bundled font (assets/fonts/Cairo.ttf, SIL OFL). Covers Arabic and Latin.
const String kAppFontFamily = 'Cairo';

/// Layout constants shared by every screen (4-pt grid).
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  /// Widest comfortable content column on desktop / wide web.
  static const double contentMaxWidth = 1120;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
}

/// Semantic colors that Material's [ColorScheme] has no slot for. Widgets read
/// them through [AppColors.of] so light and dark stay in sync.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.night,
    required this.nightContainer,
  });

  final Color success, onSuccess, successContainer;
  final Color warning, onWarning, warningContainer;
  final Color info, onInfo, infoContainer;

  /// Overnight shifts.
  final Color night, nightContainer;

  static AppColors of(BuildContext context) {
    final ext = Theme.of(context).extension<AppColors>();
    assert(ext != null, 'AppColors missing: build the theme with AppTheme.');
    return ext!;
  }

  static const light = AppColors(
    success: Color(0xFF166A40),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFDDF3E6),
    warning: Color(0xFF9A5B00),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFF0D5),
    info: Color(0xFF1F5FBF),
    onInfo: Color(0xFFFFFFFF),
    infoContainer: Color(0xFFDCE8FA),
    night: Color(0xFF4F54B8),
    nightContainer: Color(0xFFE3E4FA),
  );

  static const dark = AppColors(
    success: Color(0xFF6FD39B),
    onSuccess: Color(0xFF00391E),
    successContainer: Color(0xFF12452B),
    warning: Color(0xFFFFB84D),
    onWarning: Color(0xFF3F2500),
    warningContainer: Color(0xFF4A3000),
    info: Color(0xFF8DB8FF),
    onInfo: Color(0xFF002B63),
    infoContainer: Color(0xFF173B6B),
    night: Color(0xFFB4B7FF),
    nightContainer: Color(0xFF2E3170),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? night,
    Color? nightContainer,
  }) {
    return AppColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      night: night ?? this.night,
      nightContainer: nightContainer ?? this.nightContainer,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      success: l(success, other.success),
      onSuccess: l(onSuccess, other.onSuccess),
      successContainer: l(successContainer, other.successContainer),
      warning: l(warning, other.warning),
      onWarning: l(onWarning, other.onWarning),
      warningContainer: l(warningContainer, other.warningContainer),
      info: l(info, other.info),
      onInfo: l(onInfo, other.onInfo),
      infoContainer: l(infoContainer, other.infoContainer),
      night: l(night, other.night),
      nightContainer: l(nightContainer, other.nightContainer),
    );
  }
}

/// Hand-authored palettes (no seed): calm teal for a clinical-but-friendly
/// feel. Every foreground/background pair below is >= 4.5:1.
class AppTheme {
  static const _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0E7C86),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD3F0F2),
    onPrimaryContainer: Color(0xFF00363B),
    secondary: Color(0xFF42606B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDCE9EE),
    onSecondaryContainer: Color(0xFF0E2A33),
    tertiary: Color(0xFF4F54B8),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFE3E4FA),
    onTertiaryContainer: Color(0xFF16195C),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF15222A),
    onSurfaceVariant: Color(0xFF4A5A63),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F8FA),
    surfaceContainer: Color(0xFFEFF3F6),
    surfaceContainerHigh: Color(0xFFE8EEF2),
    surfaceContainerHighest: Color(0xFFE1E8ED),
    outline: Color(0xFF6F7F88),
    outlineVariant: Color(0xFFD5DEE3),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF26343B),
    onInverseSurface: Color(0xFFEFF3F6),
    inversePrimary: Color(0xFF6FD3DC),
  );

  static const _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF6FD3DC),
    onPrimary: Color(0xFF00363B),
    primaryContainer: Color(0xFF0B4F56),
    onPrimaryContainer: Color(0xFFD3F0F2),
    secondary: Color(0xFFB4CBD4),
    onSecondary: Color(0xFF1D343D),
    secondaryContainer: Color(0xFF2C4651),
    onSecondaryContainer: Color(0xFFDCE9EE),
    tertiary: Color(0xFFB4B7FF),
    onTertiary: Color(0xFF22267A),
    tertiaryContainer: Color(0xFF383C93),
    onTertiaryContainer: Color(0xFFE3E4FA),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF111B20),
    onSurface: Color(0xFFE2EAEE),
    onSurfaceVariant: Color(0xFFB2C0C7),
    surfaceContainerLowest: Color(0xFF0B1317),
    surfaceContainerLow: Color(0xFF151F25),
    surfaceContainer: Color(0xFF19252B),
    surfaceContainerHigh: Color(0xFF202D34),
    surfaceContainerHighest: Color(0xFF2A3840),
    outline: Color(0xFF8A9AA3),
    outlineVariant: Color(0xFF34444D),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFE2EAEE),
    onInverseSurface: Color(0xFF26343B),
    inversePrimary: Color(0xFF0E7C86),
  );

  static final ThemeData light = _build(_lightScheme, AppColors.light);
  static final ThemeData dark = _build(_darkScheme, AppColors.dark);

  static ThemeData _build(ColorScheme c, AppColors extra) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: c,
      fontFamily: kAppFontFamily,
      extensions: [extra],
    );

    RoundedRectangleBorder shape(double r, {BorderSide? side}) =>
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r),
          side: side ?? BorderSide.none,
        );

    final text = base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium
          ?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
      titleLarge: base.textTheme.titleLarge
          ?.copyWith(fontWeight: FontWeight.w700, height: 1.3),
      titleMedium: base.textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
      titleSmall: base.textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w600, height: 1.35),
      bodyLarge: base.textTheme.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.5),
      bodySmall: base.textTheme.bodySmall?.copyWith(height: 1.45),
      labelLarge:
          base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      scaffoldBackgroundColor: c.surfaceContainerLow,
      textTheme: text,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: DividerThemeData(color: c.outlineVariant, space: 1),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: c.surface,
        foregroundColor: c.onSurface,
        surfaceTintColor: Colors.transparent,
        shape: Border(bottom: BorderSide(color: c.outlineVariant)),
        titleTextStyle: text.titleLarge?.copyWith(color: c.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape(AppRadius.lg, side: BorderSide(color: c.outlineVariant)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surfaceContainerLow,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: c.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: shape(AppRadius.md),
          textStyle: text.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 44),
          shape: shape(AppRadius.md),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: shape(AppRadius.md),
          side: BorderSide(color: c.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          shape: shape(AppRadius.md),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(44, 44)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        shape: shape(AppRadius.lg),
        elevation: 2,
      ),
      chipTheme: ChipThemeData(
        shape: shape(AppRadius.sm, side: BorderSide(color: c.outlineVariant)),
        side: BorderSide(color: c.outlineVariant),
        labelStyle: text.labelMedium,
        backgroundColor: c.surface,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape(AppRadius.xl),
        titleTextStyle: text.titleLarge?.copyWith(color: c.onSurface),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: shape(AppRadius.md),
        backgroundColor: c.inverseSurface,
        contentTextStyle:
            text.bodyMedium?.copyWith(color: c.onInverseSurface),
        actionTextColor: c.inversePrimary,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.primaryContainer,
        labelTextStyle: WidgetStatePropertyAll(
            text.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
      ),
      listTileTheme: ListTileThemeData(
        shape: shape(AppRadius.md),
        iconColor: c.onSurfaceVariant,
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: text.labelLarge,
        dividerColor: c.outlineVariant,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: const Size(48, 44),
          shape: shape(AppRadius.md),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: c.inverseSurface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        textStyle: text.bodySmall?.copyWith(color: c.onInverseSurface),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape(AppRadius.md, side: BorderSide(color: c.outlineVariant)),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(c.surfaceContainer),
        headingTextStyle:
            text.labelLarge?.copyWith(color: c.onSurfaceVariant),
      ),
    );
  }
}
