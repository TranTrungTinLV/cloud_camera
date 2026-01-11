class DeviceCapabilities {
  final bool hasPTZ;
  final bool hasPtzAdvanceCruise;
  final bool hasPtzAdvanceWatch;
  final bool hasShakingHead;
  final bool hasMotor;

  DeviceCapabilities({
    this.hasPTZ = false,
    this.hasPtzAdvanceCruise = false,
    this.hasPtzAdvanceWatch = false,
    this.hasShakingHead = false,
    this.hasMotor = false,
  });

  factory DeviceCapabilities.fromJson(Map<String, dynamic> json) {
    final functionList = json['FunctionList'] ?? {};
    final channelList = json['FunctionListAboutChannel']?['ChannelList']?['Channel'] ?? {};

    return DeviceCapabilities(
      hasPTZ: functionList['Motor'] == true,
      hasPtzAdvanceCruise: channelList['PTZ_Advance_Cruise'] == true,
      hasPtzAdvanceWatch: channelList['PTZ_Advance_Watch'] == true,
      hasShakingHead: functionList['ShakingHead'] == true,
      hasMotor: functionList['Motor'] == true,
    );
  }
}
