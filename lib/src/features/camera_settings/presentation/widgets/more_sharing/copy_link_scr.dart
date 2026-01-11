import 'package:flutter/material.dart';

class ShareLinkDeviceScreen extends StatefulWidget {
  const ShareLinkDeviceScreen({super.key});

  @override
  State<ShareLinkDeviceScreen> createState() => _ShareLinkDeviceScreenState();
}

class _ShareLinkDeviceScreenState extends State<ShareLinkDeviceScreen> {
  late String? title;
  @override
  void didChangeDependencies() {
    // TODO: implement didChangeDependencies
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    title = args?['title'] ?? 'Share Link Device';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title!, style: Theme.of(context).textTheme.titleLarge),
        iconTheme: IconThemeData(color: Theme.of(context).colorScheme.secondary),
      ),
      body: Center(child: Text('This is the Share Link Device screen.', style: Theme.of(context).textTheme.bodyLarge)),
    );
  }
}
