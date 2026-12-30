import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Subtrack theme, ported 1:1 from the Stitch design system
/// (`../stitch_subtracker_subscription_manager/DESIGN.md` + screen mocks).
///
/// Light palette: exact token values from the Stitch export.
/// Dark palette: DESIGN.md prose spec (navy #0F172A / slate #1E293B) with an
/// M3-consistent tonal ramp built on Tailwind's slate scale, keeping the
/// brand indigo anchor (#4F46E5) for actions.
class AppTheme {
  const AppTheme._();

  static const seed = Color(0xFF4F46E5);

  // ------------------------------------------------------------- schemes --

  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF3525CD),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF4F46E5),
    onPrimaryContainer: Color(0xFFDAD7FF),
    secondary: Color(0xFF4648D4),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE1E0FF),
    onSecondaryContainer: Color(0xFF2F2EBE),
    tertiary: Color(0xFF00505F),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF006A7C),
    onTertiaryContainer: Color(0xFF93E8FF),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFF9F9FF),
    onSurface: Color(0xFF141B2B),
    onSurfaceVariant: Color(0xFF464555),
    surfaceDim: Color(0xFFD3DAEF),
    surfaceBright: Color(0xFFF9F9FF),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF1F3FF),
    surfaceContainer: Color(0xFFE9EDFF),
    surfaceContainerHigh: Color(0xFFE1E8FD),
    surfaceContainerHighest: Color(0xFFDCE2F7),
    outline: Color(0xFF777587),
    outlineVariant: Color(0xFFC7C4D8),
    inverseSurface: Color(0xFF293040),
    onInverseSurface: Color(0xFFEDF0FF),
    inversePrimary: Color(0xFFC3C0FF),
    surfaceTint: Color(0xFF4D44E3),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF6366F1),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF4F46E5),
    onPrimaryContainer: Color(0xFFE0E7FF),
    secondary: Color(0xFFC0C1FF),
    onSecondary: Color(0xFF1A1AA6),
    secondaryContainer: Color(0xFF4648D4),
    onSecondaryContainer: Color(0xFFE1E0FF),
    tertiary: Color(0xFF4CD7F6),
    onTertiary: Color(0xFF001F26),
    tertiaryContainer: Color(0xFF004E5C),
    onTertiaryContainer: Color(0xFF93E8FF),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF0F172A),
    onSurface: Color(0xFFF1F5F9),
    // Brighter than slate-400: secondary text must stay readable on the
    // navy surfaces (user feedback: dim gray read as "invisible" in dark).
    onSurfaceVariant: Color(0xFFB6C2D6),
    surfaceDim: Color(0xFF0B1120),
    surfaceBright: Color(0xFF334155),
    surfaceContainerLowest: Color(0xFF0B1120),
    surfaceContainerLow: Color(0xFF16203A),
    surfaceContainer: Color(0xFF1E293B),
    surfaceContainerHigh: Color(0xFF243049),
    surfaceContainerHighest: Color(0xFF2B3856),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0xFF334155),
    inverseSurface: Color(0xFFF1F5F9),
    onInverseSurface: Color(0xFF141B2B),
    inversePrimary: Color(0xFF3525CD),
    surfaceTint: Color(0xFF8B8AF8),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
  );

  // ---------------------------------------------------------- typography --

  /// DESIGN.md type scale, Inter (bundled — the app has no internet to fetch
  /// fonts at runtime).
  static TextTheme _textTheme(ColorScheme c) {
    const family = 'Inter';
    return TextTheme(
      // headline-lg 32/40 w700 -0.02em (mobile variant 24/32 handled by scale)
      headlineLarge: TextStyle(
        fontFamily: family,
        fontSize: 32,
        height: 40 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.64,
      ),
      // headline-md 24/32 w600
      headlineMedium: TextStyle(
        fontFamily: family,
        fontSize: 24,
        height: 32 / 24,
        fontWeight: FontWeight.w600,
      ),
      headlineSmall: TextStyle(
        fontFamily: family,
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
      ),
      // title-lg 20/28 w600
      titleLarge: TextStyle(
        fontFamily: family,
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        fontFamily: family,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
      ),
      titleSmall: TextStyle(
        fontFamily: family,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      // body-lg 16/24 w400
      bodyLarge: TextStyle(
        fontFamily: family,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
      ),
      // body-md 14/20 w400
      bodyMedium: TextStyle(
        fontFamily: family,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
      ),
      bodySmall: TextStyle(
        fontFamily: family,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
      ),
      // label-lg 14/20 w600 +0.1
      labelLarge: TextStyle(
        fontFamily: family,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      // label-md 12/16 w500
      labelMedium: TextStyle(
        fontFamily: family,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
      ),
      labelSmall: TextStyle(
        fontFamily: family,
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    ).apply(bodyColor: c.onSurface, displayColor: c.onSurface);
  }

  /// Currency figures align in columns (DESIGN.md: tabular figures).
  static const List<FontFeature> moneyFeatures = [FontFeature.tabularFigures()];

  // -------------------------------------------------------------- themes --

  static ThemeData light() => _base(lightScheme);
  static ThemeData dark() => _base(darkScheme);

  static ThemeData _base(ColorScheme c) {
    final text = _textTheme(c);
    final isDark = c.brightness == Brightness.dark;

    // Bare text needs a brighter indigo on navy than white-on-indigo buttons.
    final actionText = isDark ? c.secondary : c.primary;

    return ThemeData(
      useMaterial3: true,
      colorScheme: c,
      textTheme: text,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: c.surface,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      extensions: [isDark ? AppColors.dark : AppColors.light],

      appBarTheme: AppBarTheme(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: text.headlineMedium?.copyWith(color: c.primary),
        iconTheme: IconThemeData(color: c.onSurface),
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),

      popupMenuTheme: PopupMenuThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      // Subscription cards: 24px radius, level-1 soft shadow (DESIGN.md).
      cardTheme: CardThemeData(
        color: isDark ? c.surfaceContainer : c.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: isDark ? 0 : 1,
        shadowColor: const Color(0x1A000000),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),

      // Primary buttons: filled indigo, 48px height, 12px radius.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? c.primaryContainer : null,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: actionText,
          minimumSize: const Size(64, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
          side: BorderSide(color: c.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: actionText,
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: text.labelLarge,
        ),
      ),

      // Inputs: outlined, 12px radius, 2px focus border in primary.
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          // Dark outline alone is under 3:1 on sheets and dialogs.
          borderSide: BorderSide(
            color: isDark
                ? Color.lerp(c.outline, c.onSurfaceVariant, 0.25)!
                : c.outlineVariant,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: actionText, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c.error, width: 2),
        ),
        errorMaxLines: 2,
        labelStyle: text.bodyMedium?.copyWith(color: c.onSurfaceVariant),
        floatingLabelStyle: text.bodyMedium?.copyWith(color: actionText),
        hintStyle: text.bodyLarge?.copyWith(
          color: c.onSurfaceVariant.withValues(alpha: isDark ? 0.7 : 0.6),
        ),
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),

      // Bottom navigation: pill indicator like the mocks.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? c.surfaceContainerLow : c.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFF5B54E8),
        indicatorShape: const StadiumBorder(),
        height: 72,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? Colors.white
                : c.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium!.copyWith(
            letterSpacing: 0,
            color: states.contains(WidgetState.selected)
                ? actionText
                : c.onSurfaceVariant,
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: const Color(0xFF4F46E5),
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: c.outlineVariant),
        labelStyle: text.labelLarge?.copyWith(color: c.onSurface),
        backgroundColor: Colors.transparent,
        selectedColor: const Color(0xFF5B54E8),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),

      listTileTheme: ListTileThemeData(
        minVerticalPadding: 12,
        iconColor: c.onSurfaceVariant,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),

      dividerTheme: DividerThemeData(
        color: c.outlineVariant,
        space: 1,
        thickness: 1,
      ),

      // Bottom sheets: 32px top radius (DESIGN.md "Extra Large").
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? c.surfaceContainer : c.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        showDragHandle: true,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? c.surfaceContainer : c.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),

      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: c.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: c.onInverseSurface),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.white
              // Outline is too faint for a disabled thumb on navy.
              : (isDark ? c.onSurfaceVariant : c.outline),
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? const Color(0xFF4F46E5)
              : c.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.transparent
              : c.outlineVariant,
        ),
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          selectedBackgroundColor: const Color(0xFF5B54E8),
          selectedForegroundColor: Colors.white,
          textStyle: text.labelLarge,
          minimumSize: const Size(48, 48),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.primary,
        linearTrackColor: isDark
            ? c.surfaceContainerHighest
            : c.surfaceContainerHigh,
      ),
    );
  }
}

/// Functional colors from DESIGN.md that Material's scheme doesn't carry:
/// success (active subs), warning (upcoming renewals), urgency accents.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.success,
    required this.onSuccessContainer,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.urgent,
  });

  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color urgent;

  static const light = AppColors(
    success: Color(0xFF10B981),
    successContainer: Color(0xFFD1FAE5),
    onSuccessContainer: Color(0xFF065F46),
    warning: Color(0xFFF59E0B),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF92400E),
    urgent: Color(0xFFE11D48),
  );

  static const dark = AppColors(
    success: Color(0xFF34D399),
    successContainer: Color(0xFF064E3B),
    onSuccessContainer: Color(0xFFA7F3D0),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFDE68A),
    urgent: Color(0xFFFB7185),
  );

  @override
  AppColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? urgent,
  }) {
    return AppColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      urgent: urgent ?? this.urgent,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      urgent: Color.lerp(urgent, other.urgent, t)!,
    );
  }
}

extension AppColorsX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
}
