import 'package:flutter_test/flutter_test.dart';
import 'package:my_movie/core/di/injection.dart';
import 'package:my_movie/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:my_movie/features/movies/presentation/blocs/settings_cubit/settings_cubit.dart';

void main() {
  // main() uses both while the database is still opening.
  test('the login check and settings do not wait for the database', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    configureDependencies().ignore();

    expect(getIt.isRegistered<AuthBloc>(), isTrue);
    expect(getIt.isRegistered<SettingsCubit>(), isTrue);
  });
}
