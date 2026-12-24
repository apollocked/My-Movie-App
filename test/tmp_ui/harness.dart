// TEMPORARY: renders real screens to PNG files, deleted after the check.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';
import 'dart:ui' as ui;
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';
import 'package:my_movie/common/widgets/what_to_watch_dialog.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_actions_sheet.dart';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_movie/common/widgets/offline_wrapper.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/fallback_delegates.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/network/connectivity_cubit/connectivity_cubit.dart';
import 'package:my_movie/core/routing/app_route_definitions.dart';
import 'package:my_movie/core/theme/app_theme.dart';
import 'package:my_movie/core/utils/locale_utils.dart';
import 'package:my_movie/features/auth/domain/entities/user_entity.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/data/services/search_history_service.dart';
import 'package:my_movie/features/movies/domain/entities/movie.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_state.dart';
import 'package:my_movie/features/movies/presentation/blocs/search_bloc/search_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/search_bloc/search_state.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_detail/auth_prompt_sheet.dart';
import 'package:my_movie/features/movies/presentation/widgets/movie_detail/rating_dialog.dart';
import 'package:my_movie/features/recommendations/presentation/blocs/recommendation_bloc.dart';
import 'package:my_movie/features/recommendations/presentation/blocs/recommendation_state.dart';
import 'package:my_movie/features/recommendations/presentation/widgets/pick_filters_sheet.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_state.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';
import 'package:my_movie/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MMovie extends Mock implements MovieBloc {}
class MShow extends Mock implements ShowBloc {}
class MAuth extends Mock implements AuthBloc {}
class MRec extends Mock implements RecommendationBloc {}
class MSearch extends Mock implements SearchBloc {}
class MSettings extends Mock implements SettingsCubit {}
class MConn extends Mock implements ConnectivityCubit {}
class MColl extends Mock implements CollectionService {}

class FakeAuth extends FirebaseAuthPlatform {
  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;
  @override
  FirebaseAuthPlatform setInitialValues({dynamic currentUser, String? languageCode}) => this;
  @override
  UserPlatform? get currentUser => null;
}

T stub<T extends BlocBase<S>, S>(T b, S s) {
  when(() => b.state).thenReturn(s);
  when(() => b.stream).thenAnswer((_) => Stream<S>.empty());
  when(() => b.close()).thenAnswer((_) async {});
  return b;
}

// ignore: unused_element
Movie toMovie(Map j, bool show) => Movie(
    id: j['id'], title: j[show ? 'name' : 'title'] ?? '', overview: j['overview'] ?? '',
    posterPath: j['poster_path'] ?? '', backdropPath: j['backdrop_path'] ?? '',
    releaseDate: j[show ? 'first_air_date' : 'release_date'] ?? '',
    voteAverage: (j['vote_average'] as num?)?.toDouble() ?? 0,
    originalLanguage: j['original_language'] ?? '', isShow: show);


final out = Platform.environment['RENDER_OUT']!;

class FCtrl with MockPlatformInterfaceMixin implements PlatformWebViewController {
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}
class FNav with MockPlatformInterfaceMixin implements PlatformNavigationDelegate {
  @override
  dynamic noSuchMethod(Invocation i) => Future<void>.value();
}
class FWidget extends PlatformWebViewWidget {
  FWidget(super.params) : super.implementation();
  @override
  Widget build(BuildContext context) => const ColoredBox(
      color: Color(0xFF30343F), child: Center(child: Icon(Icons.smart_display, size: 56, color: Colors.white)));
}
class FWeb extends WebViewPlatform {
  @override
  PlatformWebViewController createPlatformWebViewController(PlatformWebViewControllerCreationParams params) => FCtrl();
  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(PlatformNavigationDelegateCreationParams params) => FNav();
  @override
  PlatformWebViewWidget createPlatformWebViewWidget(PlatformWebViewWidgetCreationParams params) => FWidget(params);
}

