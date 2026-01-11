import 'package:camera_app/src/features/cloud_storage/cloud_storage.dart';

/// Dependency Injection container cho Cloud Storage feature
class CloudStorageInjection {
  // Singleton instances
  static CloudStorageDataSource? _dataSource;
  static CloudStorageRepository? _repository;
  static OpenPurchasePageUseCase? _openPurchasePageUseCase;
  static ListenCloudStorageEventsUseCase? _listenEventsUseCase;

  /// Lấy DataSource (singleton)
  static CloudStorageDataSource get dataSource {
    _dataSource ??= CloudStorageDataSourceImpl();
    return _dataSource!;
  }

  /// Lấy Repository (singleton)
  static CloudStorageRepository get repository {
    _repository ??= CloudStorageRepositoryImpl(dataSource);
    return _repository!;
  }

  /// Lấy OpenPurchasePageUseCase (singleton)
  static OpenPurchasePageUseCase get openPurchasePageUseCase {
    _openPurchasePageUseCase ??= OpenPurchasePageUseCase(repository);
    return _openPurchasePageUseCase!;
  }

  /// Lấy ListenCloudStorageEventsUseCase (singleton)
  static ListenCloudStorageEventsUseCase get listenEventsUseCase {
    _listenEventsUseCase ??= ListenCloudStorageEventsUseCase(repository);
    return _listenEventsUseCase!;
  }

  /// Tạo một instance mới của CloudStorageBloc
  static CloudStorageBloc createBloc() {
    return CloudStorageBloc(
      openPurchasePageUseCase: openPurchasePageUseCase,
      listenCloudStorageEventsUseCase: listenEventsUseCase,
    );
  }

  /// Reset tất cả singletons (dùng cho testing)
  static void reset() {
    _dataSource?.dispose();
    _dataSource = null;
    _repository = null;
    _openPurchasePageUseCase = null;
    _listenEventsUseCase = null;
  }
}
