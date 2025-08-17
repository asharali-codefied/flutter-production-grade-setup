import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:relaxspa/core/error/failures.dart';

/// Base state for all BLoC states
abstract class BaseState extends Equatable {
  final bool isLoading;
  final Failure? failure;

  const BaseState({
    this.isLoading = false,
    this.failure,
  });

  @override
  List<Object?> get props => [isLoading, failure];

  /// Create a copy of this state with loading set to true
  BaseState copyWithLoading(bool isLoading);

  /// Create a copy of this state with failure set
  BaseState copyWithFailure(Failure? failure);

  /// Create a copy of this state
  BaseState copyWith({
    bool? isLoading,
    Failure? failure,
  });
}

/// Base BLoC class with common functionality
abstract class BaseBloc<Event, State extends BaseState> extends Bloc<Event, State> {
  BaseBloc(State initialState) : super(initialState);

  /// Handle errors and emit failure state
  void handleError(Object error, StackTrace stackTrace) {
    final failure = _mapErrorToFailure(error, stackTrace);
    emit(state.copyWithFailure(failure) as State);
  }

  /// Map different error types to Failure objects
  Failure _mapErrorToFailure(Object error, StackTrace stackTrace) {
    if (error is Failure) {
      return error;
    }

    // Handle other error types
    if (error.toString().contains('timeout')) {
      return const Failure.timeout(message: 'Request timed out');
    }

    if (error.toString().contains('network')) {
      return const Failure.network(message: 'Network error');
    }

    return Failure.unknown(
      message: 'An unexpected error occurred',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Emit loading state
  void emitLoading() {
    emit(state.copyWithLoading(true) as State);
  }

  /// Emit loaded state
  void emitLoaded() {
    emit(state.copyWithLoading(false) as State);
  }

  /// Emit error state
  void emitError(Failure failure) {
    emit(state.copyWithFailure(failure) as State);
  }

  /// Clear error state
  void clearError() {
    emit(state.copyWithFailure(null) as State);
  }

  /// Check if current state has an error
  bool get hasError => state.failure != null;

  /// Get current error message for user
  String? get errorMessage => state.failure?.userMessage;
}
