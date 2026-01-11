// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';

class BarcodeView extends StatefulWidget {
  const BarcodeView({super.key, required this.onQRViewCreated});
  final void Function(QRViewController) onQRViewCreated;

  @override
  State<BarcodeView> createState() => _BarcodeViewState();
}

class _BarcodeViewState extends State<BarcodeView> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  String? barcodeResult;

  void onQRViewCreated(QRViewController qrController) {
    setState(() {
      controller = qrController;
    });
    widget.onQRViewCreated(qrController);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: QRView(
            key: qrKey,
            onQRViewCreated: onQRViewCreated,
            overlay: QrScannerOverlayShape(
              borderColor: Colors.white,
              borderRadius: 10,
              borderLength: 30,
              borderWidth: 5,
              cutOutSize: 300,
            ),
          ),
        ),
      ],
    );
  }
}
