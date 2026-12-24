import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:my_movie/core/config/firebase_options.dart';
import 'package:my_movie/core/routing/app_router.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/theme/app_theme.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/l10n/app_localizations.dart';
import 'package:my_movie/core/localization/fallback_delegates.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/search_bloc/search_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_state.dart';
import 'package:my_movie/core/network/connectivity_cubit/connectivity_cubit.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_event.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/features/recommendations/presentation/blocs/recommendation_bloc.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:my_movie/common/widgets/offline_wrapper.dart';
import 'package:my_movie/core/utils/update_checker.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/search_bloc/search_bloc.dart'
    as show_search;
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  late final AuthBloc authBloc;
  // Independent of each other: run in parallel (API/Firebase users are lazy singletons).
  await Future.wait([
    dotenv.load(fileName: ".env"),
    configureDependencies(),
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)
        .then((_) async {
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      // Loads the saved language and theme, so the first screen already uses them.
      getIt<SettingsCubit>();
      authBloc = getIt<AuthBloc>()..add(const AuthCheckRequested());
      // The native splash stays up until the first frame, so the app opens straight
      // on onboarding or Home. AuthBloc guarantees the check ends within 3 seconds.
      await authBloc.stream.firstWhere((state) => state is! AuthInitial);
    }),
  ]);
  runApp(MyApp(authBloc: authBloc));
}

class _LocaleRefreshNotifier extends ChangeNotifier {
  void notify() => notifyListeners();
}

class MyApp extends StatefulWidget {
  final AuthBloc authBloc;
  const MyApp({super.key, required this.authBloc});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late final AuthBloc _authBloc;
  late final MovieBloc _movieBloc;
  late final SearchBloc _searchBloc;
  late final RecommendationBloc _recommendationBloc;
  late final SettingsCubit _settingsCubit;
  late final ConnectivityCubit _connectivityCubit;
  late final ShowBloc _showBloc;
  late final show_search.ShowSearchBloc _showSearchBloc;
  late final ContentTypeCubit _contentTypeCubit;
  late final GoRouter _router;
  late final _LocaleRefreshNotifier _localeRefreshNotifier;
  final _rootNavigatorKey = GlobalKey<NavigatorState>();
  bool _isShowingExitDialog = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authBloc = widget.authBloc;
    _movieBloc = getIt<MovieBloc>();
    _searchBloc = getIt<SearchBloc>();
    _recommendationBloc = getIt<RecommendationBloc>();
    _settingsCubit = getIt<SettingsCubit>();
    _connectivityCubit = getIt<ConnectivityCubit>();
    _showBloc = getIt<ShowBloc>();
    _showSearchBloc = getIt<show_search.ShowSearchBloc>();
    _contentTypeCubit = getIt<ContentTypeCubit>();
    _localeRefreshNotifier = _LocaleRefreshNotifier();
    _router = AppRouter.router(_authBloc,
        navigatorKey: _rootNavigatorKey,
        localeRefresh: _localeRefreshNotifier);
    Locale? previousLocale = _settingsCubit.state.locale;
    _settingsCubit.stream.listen((state) {
      if (state.locale != previousLocale) {
        previousLocale = state.locale;
        _localeRefreshNotifier.notify();
      }
    });
    WidgetsBinding.instance
        .addPostFrameCallback((_) => checkForUpdate(_rootNavigatorKey));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _localeRefreshNotifier.dispose();
    _authBloc.close();
    _movieBloc.close();
    _searchBloc.close();
    _recommendationBloc.close();
    _settingsCubit.close();
    _connectivityCubit.close();
    _showBloc.close();
    _showSearchBloc.close();
    _contentTypeCubit.close();
    super.dispose();
  }

  @override
  Future<bool> didPopRoute() async {
    if (_isShowingExitDialog) return false;

    if (_router.routerDelegate.canPop()) {
      _router.routerDelegate.pop();
      return true;
    }

    _isShowingExitDialog = true;
    try {
      final navCtx = _rootNavigatorKey.currentContext;
      if (navCtx == null) return false;
      final loc = AppLocalizations.of(navCtx);
      final shouldExit = await showDialog<bool>(
        context: navCtx,
        builder: (ctx) => AlertDialog(
          title: Text(loc?.common_exit_app ?? 'Exit'),
          content: Text(loc?.common_exit_confirmation ?? 'Are you sure?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(loc?.common_cancel ?? 'Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(loc?.common_exit_app ?? 'Exit'),
            ),
          ],
        ),
      );
      if (shouldExit == true) {
        SystemNavigator.pop();
      }
      return true;
    } finally {
      _isShowingExitDialog = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MovieBloc>.value(value: _movieBloc),
        BlocProvider<SearchBloc>.value(value: _searchBloc),
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<RecommendationBloc>.value(value: _recommendationBloc),
        BlocProvider<SettingsCubit>.value(value: _settingsCubit),
        BlocProvider<ConnectivityCubit>.value(value: _connectivityCubit),
        BlocProvider<ShowBloc>.value(value: _showBloc),
        BlocProvider<show_search.ShowSearchBloc>.value(value: _showSearchBloc),
        BlocProvider<ContentTypeCubit>.value(value: _contentTypeCubit),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        buildWhen: (prev, curr) =>
            prev.themeMode != curr.themeMode || prev.locale != curr.locale,
        builder: (context, settingsState) {
          final arabicScript =
              const ['ar', 'ku'].contains(settingsState.locale.languageCode);
          return MaterialApp.router(
            title: 'My Movies',
            debugShowCheckedModeBanner: false,
            theme: arabicScript ? AppTheme.lightThemeKu : AppTheme.lightTheme,
            darkTheme: arabicScript ? AppTheme.darkThemeKu : AppTheme.darkTheme,
            themeMode: settingsState.themeMode,
            locale: settingsState.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              FallbackMaterialLocalizationsDelegate(),
              FallbackCupertinoLocalizationsDelegate(),
              FallbackWidgetsLocalizationsDelegate(),
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: _router,
            builder: (context, child) {
              TranslationsManager.init(AppLocalizations.of(context)!);
              return OfflineWrapper(child: child);
            },
          );
        },
      ),
    );
  }
}
