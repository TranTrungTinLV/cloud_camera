import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/doorbell_call.dart';
import '../bloc/doorbell_bloc.dart';
import '../bloc/doorbell_event.dart';
import '../bloc/doorbell_state.dart';
import '../widgets/call_action_button.dart';

/// Active call screen with live view and controls
/// This screen embeds the live camera view during an active doorbell call
class ActiveCallScreen extends StatefulWidget {
  final DoorbellCall call;
  final String deviceId;
  final VoidCallback? onCallEnded;

  const ActiveCallScreen({
    super.key,
    required this.call,
    required this.deviceId,
    this.onCallEnded,
  });

  /// Navigate to active call screen
  static Future<void> show(
    BuildContext context, {
    required DoorbellCall call,
    required String deviceId,
    VoidCallback? onCallEnded,
  }) {
    return Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => ActiveCallScreen(
          call: call,
          deviceId: deviceId,
          onCallEnded: onCallEnded,
        ),
      ),
    );
  }

  @override
  State<ActiveCallScreen> createState() => _ActiveCallScreenState();
}

class _ActiveCallScreenState extends State<ActiveCallScreen> {
  bool _isMuted = false;
  bool _isTalkEnabled = false;
  bool _isConnecting = true;
  bool _hasError = false;
  Duration _callDuration = Duration.zero;
  late final Stopwatch _stopwatch;

  // MethodChannel for camera and talk control
  static const _cameraChannel = MethodChannel('tuya_camera_control');
  static const _talkChannel = MethodChannel('tuya_audio_talk_control');

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch()..start();
    _startTimer();
    _connectToCamera();
  }

  @override
  void dispose() {
    _disconnectCamera();
    super.dispose();
  }

  Future<void> _connectToCamera() async {
    try {
      setState(() => _isConnecting = true);

      // Connect to camera via MethodChannel
      await _cameraChannel.invokeMethod('openVideoStream', {
        'deviceId': widget.deviceId,
      });

      if (mounted) {
        setState(() {
          _isConnecting = false;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('❌ Error connecting to camera: $e');
      if (mounted) {
        setState(() {
          _isConnecting = false;
          _hasError = true;
        });
      }
    }
  }

  Future<void> _disconnectCamera() async {
    try {
      await _cameraChannel.invokeMethod('closeVideoStream', {
        'deviceId': widget.deviceId,
      });
    } catch (e) {
      debugPrint('❌ Error disconnecting camera: $e');
    }
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() {
          _callDuration = _stopwatch.elapsed;
        });
        return true;
      }
      return false;
    });
  }

  void _hangupCall() {
    context.read<DoorbellBloc>().add(HangupCallEvent(widget.call.messageId));
  }

  Future<void> _toggleMute() async {
    try {
      await _talkChannel.invokeMethod('setMute', {'mute': !_isMuted});
      setState(() {
        _isMuted = !_isMuted;
      });
    } catch (e) {
      debugPrint('❌ Error toggling mute: $e');
    }
  }

  Future<void> _toggleTalk() async {
    try {
      if (_isTalkEnabled) {
        await _talkChannel.invokeMethod('stopTwoWayTalk');
      } else {
        await _talkChannel.invokeMethod('startTwoWayTalk');
      }
      setState(() {
        _isTalkEnabled = !_isTalkEnabled;
      });
    } catch (e) {
      debugPrint('❌ Error toggling talk: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DoorbellBloc, DoorbellState>(
      listener: (context, state) {
        if (state is DoorbellCallEndedState || state is DoorbellListeningState) {
          widget.onCallEnded?.call();
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Live camera view (Native Platform View)
            _buildLiveView(),

            // Top bar with call info
            _buildTopBar(),

            // Bottom controls
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveView() {
    if (_hasError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Failed to connect to camera',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _connectToCamera,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_isConnecting) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text(
              'Connecting to doorbell...',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      );
    }

    // Native camera view
    return _buildNativeCameraView();
  }

  Widget _buildNativeCameraView() {
    final creationParams = {
      'devId': widget.deviceId,
      'channel': 0,
      'showLogo': false,
    };

    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black,
      child: AndroidView(
        viewType: 'tuya_camera_view',
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: (int id) {
          debugPrint('🔔 ActiveCallScreen: Platform view created for ${widget.deviceId}');
        },
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 8,
          left: 16,
          right: 16,
          bottom: 16,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.7),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          children: [
            // Device icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.doorbell,
                color: Colors.green,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            // Device info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.call.deviceName.isNotEmpty
                        ? widget.call.deviceName
                        : 'Doorbell',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _isConnecting ? Colors.orange : Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${_isConnecting ? "Connecting" : "Connected"} • ${_formatDuration(_callDuration)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: 24,
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).padding.bottom + 24,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withOpacity(0.9),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Mute button
            _buildControlButton(
              icon: _isMuted ? Icons.mic_off : Icons.mic,
              label: _isMuted ? 'Unmute' : 'Mute',
              isActive: !_isMuted,
              onTap: _toggleMute,
            ),
            // Hangup button
            CallActionButton.hangup(
              onPressed: _hangupCall,
              label: 'End Call',
            ),
            // Talk button
            _buildControlButton(
              icon: _isTalkEnabled ? Icons.record_voice_over : Icons.voice_over_off,
              label: _isTalkEnabled ? 'Talking' : 'Talk',
              isActive: _isTalkEnabled,
              activeColor: Colors.blue,
              onTap: _toggleTalk,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
    Color activeColor = Colors.green,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: isActive
              ? activeColor.withOpacity(0.2)
              : Colors.white.withOpacity(0.1),
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isActive ? activeColor : Colors.white38,
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                color: isActive ? activeColor : Colors.white70,
                size: 28,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: isActive ? activeColor : Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
