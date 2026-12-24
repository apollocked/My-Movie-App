import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_movie/common/widgets/animated_button.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/core/localization/translations.dart';
import 'package:my_movie/core/network/api_client.dart';
import 'package:my_movie/core/routing/app_router.dart';
import 'package:my_movie/core/theme/app_theme.dart';
import 'package:my_movie/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_movie/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:my_movie/features/auth/domain/usecases/login_usecase.dart';
import 'package:my_movie/features/auth/domain/usecases/logout_usecase.dart';
import 'package:my_movie/features/auth/domain/usecases/signup_usecase.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_event.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:my_movie/features/auth/presentation/pages/login_page.dart';
import 'package:my_movie/features/auth/presentation/pages/onboarding/onboarding_page.dart';
import 'package:my_movie/features/auth/presentation/pages/sigin_up_page.dart';
import 'package:my_movie/features/auth/presentation/widgets/guest_profile_view.dart';
import 'package:my_movie/features/movies/data/services/collection_service.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/movie_bloc/movie_state.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_bloc.dart';
import 'package:my_movie/features/shows/presentation/blocs/show_bloc/show_state.dart';
import 'package:my_movie/features/shows/presentation/cubit/content_type_cubit.dart';
import 'package:my_movie/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockApi extends Mock implements ApiClient {}
class _MockAuthRepository extends Mock implements AuthRepository {}
class _MockCollection extends Mock implements CollectionService {}
class _MockMovieBloc extends Mock implements MovieBloc {}
class _MockShowBloc extends Mock implements ShowBloc {}

void main() {
  late _MockApi api;
  late GoRouter router;
  late AuthBloc auth;

  Future<void> settle(WidgetTester tester) async {
    // The posters drift forever, so pumpAndSettle would never return.
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> open(WidgetTester tester, {required bool guest}) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'first_open_tooltips_seen': true,
      if (guest) 'is_guest': true,
    });

    final repository = _MockAuthRepository();
    when(() => repository.currentUser).thenAnswer((_) => Stream.value(null));
    when(() => repository.logInWithEmail(
        email: any(named: 'email'),
        password: any(named: 'password'))).thenThrow(Exception('wrong'));
    final collection = _MockCollection();
    when(() => collection.watchCollection(any()))
        .thenAnswer((_) => Stream.value([]));
    await getIt.reset();
    getIt.registerSingleton<ApiClient>(api);
    getIt.registerSingleton<CollectionService>(collection);

    final movies = _MockMovieBloc();
    when(() => movies.apiClient).thenReturn(api);
    when(() => movies.state).thenReturn(const MovieLoading());
    when(() => movies.stream).thenAnswer((_) => const Stream.empty());
    final shows = _MockShowBloc();
    when(() => shows.state).thenReturn(ShowLoading());
    when(() => shows.stream).thenAnswer((_) => const Stream.empty());

    auth = AuthBloc(
      loginUseCase: LoginUseCase(repository),
      signupUseCase: SignupUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
      googleLoginUseCase: GoogleLoginUseCase(repository),
      authRepository: repository,
    )..add(const AuthCheckRequested());
    router = AppRouter.router(auth, navigatorKey: GlobalKey<NavigatorState>());
    addTearDown(router.dispose);

    await tester.pumpWidget(MultiBlocProvider(
      providers: [
        BlocProvider<MovieBloc>.value(value: movies),
        BlocProvider<ShowBloc>.value(value: shows),
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider(create: (_) => SettingsCubit()),
        BlocProvider(create: (_) => ContentTypeCubit()),
      ],
      child: MaterialApp.router(
        theme: AppTheme.darkTheme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) {
          TranslationsManager.init(AppLocalizations.of(context)!);
          return child!;
        },
      ),
    ));
    await settle(tester);
  }

  void answer(Future<Map<String, dynamic>> Function() response) =>
      when(() => api.get(any(), params: any(named: 'params')))
          .thenAnswer((_) => response());

  setUp(() {
    api = _MockApi();
    // Never answers, unless a test says otherwise.
    answer(() => Completer<Map<String, dynamic>>().future);
  });

  testWidgets('posters fill the page, and it works without them',
      (tester) async {
    answer(() async => throw Exception('offline'));
    await open(tester, guest: false);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.text('Get Started'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());

    answer(() async => {
          'results': [
            for (var i = 0; i < 20; i++)
              {'id': i, 'title': 'T$i', 'poster_path': '/$i.jpg'}
          ]
        });
    await open(tester, guest: false);
    // Three columns of six, twice over for the endless loop.
    expect(find.byType(CachedNetworkImage), findsNWidgets(36));
    expect(tester.takeException(), isNull);
  });

  testWidgets('back from login and signup returns to onboarding',
      (tester) async {
    await open(tester, guest: false);
    await tester.tap(find.text('Get Started'));
    await settle(tester);
    expect(find.byType(LoginPage), findsOneWidget);

    await tester.tap(find.text('Sign up'));
    await settle(tester);
    expect(find.byType(SignUpPage), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(find.byType(OnboardingPage), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('a guest whose login fails stays on login and is still a guest',
      (tester) async {
    await open(tester, guest: true);
    router.go('/profile');
    await settle(tester);
    final login = find.descendant(
        of: find.byType(GuestProfileView), matching: find.byType(AnimatedButton));
    await tester.ensureVisible(login);
    await tester.tap(login);
    await settle(tester);

    await tester.enterText(find.byType(TextFormField).first, 'a@b.co');
    await tester.enterText(find.byType(TextFormField).last, 'wrong');
    await tester.tap(find.descendant(
        of: find.byType(LoginPage), matching: find.byType(AnimatedButton)));
    await settle(tester);
    expect(find.text('Login failed. Please check your credentials.'),
        findsOneWidget);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('a@b.co'), findsOneWidget);

    router.pop();
    await settle(tester);
    expect(auth.state, isA<AuthGuest>());
    expect(find.byType(GuestProfileView), findsOneWidget);
  });
}
