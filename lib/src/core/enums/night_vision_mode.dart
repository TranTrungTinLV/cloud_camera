/// Enum cho chế độ nhìn đêm (nightvision_mode)
/// Giá trị: auto, ir_mode, color_mode
enum NightVisionMode {
  auto('auto', 'Tự động'),
  irMode('ir_mode', 'Chế độ hồng ngoại'),
  colorMode('color_mode', 'Chế độ màu');

  const NightVisionMode(this.value, this.displayName);

  final String value;
  final String displayName;

  /// Tạo enum từ string value (hỗ trợ cả numeric và string values)
  static NightVisionMode fromValue(String value) {
    switch (value) {
      // Numeric values từ DP
      case '0':
        return NightVisionMode.auto;
      case '1':
        return NightVisionMode.irMode;
      case '2':
        return NightVisionMode.colorMode;
      // String values
      case 'auto':
        return NightVisionMode.auto;
      case 'ir_mode':
        return NightVisionMode.irMode;
      case 'color_mode':
        return NightVisionMode.colorMode;
      default:
        return NightVisionMode.auto; // mặc định
    }
  }

  /// Lấy tất cả giá trị có thể
  static List<NightVisionMode> get allModes => NightVisionMode.values;
}
