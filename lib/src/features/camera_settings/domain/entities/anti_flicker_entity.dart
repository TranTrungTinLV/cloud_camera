class AntiFlickerEntity {
  final bool isSupported;
  final String currentFrequency; // 50Hz hoặc 60Hz
  AntiFlickerEntity({required this.isSupported, required this.currentFrequency});
}
