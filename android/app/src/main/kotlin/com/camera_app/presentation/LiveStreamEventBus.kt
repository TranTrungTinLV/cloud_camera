import io.flutter.plugin.common.EventChannel

object LiveStreamEventBus {
    var liveEventSink: EventChannel.EventSink? = null
}