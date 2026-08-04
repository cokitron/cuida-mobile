import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/datasources/auth_api_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/storage/session_store.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';

/// Wiring (standard 01): data is built here, presentation only sees the
/// domain abstraction. Tests override these providers with fakes.
final authApiDataSourceProvider = Provider<AuthApiDataSource>(
  (_) => AuthApiDataSource(),
);

final authSessionStoreProvider = Provider<SessionStore>(
  (_) => SecureSessionStore(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    datasource: ref.watch(authApiDataSourceProvider),
    store: ref.watch(authSessionStoreProvider),
  ),
);
