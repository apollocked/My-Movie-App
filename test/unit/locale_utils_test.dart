import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/core/utils/locale_utils.dart';

void main() {
  group('getTmdbLanguageCode', () {
    test('returns en-US for English locale', () {
      expect(getTmdbLanguageCode(const Locale('en')), 'en-US');
    });

    test('returns ar-SA for Arabic locale', () {
      expect(getTmdbLanguageCode(const Locale('ar')), 'ar-SA');
    });

    test('returns en-US for Kurdish locale', () {
      expect(getTmdbLanguageCode(const Locale('ku')), 'en-US');
    });
  });

  test('text is laid out in its own direction', () {
    expect(directionOf('A race for survival.'), TextDirection.ltr);
    expect(directionOf('1. Pilot'), TextDirection.ltr);
    expect(directionOf('سباق من أجل البقاء.'), TextDirection.rtl);
    expect(directionOf(''), TextDirection.ltr);
  });

  testWidgets('a TMDB date is written for people', (tester) async {
    Future<String> at(String code, String iso) async {
      late String out;
      await tester.pumpWidget(Localizations(
        key: UniqueKey(),
        locale: Locale(code),
        delegates: const [
          DefaultWidgetsLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
        ],
        child: Builder(builder: (context) {
          out = formatDate(context, iso);
          return const SizedBox();
        }),
      ));
      return out;
    }

    expect(await at('en', '2022-11-13'), 'Nov 13, 2022');
    expect(await at('ku', '2022-11-13'), '13/11/2022');
    expect(await at('en', 'soon'), 'soon');
  });
}
