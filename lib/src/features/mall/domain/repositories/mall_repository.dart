/// Abstract repository for mall operations
abstract class MallRepository {
  /// Open mall with custom URL
  Future<void> openMallWithUrl(String url);

  /// Request mall entrance info
  Future<void> requestMallEntrance();

  /// Get mall home URL
  Future<String> getMallHomeUrl();
}

/// Enum for mall page types
enum MallPageTypeEnum {
  home,
  orders;

  String get value {
    switch (this) {
      case MallPageTypeEnum.home:
        return 'home';
      case MallPageTypeEnum.orders:
        return 'orders';
    }
  }
}
