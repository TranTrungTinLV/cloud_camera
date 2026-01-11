/// Entity representing mall information
class MallInfoEntity {
  final bool enableMall;
  final String? mallURL;

  const MallInfoEntity({required this.enableMall, this.mallURL});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MallInfoEntity &&
          runtimeType == other.runtimeType &&
          enableMall == other.enableMall &&
          mallURL == other.mallURL;

  @override
  int get hashCode => Object.hash(enableMall, mallURL);
}
