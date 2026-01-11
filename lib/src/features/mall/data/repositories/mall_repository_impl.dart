import 'package:camera_app/src/features/mall/data/datasources/mall_platform_data_source.dart';
import 'package:camera_app/src/features/mall/domain/repositories/mall_repository.dart';

/// Implementation of MallRepository
class MallRepositoryImpl implements MallRepository {
  final MallPlatformDataSource _dataSource;

  MallRepositoryImpl(this._dataSource);

  @override
  Future<void> openMallWithUrl(String url) => _dataSource.requestMallPageWithUrl(url);

  @override
  Future<void> requestMallEntrance() => _dataSource.requestMallEntrance();

  @override
  Future<String> getMallHomeUrl() => _dataSource.getMallHomeUrl();
}
