/// -------------------------------------------------------------------------
/// 📁 File: lib/src/features/user_profile/presentation/views/support_webview_screen.dart
///
/// ✅ Mục đích:
/// Màn hình hiển thị trang hỗ trợ khách hàng qua WebView
///
/// ✅ Chức năng:
/// - Hiển thị trang web hỗ trợ trong WebView
/// - Hiển thị loading khi đang tải trang
/// - Xử lý lỗi khi không thể tải trang
/// -------------------------------------------------------------------------

library;

import 'dart:async';

import 'package:camera_app/generated/l10n.dart';
import 'package:camera_app/src/config/app_urls.dart';
import 'package:camera_app/src/core/blocs/languages/language_bloc.dart';
import 'package:camera_app/src/core/theme/app_theme.dart';
import 'package:camera_app/src/features/user_profile/utils/webview_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:webview_flutter/webview_flutter.dart';

class UserGuideScreen extends StatefulWidget {
  final String? title;

  const UserGuideScreen({super.key, this.title});

  @override
  State<UserGuideScreen> createState() => _UserGuideScreenState();
}

class _UserGuideScreenState extends State<UserGuideScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  Timer? _themeTimer;
  bool _isWebDark = false;
  WebviewUtils? _webviewUtils;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _themeTimer = Timer.periodic(const Duration(milliseconds: 2), (_) => _webviewUtils?.syncThemeFromWeb());
  }

  @override
  void dispose() {
    _themeTimer?.cancel();
    // TODO: implement dispose
    super.dispose();
  }

  void _initializeWebView() {
    final mainUrl = AppUrls.userGuideUrl;
    final utils = WebviewUtils(
      controller: _controller = WebViewController(),
      onThemeChanged: (isDark) {
        setState(() => _isWebDark = isDark);
      },
    );

    _webviewUtils = utils;

    final languageState = context.read<LanguageBloc>().state;
    String? languageCode;
    if (languageState is LanguageChanged) {
      languageCode = languageState.locale.languageCode;
    } else if (languageState is LanguageInitial) {
      languageCode = languageState.locale.languageCode;
    }

    utils.initializeWebView(
      url: mainUrl,
      languageCode: languageCode,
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
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _isWebDark ? Colors.black.withAlpha(200) : Colors.white.withAlpha(200),
        title: Text(
          localizations?.user_guide ?? "Hướng dẫn sử dụng",
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(fontSize: 20, color: _isWebDark ? Colors.white : Colors.black),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppTheme.lightSecondButtonColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.lightSecondButtonColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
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
          SizedBox(height: 8.h),
          Text(
            localizations?.network_error ?? "Vui lòng kiểm tra kết nối mạng và thử lại",
            style: TextStyle(fontSize: 14.sp, color: Colors.grey),
          ),
          SizedBox(height: 24.h),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _hasError = false;
              });
              _controller.reload();
            },
            child: Text(localizations!.retry),
          ),
        ],
      ),
    );
  }
}
