import 'package:flutter/material.dart';

class TouchOutSide extends StatefulWidget {
  final Widget child;
  const TouchOutSide({super.key, required this.child});

  @override
  State<TouchOutSide> createState() => _TouchOutSideState();
}

class _TouchOutSideState extends State<TouchOutSide> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: () => FocusScope.of(context).unfocus(), child: widget.child);
  }
}
