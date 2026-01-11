part of 'mall_bloc.dart';

/// Base class for all mall events
sealed class MallEvent {
  const MallEvent();
}

/// Event to open mall - follows flow: requestMallEntrance -> getMallHomeUrl -> openMallWithUrl
class OpenMall extends MallEvent {
  const OpenMall();
}
