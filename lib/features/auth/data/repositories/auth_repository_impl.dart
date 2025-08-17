import 'package:relaxspa/core/error/failures.dart';
import 'package:relaxspa/core/network/api_client.dart';
import 'package:relaxspa/core/services/auth_service.dart';
import 'package:relaxspa/core/utils/logger.dart';
import 'package:relaxspa/features/auth/domain/entities/user.dart';
import 'package:relaxspa/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;
  final AuthService _authService;

  AuthRepositoryImpl({
    required ApiClient apiClient,
    required AuthService authService,
  })  : _apiClient = apiClient,
        _authService = authService;

  @override
  Future<User?> getCurrentUser() async {
    try {
      if (!_authService.isLoggedIn) {
        return null;
      }

      final userId = _authService.getUserId();
      if (userId == null) {
        return null;
      }

      final response = await _apiClient.getUser(userId);
      return User.fromJson(response);
    } catch (e) {
      Logger.error('Failed to get current user', null, e);
      return null;
    }
  }

  @override
  Future<User> login({
    required String email,
    required String password,
  }) async {
    try {
      // TODO: Replace with actual login API call
      // For now, simulate a successful login
      final mockUser = User(
        id: '1',
        email: email,
        name: 'Test User',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save auth data
      await _authService.saveAuthData(
        accessToken: 'mock_access_token',
        refreshToken: 'mock_refresh_token',
        userId: mockUser.id,
        userEmail: mockUser.email,
      );

      Logger.info('User logged in successfully', {'email': email});
      return mockUser;
    } catch (e) {
      Logger.error('Login failed', {'email': email}, e);
      throw const Failure.unauthorized(message: 'Invalid credentials');
    }
  }

  @override
  Future<User> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // TODO: Replace with actual register API call
      final mockUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        name: name,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save auth data
      await _authService.saveAuthData(
        accessToken: 'mock_access_token',
        refreshToken: 'mock_refresh_token',
        userId: mockUser.id,
        userEmail: mockUser.email,
      );

      Logger.info('User registered successfully', {'email': email});
      return mockUser;
    } catch (e) {
      Logger.error('Registration failed', {'email': email}, e);
      throw const Failure.validation(message: 'Registration failed');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _authService.logout();
      Logger.info('User logged out successfully');
    } catch (e) {
      Logger.error('Logout failed', null, e);
      throw const Failure.unknown(message: 'Logout failed');
    }
  }

  @override
  Future<bool> refreshToken() async {
    try {
      return await _authService.refreshToken();
    } catch (e) {
      Logger.error('Token refresh failed', null, e);
      return false;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    return _authService.isLoggedIn;
  }

  @override
  Future<User> updateProfile({
    required String userId,
    String? name,
    String? avatar,
  }) async {
    try {
      // TODO: Replace with actual update profile API call
      final currentUser = await getCurrentUser();
      if (currentUser == null) {
        throw const Failure.unauthorized(message: 'User not authenticated');
      }

      final updatedUser = currentUser.copyWith(
        name: name ?? currentUser.name,
        avatar: avatar ?? currentUser.avatar,
        updatedAt: DateTime.now(),
      );

      Logger.info('Profile updated successfully', {'userId': userId});
      return updatedUser;
    } catch (e) {
      Logger.error('Profile update failed', {'userId': userId}, e);
      rethrow;
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      // TODO: Replace with actual change password API call
      Logger.info('Password changed successfully');
    } catch (e) {
      Logger.error('Password change failed', null, e);
      throw const Failure.validation(message: 'Password change failed');
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      // TODO: Replace with actual password reset request API call
      Logger.info('Password reset requested', {'email': email});
    } catch (e) {
      Logger.error('Password reset request failed', {'email': email}, e);
      throw const Failure.unknown(message: 'Password reset request failed');
    }
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      // TODO: Replace with actual password reset API call
      Logger.info('Password reset successfully');
    } catch (e) {
      Logger.error('Password reset failed', null, e);
      throw const Failure.validation(message: 'Password reset failed');
    }
  }
}
