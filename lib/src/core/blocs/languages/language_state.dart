part of 'language_bloc.dart';

abstract class LanguageState extends Equatable {
  const LanguageState();

  @override
  List<Object> get props => [];
}

// Trạng thái ban đầu với ngôn ngữ mặc định là tiếng Việt
class LanguageInitial extends LanguageState {
  final Locale locale;
  const LanguageInitial(this.locale);

  @override
  List<Object> get props => [locale];
}

// Trạng thái khi ngôn ngữ được thay đổi
class LanguageChanged extends LanguageState {
  final Locale locale;
  const LanguageChanged(this.locale);

  @override
  List<Object> get props => [locale];
}
