import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/doorbell_call.dart';
import '../bloc/doorbell_bloc.dart';
import '../bloc/doorbell_event.dart';
import '../bloc/doorbell_state.dart';
import '../widgets/call_action_button.dart';

/// Full screen incoming call UI
class IncomingCallScreen extends StatefulWidget {
  final DoorbellCall call;
  final VoidCallback? onCallAnswered;
  final VoidCallback? onCallEnded;

  const IncomingCallScreen({
    super.key,
    required this.call,
    this.onCallAnswered,
    this.onCallEnded,
  });

  /// Show as overlay
  static Future<void> show(
    BuildContext context, {
    required DoorbellCall call,
    VoidCallback? onCallAnswered,
    VoidCallback? onCallEnded,
  }) {
    return Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        pageBuilder: (context, animation, secondaryAnimation) {
          return IncomingCallScreen(
            call: call,
            onCallAnswered: onCallAnswered,
            onCallEnded: onCallEnded,
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    // Set status bar style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    // Pulse animation for avatar
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _answerCall() {
    context.read<DoorbellBloc>().add(AnswerCallEvent(widget.call.messageId));
  }

  void _declineCall() {
    context.read<DoorbellBloc>().add(RefuseCallEvent(widget.call.messageId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DoorbellBloc, DoorbellState>(
      listener: (context, state) {
        if (state is DoorbellActiveCallState) {
          widget.onCallAnswered?.call();
          Navigator.of(context).pop();
        } else if (state is DoorbellCallEndedState) {
          widget.onCallEnded?.call();
          Navigator.of(context).pop();
        } else if (state is DoorbellListeningState) {
          // Call was declined/ended, go back
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),

              // Device avatar with pulse animation
              _buildAvatar(),

              const SizedBox(height: 24),

              // Device name
              Text(
                widget.call.deviceName.isNotEmpty
                    ? widget.call.deviceName
                    : 'Doorbell',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Call status
              const Text(
                'Incoming Doorbell Call...',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 8),

              // Call time
              Text(
                _formatTime(widget.call.time),
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 14,
                ),
              ),

              const Spacer(),

              // Action buttons
              _buildActionButtons(),

              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ripple effects
              ...List.generate(3, (index) {
                return Container(
                  width: 140 + (index * 30),
                  height: 140 + (index * 30),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.green.withOpacity(0.3 - (index * 0.1)),
                      width: 2,
                    ),
                  ),
                );
              }),
              // Avatar
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green.shade700,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.doorbell,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return BlocBuilder<DoorbellBloc, DoorbellState>(
      builder: (context, state) {
        final isAnswering = state is DoorbellAnsweringState;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // Decline button
            CallActionButton.decline(
              onPressed: isAnswering ? () {} : _declineCall,
              label: 'Decline',
            ),
            // Answer button
            Opacity(
              opacity: isAnswering ? 0.5 : 1.0,
              child: CallActionButton.answer(
                onPressed: isAnswering ? () {} : _answerCall,
                label: isAnswering ? 'Connecting...' : 'Answer',
              ),
            ),
          ],
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return 'Just now';
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else {
      return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }
}
