import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

String getTmdbLanguageCode(Locale locale) {
  if (locale.languageCode == 'ar') return 'ar-SA';
  if (locale.languageCode == 'ku') return 'en-US';
  return 'en-US';
}

/// TMDB text is often English on an Arabic or Kurdish page. Laid out in its own
/// direction, its full stops and numbers stay on the correct side.
TextDirection directionOf(String text) =>
    Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;

/// A TMDB date (2022-11-13) the way people write it.
String formatDate(BuildContext context, String iso) {
  final date = DateTime.tryParse(iso);
  if (date == null) return iso;
  // Flutter has no Kurdish month names, so both RTL languages use digits.
  return Localizations.localeOf(context).languageCode == 'en'
      ? MaterialLocalizations.of(context).formatShortDate(date)
      : '${date.day}/${date.month}/${date.year}';
}
