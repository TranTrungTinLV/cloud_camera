import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewUtils {
  final WebViewController controller;
  final void Function(bool isDark) onThemeChanged;

  WebviewUtils({required this.controller, required this.onThemeChanged});

  Future<void> syncThemeFromWeb() async {
    try {
      final result = await controller.runJavaScriptReturningResult(
        "document.documentElement.getAttribute('data-wp-dark-mode-scheme')",
      );

      final raw = result.toString();
      final scheme = raw.replaceAll('"', '');
      final isDark = scheme == "dark";

      onThemeChanged(isDark);
    } catch (e) {
      debugPrint("Error reading WordPress theme: $e");
    }
  }

  Future<void> syncLanguageToWeb(String languageCode, {int retryCount = 0}) async {
    try {
      final wpLangCode = _mapToWordPressLang(languageCode);
      
      final result = await controller.runJavaScriptReturningResult('''
        (function() {
          // Try Google Translate Widget
          var googleSelect = document.querySelector('select.goog-te-combo');
          if (googleSelect) {
            googleSelect.value = '$wpLangCode';
            googleSelect.dispatchEvent(new Event('change', { bubbles: true }));
            return 'success';
          }
          
          // Try flag links (data-lang attribute)
          var flagLangMap = {
            'vi': 'Vietnamese',
            'en': 'English',
            'ko': 'Korean',
            'ru': 'Russian'
          };
          var flagLang = flagLangMap['$wpLangCode'];
          if (flagLang) {
            var flagLink = document.querySelector('a[data-lang="' + flagLang + '"]');
            if (flagLink) {
              flagLink.click();
              return 'success';
            }
          }
          
          return 'not_ready';
        })();
      ''');
      
      final resultStr = result.toString().replaceAll('"', '');
      
      if (resultStr == 'not_ready' && retryCount < 10) {
        await Future.delayed(const Duration(milliseconds: 500));
        await syncLanguageToWeb(languageCode, retryCount: retryCount + 1);
      } else {
        debugPrint("Synced language to WordPress: $wpLangCode (attempt: ${retryCount + 1})");
      }
    } catch (e) {
      debugPrint("Error syncing language to WordPress: $e");
    }
  }

  String _mapToWordPressLang(String appLangCode) {
    final langMap = {
      'vi': 'vi',
      'en': 'en',
      'en_US': 'en',
      'vi_VN': 'vi',
      'ko': 'ko',
      'ko_KR': 'ko',
      'ru': 'ru',
      'ru_RU': 'ru',
    };
    return langMap[appLangCode] ?? appLangCode.split('_').first;
  }

  void initializeWebView({
    required String url,
    required void Function(bool isLoading) onLoading,
    required void Function(bool hasError) onError,
    String? languageCode,
  }) {
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => onLoading(true),
          onPageFinished: (_) async {
            onLoading(false);
            await syncThemeFromWeb();
            if (languageCode != null) {
              await syncLanguageToWeb(languageCode);
            }
          },
          onWebResourceError: (error) {
            if (error.url == url) {
              onError(true);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(url));
  }
}
