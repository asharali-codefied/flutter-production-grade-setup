# RelaxSpa - Production-Grade Flutter App

A production-ready Flutter application with comprehensive error handling, robust API management, and scalable architecture.

## 🏗️ Architecture

This project follows **Clean Architecture** with **Feature-First** organization:

```
lib/
├── core/                    # Core functionality
│   ├── bloc/               # Base BLoC classes
│   ├── config/             # Environment configuration
│   ├── error/              # Error handling & failures
│   ├── network/            # API client & interceptors
│   ├── services/           # Core services
│   └── utils/              # Utilities & helpers
├── features/               # Feature modules
│   └── auth/               # Authentication feature
│       ├── data/           # Data layer
│       ├── domain/         # Domain layer
│       └── presentation/   # Presentation layer
└── main.dart              # App entry point
```

## 🚀 Features

### ✅ Production-Ready Setup
- **Environment Configuration**: Dev, Staging, Production environments
- **Error Handling**: Global error boundary, typed failures, user-friendly messages
- **Crash Prevention**: No red screens, proper fallbacks
- **Logging**: Structured logging with environment-aware levels
- **Monitoring**: Sentry integration for error tracking

### 🔧 API Layer
- **Dio with Interceptors**: Logging, auth, retry, error handling
- **Retrofit**: Type-safe API client generation
- **Retry Logic**: Exponential backoff for failed requests
- **Error Mapping**: Dio errors → typed failures

### 📱 State Management
- **BLoC Pattern**: Scalable state management
- **Hydrated BLoC**: State persistence across app restarts
- **Base BLoC**: Common functionality for all BLoCs
- **Error States**: Graceful failure handling

### 🔒 Authentication
- **Token Management**: Access & refresh token handling
- **Auto-refresh**: Automatic token refresh on 401 errors
- **Secure Storage**: Encrypted token storage
- **Session Management**: Proper logout & cleanup

### 🌐 Network Resilience
- **Connectivity Monitoring**: Real-time network status
- **Offline Support**: Offline-first architecture
- **Caching**: Intelligent data caching
- **Retry Policies**: Configurable retry strategies

## 🛠️ Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Generate Code
```bash
# Generate freezed models and Retrofit clients
flutter packages pub run build_runner build --delete-conflicting-outputs

# Watch for changes during development
flutter packages pub run build_runner watch
```

### 3. Environment Configuration
Create environment files in the project root:

**.env.dev**
```env
ENVIRONMENT=dev
API_BASE_URL=https://api-dev.relaxspa.com
API_TIMEOUT_SECONDS=30
MAX_RETRY_ATTEMPTS=3
ENABLE_DEBUG_LOGGING=true
CACHE_TTL_SECONDS=1800
ENABLE_OFFLINE_MODE=true
APP_NAME=RelaxSpa Dev
APP_VERSION=0.1.0
BUILD_NUMBER=1
SENTRY_DSN=your_sentry_dsn_here
```

**.env.staging**
```env
ENVIRONMENT=staging
API_BASE_URL=https://api-staging.relaxspa.com
API_TIMEOUT_SECONDS=30
MAX_RETRY_ATTEMPTS=3
ENABLE_DEBUG_LOGGING=true
CACHE_TTL_SECONDS=3600
ENABLE_OFFLINE_MODE=true
APP_NAME=RelaxSpa Staging
APP_VERSION=0.1.0
BUILD_NUMBER=1
SENTRY_DSN=your_sentry_dsn_here
```

**.env.prod**
```env
ENVIRONMENT=prod
API_BASE_URL=https://api.relaxspa.com
API_TIMEOUT_SECONDS=30
MAX_RETRY_ATTEMPTS=3
ENABLE_DEBUG_LOGGING=false
CACHE_TTL_SECONDS=7200
ENABLE_OFFLINE_MODE=true
APP_NAME=RelaxSpa
APP_VERSION=0.1.0
BUILD_NUMBER=1
SENTRY_DSN=your_sentry_dsn_here
```

### 4. Run the App
```bash
# Development
flutter run

# Production
flutter run --release
```

## 🧪 Testing

### Unit Tests
```bash
flutter test
```

### BLoC Tests
```bash
flutter test test/bloc/
```

### Integration Tests
```bash
flutter test integration_test/
```

## 📁 Project Structure

### Core Layer (`lib/core/`)

#### Error Handling (`lib/core/error/`)
- **failures.dart**: Typed failure classes for different error scenarios
- **error_boundary.dart**: Global error boundary widget

#### Configuration (`lib/core/config/`)
- **environment_config.dart**: Environment-specific configuration management

#### Network (`lib/core/network/`)
- **api_client.dart**: Retrofit-based API client
- **interceptors/**: Dio interceptors for logging, auth, retry, error handling

#### Services (`lib/core/services/`)
- **auth_service.dart**: Authentication token management
- **connectivity_service.dart**: Network connectivity monitoring

#### Utilities (`lib/core/utils/`)
- **logger.dart**: Structured logging utility
- **retry_policy.dart**: Retry logic with exponential backoff

### Feature Layer (`lib/features/`)

Each feature follows Clean Architecture:

```
feature/
├── data/           # Data layer (repositories, data sources)
├── domain/         # Domain layer (entities, repositories, use cases)
└── presentation/   # Presentation layer (BLoCs, widgets)
```

## 🔧 Key Components

### Error Handling
```dart
// Typed failures for different error scenarios
const failure = Failure.network(
  message: 'Connection error',
  statusCode: 500,
  endpoint: '/api/users',
);

// User-friendly error messages
print(failure.userMessage); // "Connection error. Please check your internet connection and try again."

// Check if error is retryable
print(failure.isRetryable); // true
```

### API Client
```dart
// Type-safe API calls with Retrofit
final apiClient = ApiClient(ApiClient.createDio());
final user = await apiClient.getUser('123');
```

### BLoC Pattern
```dart
// Base BLoC with common functionality
class MyBloc extends BaseBloc<MyEvent, MyState> {
  // Inherits error handling, loading states, etc.
}

// Error handling in BLoCs
try {
  final result = await repository.getData();
  emit(state.copyWith(data: result));
} catch (error, stackTrace) {
  handleError(error, stackTrace);
}
```

### Environment Configuration
```dart
// Access environment-specific settings
final apiUrl = EnvironmentConfig.apiBaseUrl;
final isDebug = EnvironmentConfig.isDebug;
final timeout = EnvironmentConfig.apiTimeout;
```

## 🚨 Error Handling Strategy

1. **Global Error Boundary**: Catches unhandled errors and prevents crashes
2. **Typed Failures**: Specific failure types for different error scenarios
3. **User-Friendly Messages**: Transformed error messages for end users
4. **Retry Logic**: Automatic retry for transient failures
5. **Sentry Integration**: Error tracking and monitoring

## 📊 Monitoring & Analytics

- **Sentry**: Error tracking and performance monitoring
- **Structured Logging**: Environment-aware logging levels
- **Network Monitoring**: Connectivity status tracking
- **Performance Metrics**: API response times, error rates

## 🔒 Security

- **Secure Token Storage**: Encrypted token storage
- **Network Security**: HTTPS enforcement
- **Input Validation**: Comprehensive input validation
- **Error Sanitization**: No sensitive data in error messages

## 🚀 Deployment

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 📝 Contributing

1. Follow the established architecture patterns
2. Write tests for new features
3. Use the provided error handling utilities
4. Follow the naming conventions
5. Update documentation for new features

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🤝 Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review the example implementations

---

**Built with ❤️ using Flutter and Clean Architecture principles**
