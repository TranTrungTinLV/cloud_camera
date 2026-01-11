import 'package:flutter/material.dart';

/// Circular action button for call actions (answer/decline/hangup)
class CallActionButton extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;
  final VoidCallback onPressed;
  final double size;
  final String? label;

  const CallActionButton({
    super.key,
    required this.icon,
    required this.backgroundColor,
    required this.onPressed,
    this.iconColor = Colors.white,
    this.size = 70,
    this.label,
  });

  /// Create answer button (green)
  factory CallActionButton.answer({
    required VoidCallback onPressed,
    String? label,
  }) {
    return CallActionButton(
      icon: Icons.call,
      backgroundColor: Colors.green,
      onPressed: onPressed,
      label: label ?? 'Answer',
    );
  }

  /// Create decline button (red)
  factory CallActionButton.decline({
    required VoidCallback onPressed,
    String? label,
  }) {
    return CallActionButton(
      icon: Icons.call_end,
      backgroundColor: Colors.red,
      onPressed: onPressed,
      label: label ?? 'Decline',
    );
  }

  /// Create hangup button (red)
  factory CallActionButton.hangup({
    required VoidCallback onPressed,
    String? label,
  }) {
    return CallActionButton(
      icon: Icons.call_end,
      backgroundColor: Colors.red,
      onPressed: onPressed,
      label: label ?? 'Hang Up',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          elevation: 4,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: Icon(
                icon,
                color: iconColor,
                size: size * 0.5,
              ),
            ),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 8),
          Text(
            label!,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

/// Animated ripple effect for incoming call
class CallRippleAnimation extends StatefulWidget {
  final Widget child;
  final Color color;

  const CallRippleAnimation({
    super.key,
    required this.child,
    this.color = Colors.green,
  });

  @override
  State<CallRippleAnimation> createState() => _CallRippleAnimationState();
}

class _CallRippleAnimationState extends State<CallRippleAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Ripple circles
            for (int i = 0; i < 3; i++)
              _buildRipple(i * 0.33),
            // Center child
            widget.child,
          ],
        );
      },
    );
  }

  Widget _buildRipple(double delay) {
    final animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval(delay, 1.0, curve: Curves.easeOut),
      ),
    );

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Container(
          width: 100 + (animation.value * 100),
          height: 100 + (animation.value * 100),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.color.withOpacity(1 - animation.value),
              width: 2,
            ),
          ),
        );
      },
    );
  }
}

