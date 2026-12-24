import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/features/movies/presentation/widgets/home/content_toggle.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';
import 'package:my_movie/l10n/app_localizations.dart';

void main() {
  testWidgets('ContentToggle hugs its labels instead of filling the height', (tester) async {
    TranslationsManager.init(lookupAppLocalizations(const Locale('en')));
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: BlocProvider(
        create: (_) => ContentTypeCubit(),
        child: const Stack(children: [ContentToggle()]),
      ),
    ));
    final size = tester.getSize(find.byType(ContentToggle));
    expect(size.height, inInclusiveRange(44, 60));
  });
}
