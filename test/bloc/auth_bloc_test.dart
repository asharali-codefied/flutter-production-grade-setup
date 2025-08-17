import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:relaxspa/core/error/failures.dart';
import 'package:relaxspa/features/auth/domain/entities/user.dart';
import 'package:relaxspa/features/auth/domain/repositories/auth_repository.dart';
import 'package:relaxspa/features/auth/presentation/bloc/auth_bloc.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late AuthBloc authBloc;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    authBloc = AuthBloc(authRepository: mockAuthRepository);
  });

  tearDown(() {
    authBloc.close();
  });

  group('AuthBloc', () {
    const testUser = User(
      id: '1',
      email: 'test@example.com',
      name: 'Test User',
    );

    test('initial state is correct', () {
      expect(authBloc.state, const AuthState());
    });

    blocTest<AuthBloc, AuthState>(
      'emits [AuthState(isLoading: true), AuthState(isLoading: false, user: user, isAuthenticated: true)] when AuthCheckRequested is added and user is authenticated',
      build: () {
        when(() => mockAuthRepository.getCurrentUser())
            .thenAnswer((_) async => testUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          isLoading: false,
          user: testUser,
          isAuthenticated: true,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthState(isLoading: true), AuthState(isLoading: false, user: null, isAuthenticated: false)] when AuthCheckRequested is added and user is not authenticated',
      build: () {
        when(() => mockAuthRepository.getCurrentUser())
            .thenAnswer((_) async => null);
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthCheckRequested()),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          isLoading: false,
          user: null,
          isAuthenticated: false,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthState(isLoading: true), AuthState(isLoading: false, user: user, isAuthenticated: true)] when AuthLoginRequested is added and login succeeds',
      build: () {
        when(() => mockAuthRepository.login(
              email: 'test@example.com',
              password: 'password',
            )).thenAnswer((_) async => testUser);
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthLoginRequested(
          email: 'test@example.com',
          password: 'password',
        ),
      ),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          isLoading: false,
          user: testUser,
          isAuthenticated: true,
          failure: null,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthState(isLoading: true), AuthState(isLoading: false, failure: failure)] when AuthLoginRequested is added and login fails',
      build: () {
        when(() => mockAuthRepository.login(
              email: 'test@example.com',
              password: 'password',
            )).thenThrow(const Failure.unauthorized(message: 'Invalid credentials'));
        return authBloc;
      },
      act: (bloc) => bloc.add(
        AuthLoginRequested(
          email: 'test@example.com',
          password: 'password',
        ),
      ),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          isLoading: false,
          failure: Failure.unauthorized(message: 'Invalid credentials'),
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthState(isLoading: true), AuthState(isLoading: false, user: null, isAuthenticated: false)] when AuthLogoutRequested is added',
      build: () {
        when(() => mockAuthRepository.logout())
            .thenAnswer((_) async {});
        return authBloc;
      },
      act: (bloc) => bloc.add(AuthLogoutRequested()),
      expect: () => [
        const AuthState(isLoading: true),
        const AuthState(
          isLoading: false,
          user: null,
          isAuthenticated: false,
          failure: null,
        ),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthState(failure: null)] when AuthClearError is added',
      build: () {
        return authBloc;
      },
      seed: () => const AuthState(
        failure: Failure.network(message: 'Network error'),
      ),
      act: (bloc) => bloc.add(AuthClearError()),
      expect: () => [
        const AuthState(failure: null),
      ],
    );
  });
}
