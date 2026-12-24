import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/widgets/category_row.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_poster_card.dart';
import 'package:my_movie/features/movies/presentation/widgets/poster_hero.dart';
import 'package:my_movie/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApi extends Mock implements ApiClient {}

void main() {
  const endpoint = '/trending/all/week';

  // A person, then twelve titles: even ids are shows. No rating, so no Firebase badge.
  final response = {
    'results': [
      {'id': 99, 'media_type': 'person', 'name': 'Someone'},
      for (var i = 1; i <= 12; i++)
        {
          'id': i,
          'media_type': i.isEven ? 'tv' : 'movie',
          i.isEven ? 'name' : 'title': 'Title $i',
        },
    ],
  };

  test('listFromTmdb splits mixed lists by entry and others by endpoint', () {
    final mixed = Movie.listFromTmdb(response, endpoint);
    expect(mixed.first.route, '/movie/1');
    expect(mixed[1].route, '/show/2');
    expect(mixed.length, 12);

    final plain = {
      'results': [
        {'id': 1, 'name': 'A', 'genre_ids': [18]}
      ]
    };
    expect(Movie.listFromTmdb(plain, '/tv/popular').single.isShow, isTrue);
    expect(Movie.listFromTmdb(plain, '/discover/tv?x=1').single.isShow, isTrue);
    expect(Movie.listFromTmdb(plain, '/movie/popular').single.isShow, isFalse);
    expect(Movie.listFromTmdb(plain, '/tv/popular').single.genreIds, [18]);
    expect(Movie.listFromTmdb(const {}, '/tv/popular'), isEmpty);
  });

  testWidgets('Top 10 ranks ten titles, opens the right page and flies the poster',
      (tester) async {
    tester.view.physicalSize = const Size(3000, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    TranslationsManager.init(lookupAppLocalizations(const Locale('en')));

    final api = _MockApi();
    when(() => api.get(any(), params: any(named: 'params')))
        .thenAnswer((_) async => response);

    Widget row(String key) => CategoryRow(
        key: ValueKey(key),
        apiClient: api,
        title: key,
        endpoint: endpoint,
        layout: RowLayout.top10);

    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        // The same titles twice, as Top 10 and Trending often are.
        builder: (_, __) =>
            Scaffold(body: Column(children: [row('first'), row('second')])),
      ),
      GoRoute(
        path: '/show/:id',
        builder: (_, state) => Scaffold(
          body: Column(children: [
            Text('show ${state.pathParameters['id']}'),
            SizedBox(
              height: 200,
              child: PosterHero(
                  movie: state.extra! as Movie, child: const Placeholder()),
            ),
          ]),
        ),
      ),
      GoRoute(
        path: '/see-all/:endpoint',
        builder: (_, state) => Text('limit ${state.uri.queryParameters['limit']}'),
      ),
    ]);
    addTearDown(router.dispose);

    await tester.pumpWidget(BlocProvider(
      create: (_) => SettingsCubit(),
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pump();

    expect(find.byType(MoviePosterCard), findsNWidgets(20));
    expect(find.text('10'), findsNWidgets(2));
    expect(find.text('11'), findsNothing);

    // Only the flying poster and backdrop skip the image fade-in.
    final inFlight = find.byWidgetPredicate((w) =>
        w is CachedNetworkImage && w.fadeInDuration == Duration.zero);
    expect(inFlight, findsNothing);
    await tester.tap(find.byType(MoviePosterCard).at(1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(inFlight, findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('show 2'), findsOneWidget);

    router.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(inFlight, findsNWidgets(2));
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.text('See All').first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('limit 10'), findsOneWidget);
  });
}
