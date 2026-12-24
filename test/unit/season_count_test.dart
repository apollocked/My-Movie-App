import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/l10n/app_localizations.dart';

void main() {
  test('season count follows each language\'s plural rules', () {
    String of(String lang, int n) =>
        lookupAppLocalizations(Locale(lang)).movie_detail_show_season_count(n);
    expect(of('en', 1), '1 season');
    expect(of('en', 5), '5 seasons');
    expect(of('ar', 2), 'موسمان');
    expect(of('ar', 5), '5 مواسم');
    expect(of('ku', 3), '3 وەرز');
  });
}
