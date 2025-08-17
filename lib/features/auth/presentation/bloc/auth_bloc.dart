import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:relaxspa/core/bloc/base_bloc.dart';
import 'package:relaxspa/core/error/failures.dart';
import 'package:relaxspa/features/auth/domain/entities/user.dart';
import 'package:relaxspa/features/auth/domain/repositories/auth_repository.dart';

// Events
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  AuthLoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthClearError extends AuthEvent {}

// States
class AuthState extends BaseState {
  final User? user;
  final bool isAuthenticated;

  const AuthState({
    super.isLoading = false,
    super.failure,
    this.user,
    this.isAuthenticated = false,
  });

  @override
  AuthState copyWith({
    bool? isLoading,
    Failure? failure,
    User? user,
    bool? isAuthenticated,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      failure: failure,
      user: user ?? this.user,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }

  @override
  AuthState copyWithLoading(bool isLoading) {
    return copyWith(isLoading: isLoading);
  }

  @override
  AuthState copyWithFailure(Failure? failure) {
    return copyWith(failure: failure);
  }

  @override
  List<Object?> get props => [isLoading, failure, user, isAuthenticated];
}

// BLoC
class AuthBloc extends BaseBloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState());

  @override
  Stream<AuthState> mapEventToState(AuthEvent event) async* {
    if (event is AuthCheckRequested) {
      yield* _mapAuthCheckRequestedToState();
    } else if (event is AuthLoginRequested) {
      yield* _mapAuthLoginRequestedToState(event);
    } else if (event is AuthLogoutRequested) {
      yield* _mapAuthLogoutRequestedToState();
    } else if (event is AuthClearError) {
      yield* _mapAuthClearErrorToState();
    }
  }

  Stream<AuthState> _mapAuthCheckRequestedToState() async* {
    emitLoading();
    
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        yield state.copyWith(
          isLoading: false,
          user: user,
          isAuthenticated: true,
        );
      } else {
        yield state.copyWith(
          isLoading: false,
          user: null,
          isAuthenticated: false,
        );
      }
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
    }
  }

  Stream<AuthState> _mapAuthLoginRequestedToState(AuthLoginRequested event) async* {
    emitLoading();
    
    try {
      final user = await _authRepository.login(
        email: event.email,
        password: event.password,
      );
      
      yield state.copyWith(
        isLoading: false,
        user: user,
        isAuthenticated: true,
        failure: null,
      );
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
    }
  }

  Stream<AuthState> _mapAuthLogoutRequestedToState() async* {
    emitLoading();
    
    try {
      await _authRepository.logout();
      
      yield state.copyWith(
        isLoading: false,
        user: null,
        isAuthenticated: false,
        failure: null,
      );
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
    }
  }

  Stream<AuthState> _mapAuthClearErrorToState() async* {
    yield state.copyWith(failure: null);
  }
}
