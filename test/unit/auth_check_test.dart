import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_movie/features/auth/domain/entities/user_entity.dart';
import 'package:my_movie/features/auth/domain/repositories/auth_repository.dart';
import 'package:my_movie/features/auth/domain/usecases/google_login_usecase.dart';
import 'package:my_movie/features/auth/domain/usecases/login_usecase.dart';
import 'package:my_movie/features/auth/domain/usecases/logout_usecase.dart';
import 'package:my_movie/features/auth/domain/usecases/signup_usecase.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_event.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo extends Mock implements AuthRepository {}

void main() {
  /// Runs the startup login check against a login stream and returns the bloc.
  AuthBloc check(Stream<UserEntity?> Function() currentUser) {
    final repo = _Repo();
    when(() => repo.currentUser).thenAnswer((_) => currentUser());
    return AuthBloc(
      loginUseCase: LoginUseCase(repo),
      signupUseCase: SignupUseCase(repo),
      logoutUseCase: LogoutUseCase(repo),
      googleLoginUseCase: GoogleLoginUseCase(repo),
      authRepository: repo,
    )..add(const AuthCheckRequested());
  }

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a new user ends up signed out', (tester) async {
    final bloc = check(() => Stream.value(null));
    await tester.pump();
    expect(bloc.state, isA<Unauthenticated>());
  });

  testWidgets('a failed check still opens the app', (tester) async {
    final bloc = check(() => Stream.error(Exception('auth is down')));
    await tester.pump();
    expect(bloc.state, isA<AuthGuest>());
  });

  testWidgets('a hung check still opens the app', (tester) async {
    final bloc = check(() => StreamController<UserEntity?>().stream);
    await tester.pump(const Duration(seconds: 2));
    expect(bloc.state, isA<AuthInitial>());
    await tester.pump(const Duration(seconds: 1));
    expect(bloc.state, isA<AuthGuest>());
  });

  testWidgets('a late answer still signs the user in', (tester) async {
    final users = StreamController<UserEntity?>.broadcast();
    final bloc = check(() => users.stream);
    await tester.pump(const Duration(seconds: 3));
    expect(bloc.state, isA<AuthGuest>());
    users.add(const UserEntity(id: '1', email: 'a@b.c'));
    await tester.pump();
    expect(bloc.state, isA<Authenticated>());
  });
}
