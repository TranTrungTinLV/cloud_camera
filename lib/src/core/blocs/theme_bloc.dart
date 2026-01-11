import 'package:camera_app/src/core/constants/key.storage.dart';
import 'package:camera_app/src/core/utils/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeEvent {}

class SetThemeModeEvent extends ThemeEvent {
  final ThemeMode mode;
  SetThemeModeEvent(this.mode);
}

class ToggleThemeEvent extends ThemeEvent {}

class ThemeState {
  final ThemeMode mode;
  ThemeState({required this.mode});

  bool get isDark => mode == ThemeMode.dark;
}

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeState(mode: ThemeMode.light)) {
    on<SetThemeModeEvent>((event, emit) async {
      await saveThemeMode(event.mode); // lưu lại
      emit(ThemeState(mode: event.mode));
    });
  }
}

Future<void> saveThemeMode(ThemeMode mode) async {
  await setItem(KeyStorage.darkmode, mode.toString().split('.').last); // lưu: light, dark, system
}
