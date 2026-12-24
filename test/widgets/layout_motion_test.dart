import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/theme/app_theme.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_detail/movie_detail_info.dart';
import 'package:my_movie/features/movies/presentation/widgets/nav/glass_nav_bar.dart';
import 'package:my_movie/features/movies/presentation/widgets/nav/nav_item_data.dart';
import 'package:my_movie/l10n/app_localizations.dart';

class _MockAuth extends Mock implements AuthBloc {}

class _Nothing extends Fake implements CollectionService {
  @override
  Stream<bool> isInCollectionStream(String c, int id) => Stream.value(false);
  @override
  Stream<Map<String, dynamic>?> getRatingStream(int id) => Stream.value(null);
  @override
  Stream<List<Movie>> watchCollection(String type) => Stream.value(const []);
}

void main() {
  setUp(() => getIt.registerSingleton<CollectionService>(_Nothing()));
  tearDown(getIt.reset);

  Widget app(Widget child, {TextDirection direction = TextDirection.ltr}) {
    final auth = _MockAuth();
    when(() => auth.state).thenReturn(AuthGuest());
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    when(auth.close).thenAnswer((_) async {});
    return BlocProvider<AuthBloc>.value(
      value: auth,
      child: MaterialApp(
        theme: direction == TextDirection.rtl
            ? AppTheme.darkThemeKu
            : AppTheme.darkTheme,
        home: Directionality(
            textDirection: direction, child: Scaffold(body: child)),
      ),
    );
  }

  for (final (language, direction) in [
    ('en', TextDirection.ltr),
    ('ku', TextDirection.rtl),
  ]) {
    testWidgets('the pill sits behind the icon of each tab ($language)',
        (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      TranslationsManager.init(lookupAppLocalizations(Locale(language)));
      for (var i = 0; i < NavItemData.count; i++) {
        await tester.pumpWidget(app(
            GlassNavBar(currentIndex: i, onItemTapped: (_) {}),
            direction: direction));
        await tester.pumpAndSettle();
        final pill = tester.getCenter(find.descendant(
            of: find.byType(AnimatedAlign), matching: find.byType(Container)));
        final icon =
            tester.getCenter(find.byIcon(NavItemData.forIndex(i).activeIcon));
        expect((pill - icon).distance, lessThan(1.5), reason: 'tab $i');
      }
    });
  }

  testWidgets('nothing jumps when the trailer and length arrive',
      (tester) async {
    TranslationsManager.init(lookupAppLocalizations(const Locale('en')));
    const movie = Movie(
        id: 1,
        title: 'Night Ferry',
        overview: 'Twelve strangers.',
        posterPath: '',
        backdropPath: '',
        releaseDate: '2025-01-01',
        voteAverage: 7.8,
        originalLanguage: 'en');
    Widget info({required bool loading, String? trailer}) => app(
        SingleChildScrollView(
            child: MovieDetailInfo(
                movie: movie,
                loading: loading,
                trailerKey: trailer,
                length: loading ? null : '108 min')));
    double overview() => tester.getTopLeft(find.text('Twelve strangers.')).dy;

    await tester.pumpWidget(info(loading: true));
    await tester.pumpAndSettle();
    final before = overview();
    final language = tester.getTopLeft(find.text('EN'));

    await tester.pumpWidget(info(loading: false, trailer: 'abc'));
    await tester.pump(const Duration(milliseconds: 150));
    expect(overview(), before);
    await tester.pumpAndSettle();
    expect(overview(), before);
    expect(tester.getTopLeft(find.text('EN')), language);
    expect(find.text('108 min'), findsOneWidget);

    // No trailer after all: the space closes.
    await tester.pumpWidget(info(loading: false));
    await tester.pumpAndSettle();
    expect(overview(), lessThan(before - 50));
  });
}
