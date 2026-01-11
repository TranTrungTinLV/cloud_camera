String generateRecordFilePath() {
  final timestamp = DateTime.now().millisecondsSinceEpoch;
  return '/storage/emulated/0/recordings/$timestamp.prv';
}
