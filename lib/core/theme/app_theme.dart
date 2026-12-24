import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'text/app_text_theme.dart';

/// Cinema theme: content first. Brand red marks the main action (primary) and
/// where you are (tertiary); chips, text and surfaces stay black and white.
class AppTheme {
  static final ThemeData darkTheme = _build(Brightness.dark);
  static final ThemeData lightTheme = _build(Brightness.light);
  // For Kurdish and Arabic, which share one script.
  static final ThemeData darkThemeKu =
      _build(Brightness.dark, arabicScript: true);
  static final ThemeData lightThemeKu =
      _build(Brightness.light, arabicScript: true);

  // At the same font size the marks and tails of Arabic-script letters make
  // words 25-30% taller than English ones (measured on the UI texts).
  static TextTheme _arabicScriptSizes(TextTheme text) {
    final small = text.apply(fontSizeFactor: 0.88);
    return small.copyWith(
        labelSmall: small.labelSmall?.copyWith(fontSize: 12));
  }

  static ThemeData _build(Brightness brightness, {bool arabicScript = false}) {
    final dark = brightness == Brightness.dark;
    final bg = dark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = dark ? AppColors.darkSurface : AppColors.lightSurface;
    final variant =
        dark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant;
    final elevated = dark ? AppColors.darkElevated : AppColors.lightElevated;
    final border = dark ? AppColors.darkBorder : AppColors.lightBorder;
    final ink = dark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final onInk = dark ? Colors.black : Colors.white;
    final muted =
        dark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final sizes = (dark ? AppTextTheme.dark : AppTextTheme.light)
        .apply(fontFamily: 'cairo');
    final text = arabicScript ? _arabicScriptSizes(sizes) : sizes;
    final radius14 = BorderRadius.circular(14);
    final buttonText = text.labelLarge?.copyWith(fontWeight: FontWeight.w700);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'cairo',
      scaffoldBackgroundColor: bg,
      primaryColor: ink,
      hintColor: muted,
      cardColor: variant,
      dividerColor: border,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.actionRed,
        onPrimary: Colors.white,
        primaryContainer: variant,
        onPrimaryContainer: ink,
        secondary: AppColors.ratingGold,
        onSecondary: Colors.black,
        secondaryContainer: ink,
        onSecondaryContainer: onInk,
        tertiary: AppColors.primaryRed,
        onTertiary: Colors.white,
        surface: surface,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerLowest: bg,
        surfaceContainerLow: surface,
        surfaceContainer: variant,
        surfaceContainerHigh: elevated,
        surfaceContainerHighest: elevated,
        outline: border,
        outlineVariant: border,
        // The bright red is too pale for text on a light background.
        error: dark ? AppColors.errorRed : const Color(0xFFC62828),
        onError: onInk,
      ),
      textTheme: text,
      primaryTextTheme: text,
      iconTheme: IconThemeData(color: muted),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: ink),
        titleTextStyle:
            text.titleLarge?.copyWith(color: ink, fontWeight: FontWeight.w800),
      ),
      cardTheme: CardThemeData(
        color: variant,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: radius14),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: variant,
        hintStyle: text.bodySmall?.copyWith(color: muted),
        prefixIconColor: muted,
        suffixIconColor: muted,
        border: OutlineInputBorder(
            borderRadius: radius14, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: radius14, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: radius14, borderSide: BorderSide(color: ink, width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: radius14),
          elevation: 0,
          backgroundColor: AppColors.actionRed,
          foregroundColor: Colors.white,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: radius14),
          backgroundColor: AppColors.actionRed,
          foregroundColor: Colors.white,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: RoundedRectangleBorder(borderRadius: radius14),
          side: BorderSide(color: border, width: 1.5),
          foregroundColor: ink,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: ink, textStyle: buttonText),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: ink,
          selectedForegroundColor: onInk,
          foregroundColor: ink,
          side: BorderSide(color: border),
          textStyle: buttonText,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: variant,
        selectedColor: ink,
        checkmarkColor: onInk,
        labelStyle: text.labelMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: WidgetStateColor.resolveWith((states) =>
              states.contains(WidgetState.selected) ? onInk : ink),
        ),
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: ink,
        labelColor: ink,
        unselectedLabelColor: muted,
        dividerColor: Colors.transparent,
        labelStyle: buttonText,
        unselectedLabelStyle: text.labelLarge,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
          color: AppColors.primaryRed, linearTrackColor: border, circularTrackColor: Colors.transparent),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        selectedItemColor: ink,
        unselectedItemColor: muted,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ink,
        foregroundColor: onInk,
        elevation: 0,
        shape: const CircleBorder(),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: muted,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle:
            text.titleLarge?.copyWith(color: ink, fontWeight: FontWeight.w800),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      sliderTheme: SliderThemeData(inactiveTrackColor: border),
      listTileTheme: ListTileThemeData(iconColor: muted, textColor: ink),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 0),
      textSelectionTheme: TextSelectionThemeData(
          cursorColor: ink, selectionHandleColor: ink),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: onInk),
        actionTextColor: onInk,
        shape: RoundedRectangleBorder(borderRadius: radius14),
      ),
    );
  }
}
