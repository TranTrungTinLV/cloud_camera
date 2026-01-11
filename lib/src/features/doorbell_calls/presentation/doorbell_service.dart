import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/datasources/doorbell_remote_datasource.dart';
import '../domain/entities/doorbell_call.dart';
import 'bloc/doorbell_bloc.dart';
import 'bloc/doorbell_event.dart';
import 'bloc/doorbell_state.dart';
import 'views/active_call_screen.dart';
import 'views/incoming_call_screen.dart';

/// Service to manage doorbell calls app-wide
/// Use this to initialize doorbell listening when app starts
class DoorbellService {
  static final DoorbellService _instance = DoorbellService._internal();
  factory DoorbellService() => _instance;
  DoorbellService._internal();

  static const _methodChannel = MethodChannel('tuya_doorbell');

  DoorbellBloc? _bloc;
  BuildContext? _context;
  StreamSubscription? _stateSubscription;
  bool _isShowingIncomingCall = false;

  /// Get or create the doorbell bloc
  DoorbellBloc get bloc {
    _bloc ??= DoorbellBloc();
    return _bloc!;
  }

  /// Initialize doorbell service with app context
  void initialize(BuildContext context) {
    _context = context;

    // Start listening immediately
    bloc.add(StartListeningEvent());

    // Subscribe to state changes to show UI
    _stateSubscription?.cancel();
    _stateSubscription = bloc.stream.listen(_handleStateChange);

    // 🔔 Set up handler for push notification events from native
    _setupPushNotificationHandler();
  }

  /// Set up handler for doorbell push notifications from MainActivity
  void _setupPushNotificationHandler() {
    _methodChannel.setMethodCallHandler((call) async {
      debugPrint('🔔 DoorbellService received method call: ${call.method}');

      if (call.method == 'onDoorbellPushReceived') {
        final args = call.arguments as Map?;
        if (args != null) {
          final deviceId = args['deviceId'] as String?;
          final messageId = args['messageId'] as String?;

          debugPrint('🔔 Push notification received: deviceId=$deviceId, messageId=$messageId');

          if (deviceId != null && messageId != null) {
            // Generate call from push notification
            bloc.add(GenerateCallFromPushEvent(
              deviceId: deviceId,
              messageType: 'ac_doorbell',
              messageId: messageId,
              startTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
            ));
          }
        }
      }
      return null;
    });
  }

  /// Clean up resources
  void dispose() {
    _stateSubscription?.cancel();
    bloc.add(StopListeningEvent());
    _bloc?.close();
    _bloc = null;
    _context = null;
    _isShowingIncomingCall = false;
  }

  /// Handle state changes to show/hide call UI
  void _handleStateChange(DoorbellState state) {
    final context = _context;
    if (context == null || !context.mounted) return;

    if (state is DoorbellIncomingCallState && !_isShowingIncomingCall) {
      _showIncomingCallScreen(context, state.call);
    } else if (state is DoorbellActiveCallState) {
      // Navigate to active call screen
      if (_isShowingIncomingCall) {
        // The incoming call screen will handle navigation via BlocListener
        return;
      }
      _showActiveCallScreen(context, state.call, state.deviceId);
    }
  }

  void _showIncomingCallScreen(BuildContext context, DoorbellCall call) {
    _isShowingIncomingCall = true;

    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (navContext, animation, secondaryAnimation) {
          return BlocProvider.value(
            value: bloc,
            child: IncomingCallScreen(
              call: call,
              onCallAnswered: () {
                _isShowingIncomingCall = false;
                // Active call screen will be shown by BlocListener
              },
              onCallEnded: () {
                _isShowingIncomingCall = false;
              },
            ),
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    ).then((_) {
      _isShowingIncomingCall = false;
    });
  }

  void _showActiveCallScreen(BuildContext context, DoorbellCall call, String deviceId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (navContext) {
          return BlocProvider.value(
            value: bloc,
            child: ActiveCallScreen(
              call: call,
              deviceId: deviceId,
              onCallEnded: () {},
            ),
          );
        },
      ),
    );
  }

  /// Manually trigger showing incoming call (e.g., from push notification)
  void showIncomingCall(BuildContext context, DoorbellCall call) {
    if (!_isShowingIncomingCall) {
      _showIncomingCallScreen(context, call);
    }
  }

  /// Handle push notification for doorbell
  Future<void> handlePushNotification({
    required BuildContext context,
    required String deviceId,
    required String messageType,
    required String messageId,
    required int startTime,
    String? cid,
  }) async {
    // Generate call model from push
    bloc.add(GenerateCallFromPushEvent(
      deviceId: deviceId,
      messageType: messageType,
      messageId: messageId,
      startTime: startTime,
      cid: cid,
    ));

    // Update context
    _context = context;
  }
}

/// Widget that provides doorbell functionality to the widget tree
class DoorbellProvider extends StatefulWidget {
  final Widget child;

  const DoorbellProvider({
    super.key,
    required this.child,
  });

  @override
  State<DoorbellProvider> createState() => _DoorbellProviderState();
}

class _DoorbellProviderState extends State<DoorbellProvider> {
  final _service = DoorbellService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _service.initialize(context);
    });
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _service.bloc,
      child: BlocListener<DoorbellBloc, DoorbellState>(
        listener: (context, state) {
          // Additional state handling can be added here
        },
        child: widget.child,
      ),
    );
  }
}