void runShots(String name, String code, ThemeMode mode, double scale, Size size, {Set<String>? only}) {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    HttpOverrides.global = null;
    WebViewPlatform.instance = FWeb();
    SharedPreferences.setMockInitialValues({'what_to_watch_dialog_seen': true, 'first_open_tooltips_seen': true,
      'search_history': '["Interstellar","Dune","Breaking Bad"]'});
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/path_provider'), (_) async => '$out/cache-$name');
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
    FirebaseAuthPlatform.instance = FakeAuth();
    await dotenv.load(fileName: '.env');
    final cairo = FontLoader('cairo');
    for (final w in ['Regular', 'SemiBold', 'Bold']) {
      cairo.addFont(rootBundle.load('assets/fonts/Cairo-$w.ttf'));
    }
    await cairo.load();
    await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  testWidgets(name, (tester) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 48);
    tester.view.viewPadding = const FakeViewPadding(top: 72, bottom: 48);
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final locale = Locale(code), lang = getTmdbLanguageCode(locale), api = ApiClient();
    late List<Movie> movies, shows, soon;
    await tester.runAsync(() async {
      final r = await Future.wait([
        api.get('/trending/movie/week', params: {'language': lang}),
        api.get('/trending/tv/week', params: {'language': lang}),
        api.get('/movie/upcoming', params: {'language': lang}),
      ]);
      movies = Movie.listFromTmdb(r[0], '/movie/x');
      shows = Movie.listFromTmdb(r[1], '/tv/x');
      soon = Movie.listFromTmdb(r[2], '/movie/x')..sort((a, b) => b.releaseDate.compareTo(a.releaseDate));
    });

    var empty = false;
    final coll = MColl();
    when(() => coll.watchCollection(any())).thenAnswer((i) => Stream.value(
        empty || i.positionalArguments[0] == 'favorites' ? [] : [...movies.skip(2).take(5), ...shows.take(3)]));
    when(() => coll.isInCollectionStream(any(), any())).thenAnswer((i) => Stream.value(i.positionalArguments[1] == movies[1].id));
    when(() => coll.getRatingStream(any())).thenAnswer((_) => Stream.value(null));
    when(() => coll.getRating(any())).thenAnswer((_) async => null);
    await getIt.reset();
    getIt.registerSingleton<CollectionService>(coll);
    getIt.registerSingleton<SearchHistoryService>(SearchHistoryService());
    getIt.registerSingleton<ApiClient>(api);

    final errors = <String>[], ids = <String>[];
    final old = FlutterError.onError;
    var screen = '';
    final shots = <ui.Image>[];
    FlutterError.onError = (d) => errors.add('$name/$screen: ${d.exceptionAsString().split('\n').first} @ ${d.context ?? ''}');

    Future<void> settle(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 90)));
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    Future<void> snap(String id, GlobalKey paint) async {
      stdout.writeln('SNAP $name $id');
      final b = paint.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await tester.runAsync(() async => shots.add(await b.toImage(pixelRatio: 515 / size.width)));
      ids.add(id);
    }

    void scrollTo(double y) {
      for (final s in tester.stateList<ScrollableState>(find.byType(Scrollable))) {
        if (axisDirectionToAxis(s.axisDirection) == Axis.vertical && s.position.maxScrollExtent > 0) {
          s.position.jumpTo(y.clamp(0, s.position.maxScrollExtent));
          return;
        }
      }
    }

    // [steps]: more pictures of the same page after an action.
    Future<void> shot(String id, String route,
        {Object? extra, AuthState auth = const AuthGuest(), MovieState? movieState, ShowState? showState, SearchState? search,
        RecommendationState? rec, ContentType type = ContentType.all, int waits = 10,
        Future<void> Function(BuildContext)? then, Map<String, Future<void> Function(BuildContext)> steps = const {}, int stepWaits = 12}) async {
      if (only != null && !only.any(id.startsWith)) return;
      screen = id;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
      final mb = stub<MMovie, MovieState>(MMovie(), movieState ?? MovieLoaded(movies));
      when(() => mb.apiClient).thenReturn(api);
      final key = GlobalKey<NavigatorState>(), paint = GlobalKey();
      // Detail pages are pushed over Home, so the back arrow shows as it does in the app.
      final pushed = RegExp(r'^/(settings|movie|show|person|director|see-all|forgot|login|signup)').hasMatch(route);
      final router = GoRouter(navigatorKey: key, initialLocation: pushed ? '/profile' : route, initialExtra: pushed ? null : extra, routes: getAppRoutes(key));
      await tester.pumpWidget(RepaintBoundary(
        key: paint,
        child: MultiBlocProvider(
          key: ValueKey(id),
          providers: [
            BlocProvider<MovieBloc>.value(value: mb),
            BlocProvider<ShowBloc>.value(value: stub<MShow, ShowState>(MShow(), showState ?? ShowLoaded(shows))),
            BlocProvider<AuthBloc>.value(value: stub<MAuth, AuthState>(MAuth(), auth)),
            BlocProvider<RecommendationBloc>.value(value: stub<MRec, RecommendationState>(MRec(), rec ?? RecommendationLoaded(movies: movies, currentIndex: 1, canUndo: true))),
            BlocProvider<SearchBloc>.value(value: stub<MSearch, SearchState>(MSearch(), search ?? SearchInitial())),
            BlocProvider<SettingsCubit>.value(value: stub<MSettings, SettingsState>(MSettings(), SettingsState(themeMode: mode, locale: locale))),
            BlocProvider<ConnectivityCubit>.value(value: stub<MConn, ConnectivityState>(MConn(), const ConnectivityOnline())),
            BlocProvider<ContentTypeCubit>(create: (_) => ContentTypeCubit()..select(type)),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme, darkTheme: AppTheme.darkTheme, themeMode: mode, locale: locale,
            localizationsDelegates: const [
              AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate, FallbackMaterialLocalizationsDelegate(),
              FallbackCupertinoLocalizationsDelegate(), FallbackWidgetsLocalizationsDelegate(),
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, child) {
              TranslationsManager.init(AppLocalizations.of(context)!);
              return OfflineWrapper(child: child);
            },
          ),
        ),
      ));
      await tester.pump(const Duration(milliseconds: 300));
      if (pushed) {
        router.push(route, extra: extra);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
      }
      if (then != null) {
        try { await then(key.currentContext!); } catch (e) { errors.add('SCRIPT $id: ${'$e'.split('\n').first}'); }
        await tester.pump();
      }
      await settle(waits);
      await snap(id, paint);
      for (final e in steps.entries) {
        screen = '$id-${e.key}';
        try { await e.value(key.currentContext!); } catch (x) { errors.add('SCRIPT $screen: ${'$x'.split('\n').first}'); }
        await tester.pump();
        await settle(stepWaits);
        await snap(screen, paint);
      }
    }

    Future<void> to(double y) async => scrollTo(y);
    const user = Authenticated(UserEntity(id: 'x', email: 'someone@example.com'));
    final done = <Movie>[]; // a film and a show that are already out
    done.add(movies.firstWhere((m) => m.releaseDate.compareTo('2026-12-01') < 0, orElse: () => movies.last));
    done.add(shows.firstWhere((m) => m.releaseDate.compareTo('2025-01-01') < 0, orElse: () => shows.last));

    await shot('01-home', '/', waits: 40, stepWaits: 30, steps: {
      'b': (_) => to(620), 'c': (_) => to(1300), 'd': (_) => to(2600)});
    await shot('02-home-tv', '/', type: ContentType.shows, waits: 30);
    await shot('03-home-loading', '/', movieState: MovieLoading(), showState: ShowLoading(), waits: 3);
    await shot('04-home-error', '/', movieState: const MovieError('Request failed'));
    await shot('05-explore', '/search', steps: {'end': (_) => to(9999)}, stepWaits: 4);
    await shot('06-results', '/search', search: SearchLoaded(movies), waits: 25, then: (_) async {
      await tester.enterText(find.byType(TextField).first, 'du');
      await tester.pump(const Duration(milliseconds: 500));
    });
    await shot('07-no-results', '/search', search: const SearchLoaded([]), waits: 5, then: (_) async {
      await tester.enterText(find.byType(TextField).first, 'zzzz');
      await tester.pump(const Duration(milliseconds: 500));
    });
    await shot('08-tonight', '/discover', waits: 25);
    await shot('09-filters', '/discover', waits: 5, then: (c) async { showPickFiltersSheet(c, defaultPickFilter()); },
      steps: {'end': (_) async {
        for (final s in tester.stateList<ScrollableState>(find.byType(Scrollable))) {
          if (axisDirectionToAxis(s.axisDirection) == Axis.vertical) s.position.jumpTo(s.position.maxScrollExtent);
        }
      }}, stepWaits: 3);
    await shot('10-tonight-empty', '/discover', rec: RecommendationEmpty(), waits: 4);
    await shot('11-tonight-done', '/discover', rec: AllSwiped(watchLaterIds: {1, 2}), waits: 4);
    await shot('12-tonight-error', '/discover', rec: RecommendationError('x'), waits: 4);
    await shot('13-tonight-loading', '/discover', rec: RecommendationLoading(), waits: 4);
    await shot('14-library', '/profile', auth: user, waits: 25, steps: {
      'fav': (_) async => tester.tap(find.byType(ChoiceChip).at(1)),
      'rated': (_) async => tester.tap(find.byType(ChoiceChip).at(2), warnIfMissed: false)});
    empty = true;
    await shot('15-guest-empty', '/profile', waits: 5);
    empty = false;
    await shot('16-guest', '/profile', waits: 20, steps: {'end': (_) => to(9999)});
    await shot('17-settings', '/settings', waits: 4, steps: {'end': (_) async {
      await tester.tap(find.byIcon(Icons.privacy_tip_rounded).first, warnIfMissed: false);
    }}, stepWaits: 6);
    await shot('18-movie', '/movie/${done[0].id}', extra: done[0], waits: 45, stepWaits: 25, steps: {'b': (_) => to(420), 'end': (_) => to(9999)});
    await shot('19-movie-soon', '/movie/${soon[0].id}', extra: soon[0], waits: 35);
    await shot('20-show', '/show/${done[1].id}', extra: done[1], waits: 45, stepWaits: 25, steps: {'b': (_) => to(420), 'end': (_) => to(9999)});
    await shot('21-episode', '/show/1396/season/1/episode/1', waits: 30, steps: {'end': (_) => to(9999)});
    await shot('22-actor', '/person/6193', waits: 30, steps: {'end': (_) => to(700)});
    await shot('23-director', '/director/525', waits: 30, steps: {'end': (_) => to(700)});
    await shot('24-seeall', '/see-all/${Uri.encodeComponent('/trending/all/week')}?limit=10', extra: t.home.top_10, waits: 30);
    await shot('25-login', '/login', auth: const Unauthenticated(), waits: 3, steps: {'err': (_) async {
      await tester.tap(find.byType(FilledButton).first, warnIfMissed: false);
    }}, stepWaits: 4);
    await shot('26-signup', '/signup', auth: const Unauthenticated(), waits: 3, steps: {'err': (_) async {
      await tester.tap(find.byType(FilledButton).first, warnIfMissed: false);
    }}, stepWaits: 4);
    await shot('27-forgot', '/forgot-password', auth: const Unauthenticated(), waits: 3);
    await shot('28-onboarding', '/onboarding', auth: const Unauthenticated(), waits: 3);
    await shot('29-offline', '/no-internet', waits: 3);
    await shot('30-notfound', '/movie/0', waits: 12);
    await shot('31-signin-sheet', '/settings', waits: 5, then: (c) async { AuthPromptSheet.show(c, t.movie_detail.rate_movie); });
    await shot('32-rating', '/settings', waits: 5, then: (c) async { RatingDialog.show(c, movies[2]); });
    await shot('33-actions', '/', waits: 12, then: (c) async { showMovieActionsSheet(c, movies[2]); });
    await shot('34-welcome', '/', waits: 12, then: (c) async { showDialog(context: c, builder: (_) => const WhatToWatchDialog()); });
    await shot('35-logout', '/profile', auth: user, waits: 8, then: (c) async {
      await tester.pump(const Duration(seconds: 1));
      scrollTo(9999);
      await tester.pump();
      await tester.tap(find.byIcon(Icons.logout_rounded).first, warnIfMissed: false);
    });

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 30));
    FlutterError.onError = old;
    await tester.runAsync(() async {
      for (var s = 0; s < shots.length; s += 4) {
        final rec = ui.PictureRecorder(), canvas = Canvas(rec), h = shots.first.height;
        canvas.drawColor(const Color(0xFF7788AA), BlendMode.src);
        for (final (i, img) in shots.skip(s).take(4).indexed) {
          canvas.drawImage(img, Offset(i * 525.0, 0), Paint());
        }
        final sheet = await rec.endRecording().toImage(2090, h);
        final png = await sheet.toByteData(format: ui.ImageByteFormat.png);
        File('$out/$name-${(s ~/ 4 + 1).toString().padLeft(2, '0')}.png').writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
    File('$out/$name-index.txt').writeAsStringSync([for (final (i, id) in ids.indexed) 'sheet ${i ~/ 4 + 1} #${i % 4 + 1} $id'].join('\n'));
    File('$out/$name-errors.txt').writeAsStringSync(errors.toSet().join('\n'));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
