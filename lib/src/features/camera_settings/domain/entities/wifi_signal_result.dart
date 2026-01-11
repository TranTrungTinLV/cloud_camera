class WifiSignalResult {
  final bool success;
  final String? signalStrength; // ví dụ: "-56"
  final String? ssid; // ví dụ: "MyWifi" hoặc "Unknown"
  final String? error;

  const WifiSignalResult({required this.success, this.signalStrength, this.ssid, this.error});
}
