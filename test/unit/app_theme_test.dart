import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/core/theme/app_theme.dart';

void main() {
  List<double> sizes(ThemeData theme) {
    final t = theme.textTheme;
    return [
      t.displayLarge, t.displayMedium, t.displaySmall,
      t.headlineLarge, t.headlineMedium, t.headlineSmall,
      t.titleLarge, t.titleMedium, t.titleSmall,
      t.bodyLarge, t.bodyMedium, t.bodySmall,
      t.labelLarge, t.labelMedium, t.labelSmall,
    ].map((s) => s!.fontSize!).toList();
  }

  test('Kurdish and Arabic text is smaller than English but never under 12', () {
    for (final (en, ku) in [
      (AppTheme.darkTheme, AppTheme.darkThemeKu),
      (AppTheme.lightTheme, AppTheme.lightThemeKu),
    ]) {
      final e = sizes(en), k = sizes(ku);
      for (var i = 0; i < e.length; i++) {
        expect(k[i], lessThan(e[i]));
        expect(k[i], greaterThanOrEqualTo(12));
      }
    }
  });
}
