import 'dart:ui' as ui;

import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'language_event.dart';
part 'language_state.dart';

class LanguageBloc extends Bloc<LanguageEvent, LanguageState> {
  LanguageBloc() : super(const LanguageInitial(Locale('vi'))) {
    // Xử lý sự kiện thay đổi ngôn ngữ
    on<ChangeLanguage>((event, emit) async {
      await setItem(KeyStorage.languageKey, event.languageCode);

      if (event.languageCode.contains('_')) {
        final parts = event.languageCode.split('_');
        emit(LanguageChanged(Locale(parts[0], parts[1])));
      } else {
        emit(LanguageChanged(Locale(event.languageCode)));
      }
    });

    // Delay xử lý async để tránh add sự kiện trong constructor
    _loadInitialLanguage();
  }

  Future<void> _loadInitialLanguage() async {
    await Future.delayed(Duration.zero); // đảm bảo Bloc khởi tạo xong
    try {
      final langCode = await getItem(KeyStorage.languageKey);

      // Nếu đã có ngôn ngữ được lưu, dùng ngôn ngữ đó
      if (langCode?.isNotEmpty ?? false) {
        add(ChangeLanguage(langCode!));
        return;
      }

      // Nếu chưa có, tự động detect ngôn ngữ hệ thống
      final systemLocale = _getSystemLocale();
      final detectedLang = _mapLocaleToSupportedLanguage(systemLocale);

      debugPrint('🌍 System locale: $systemLocale');
      debugPrint('📱 Detected language: $detectedLang');

      add(ChangeLanguage(detectedLang));
    } catch (e) {
      debugPrint('⚠️ Error loading language, fallback to Vietnamese: $e');
      add(ChangeLanguage('vi'));
    }
  }

  /// Lấy ngôn ngữ hệ thống
  Locale _getSystemLocale() {
    // Thử lấy từ PlatformDispatcher trước
    final platformLocale = ui.PlatformDispatcher.instance.locale;
    if (platformLocale.languageCode.isNotEmpty) {
      return platformLocale;
    }

    // Fallback về tiếng Việt
    return const Locale('vi');
  }

  /// Map ngôn ngữ hệ thống sang ngôn ngữ được hỗ trợ
  String _mapLocaleToSupportedLanguage(Locale locale) {
    final languageCode = locale.languageCode.toLowerCase();

    // Chỉ hỗ trợ tiếng Việt, còn lại mặc định là tiếng Anh
    if (languageCode == 'vi') {
      return 'vi';
    }

    // Mặc định dùng tiếng Anh cho tất cả ngôn ngữ khác
    return 'en';
  }
}
