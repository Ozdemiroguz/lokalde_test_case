import 'package:dio/dio.dart';
import 'package:medifinder/core/network/api_service.dart';
import 'package:medifinder/core/network/dio_factory.dart';
import 'package:medifinder/core/network/mock_config.dart';
import 'package:medifinder/features/providers/data/datasources/providers_remote_data_source_impl.dart';
import 'package:medifinder/features/providers/data/mock/mock_interceptor.dart';
import 'package:medifinder/features/providers/data/repositories/providers_repository_impl.dart';
import 'package:medifinder/features/providers/domain/repositories/providers_repository.dart';

/// Composition root dependencies that should be created once per app run.
class AppDependencies {
  AppDependencies._({
    required this.mockConfig,
    required this.dio,
    required this.providersRepository,
  });

  factory AppDependencies.create() {
    final mockConfig = MockConfig();
    // This is the single switch point between the fake and a real backend.
    // There's no server in this case study, so the mock is always installed.
    // To go live: give `buildDio` the real `baseUrl` and drop the
    // `MockInterceptor` line — nothing else (data source, repository, cubits,
    // UI) changes, since they all just speak HTTP through `dio`.
    final dio = buildDio(
      additionalInterceptors: [MockInterceptor(config: mockConfig)],
    );
    final api = ApiService(dio);
    final providersRepository = ProvidersRepositoryImpl(
      ProvidersRemoteDataSourceImpl(api),
    );

    return AppDependencies._(
      mockConfig: mockConfig,
      dio: dio,
      providersRepository: providersRepository,
    );
  }

  final MockConfig mockConfig;
  final Dio dio;
  final ProvidersRepository providersRepository;

  void dispose() => dio.close(force: true);
}
