import 'package:relaxspa/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  /// Get current authenticated user
  Future<User?> getCurrentUser();

  /// Login with email and password
  Future<User> login({
    required String email,
    required String password,
  });

  /// Register new user
  Future<User> register({
    required String email,
    required String password,
    required String name,
  });

  /// Logout current user
  Future<void> logout();

  /// Refresh authentication token
  Future<bool> refreshToken();

  /// Check if user is authenticated
  Future<bool> isAuthenticated();

  /// Update user profile
  Future<User> updateProfile({
    required String userId,
    String? name,
    String? avatar,
  });

  /// Change password
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  /// Request password reset
  Future<void> requestPasswordReset(String email);

  /// Reset password with token
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });
}
