import 'package:flutter/material.dart';

class ResultScranQrScr extends StatefulWidget {
  const ResultScranQrScr({super.key});

  @override
  State<ResultScranQrScr> createState() => _ResultScranQrScrState();
}

class _ResultScranQrScrState extends State<ResultScranQrScr> {
  late String? qrCode;
  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    qrCode = args?['qrCode'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text(qrCode!)));
  }
}
