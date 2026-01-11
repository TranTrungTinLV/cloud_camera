

library;

import 'dart:async';

import 'package:camera_app/generated/l10n.dart';

import 'package:camera_app/src/features/user_profile/utils/webview_utils.dart';
import 'package:camera_app/src/widgets/appBar/custom_appbar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:webview_flutter/webview_flutter.dart';

class CheckImeiScreen extends StatefulWidget {
  final String mainUrl;

  const CheckImeiScreen({super.key, required this.mainUrl});

  @override
  State<CheckImeiScreen> createState() => _CheckImeiScreenState();
}

class _CheckImeiScreenState extends State<CheckImeiScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  Timer? _themeTimer;

  WebviewUtils? _webviewUtils;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _themeTimer = Timer.periodic(const Duration(seconds: 1), (_) => _webviewUtils?.syncThemeFromWeb());
  }

  @override
  void dispose() {
    _themeTimer?.cancel();
    // TODO: implement dispose
    super.dispose();
  }

  void _initializeWebView() {
    final mainUrl = widget.mainUrl;
    final utils = WebviewUtils(
      controller: _controller = WebViewController(),
      onThemeChanged: (isDark) {

      },
    );

    _webviewUtils = utils;

    utils.initializeWebView(
      url: mainUrl,
      onLoading: (loading) {
        setState(() {
          _isLoading = loading;
          if (loading) _hasError = false;
        });
      },
      onError: (error) {
        setState(() {
          _hasError = error;
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = S.of(context);
    return Scaffold(
      appBar: CustomAppBar(title: 'Check Imei'),
      body: Stack(
        children: [
          if (!_hasError) WebViewWidget(controller: _controller) else _buildErrorWidget(),
          if (_isLoading) _buildLoadingWidget(),
        ],
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildErrorWidget() {
    final localizations = S.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64.sp, color: Colors.red),
          SizedBox(height: 16.h),
          Text(localizations!.cannot_load_page, style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600)),
          SizedBox(height: 8.h),
          Text(localizations.check_network_and_retry, style: TextStyle(fontSize: 14.sp, color: Colors.grey)),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _hasError = false;
              });
              _controller.reload();
            },
            child: Text(localizations.retry),
          ),
        ],
      ),
    );
  }
}
