import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart' show HydratedBlocOverrides;

import 'package:relaxspa/core/config/environment_config.dart';
import 'package:relaxspa/core/error/error_boundary.dart';
import 'package:relaxspa/core/error/failures.dart';
import 'package:relaxspa/core/services/auth_service.dart';
import 'package:relaxspa/core/services/connectivity_service.dart';
import 'package:relaxspa/core/utils/logger.dart';
import 'package:relaxspa/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:relaxspa/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:relaxspa/core/network/api_client.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize environment configuration
  await EnvironmentConfig.initialize(Environment.dev);

  // Initialize Sentry for error reporting
  if (EnvironmentConfig.sentryDsn != null) {
    await SentryFlutter.init(
      (options) {
        options.dsn = EnvironmentConfig.sentryDsn;
        options.environment = EnvironmentConfig.environment.name;
        options.debug = EnvironmentConfig.isDebug;
        options.tracesSampleRate = EnvironmentConfig.isDebug ? 1.0 : 0.1;
      },
    );
  }

  // Initialize services
  await _initializeServices();

  // Initialize HydratedBloc for persistence
  final storage = await HydratedStorage.build(
    storageDirectory: await getTemporaryDirectory() as HydratedStorageDirectory,
  );

  // Run the app with error boundary
  runZonedGuarded(
    () {
      HydratedBloc.storage = storage;
      runApp(const RelaxSpaApp());
    },
    (error, stackTrace) {
      Logger.error('Unhandled error in main', null, error, stackTrace);
      if (EnvironmentConfig.sentryDsn != null) {
        Sentry.captureException(error, stackTrace: stackTrace);
      }
    },
  );
}

Future<void> _initializeServices() async {
  try {
    // Initialize auth service
    await AuthService().initialize();

    // Initialize connectivity service
    await ConnectivityService().initialize();

    Logger.info('All services initialized successfully');
  } catch (e, stackTrace) {
    Logger.error('Failed to initialize services', null, e, stackTrace);
    rethrow;
  }
}

class RelaxSpaApp extends StatelessWidget {
  const RelaxSpaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      child: MultiBlocProvider(
        providers: [
          // Core services
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              authRepository: AuthRepositoryImpl(
                apiClient: ApiClient(ApiClient.createDio()),
                authService: AuthService(),
              ),
            ),
          ),
          // Add more BLoCs here as needed
        ],
        child: MaterialApp(
          title: EnvironmentConfig.appName,
          debugShowCheckedModeBanner: EnvironmentConfig.isDebug,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          home: const HomePage(),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(EnvironmentConfig.appName),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Environment info
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'Environment: ${EnvironmentConfig.environment.name.toUpperCase()}',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text('API URL: ${EnvironmentConfig.apiBaseUrl}'),
                        Text('Debug Logging: ${EnvironmentConfig.enableDebugLogging}'),
                        Text('Offline Mode: ${EnvironmentConfig.enableOfflineMode}'),
                      ],
                    ),
                  ),
                ),

                // Auth status
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          'Authentication Status',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        Text('Authenticated: ${state.isAuthenticated}'),
                        if (state.user != null) ...[
                          Text('User: ${state.user!.name}'),
                          Text('Email: ${state.user!.email}'),
                        ],
                      ],
                    ),
                  ),
                ),

                // Loading indicator
                if (state.isLoading)
                  const CircularProgressIndicator(),

                // Error display
                if (state.failure != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.red[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Icon(Icons.error, color: Colors.red[700]),
                          const SizedBox(height: 8),
                          Text(
                            state.failure!.userMessage,
                            style: TextStyle(color: Colors.red[700]),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              context.read<AuthBloc>().add(AuthClearError());
                            },
                            child: const Text('Dismiss'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                // Action buttons
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(AuthCheckRequested());
                      },
                      child: const Text('Check Auth'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(
                          AuthLoginRequested(
                            email: 'test@example.com',
                            password: 'password',
                          ),
                        );
                      },
                      child: const Text('Login'),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                      },
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
