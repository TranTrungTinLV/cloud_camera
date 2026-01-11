import 'package:flutter/material.dart';

class AppTheme {
  static const inter = 'Inter';

  /// Method helper để lấy màu text phù hợp với theme hiện tại
  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextColor : lightTextColor;
  }

  static Color getTextFeildColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? AppTheme.darkTextColor : AppTheme.lightTextSecondaryColor;
  }

  static Color getPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? lightPrimaryColor : lightPrimaryColor;
  }

  static Color getCard2Color(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? Color(0xff767676) : Color(0xffEDEDED);
  }

  static Color getBlueColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? lightSecondaryColor : lightSecondaryColor;
  }

  /// Method helper để lấy màu text phụ phù hợp với theme hiện tại
  static Color getSecondaryTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextSecondaryColor : lightTextSecondaryColor;
  }

  static Color getThirdTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? Color(0xffEDEDED) : Color(0xffA8A8A8);
  }

  static Color getSecondaryBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? Color(0xff4F4F4F) : Colors.white;
  }

  /// Method helper để lấy màu background phù hợp với theme hiện tại
  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkBackgroundColor : lightBackgroundColor;
  }

  static Color getDarkBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? Color(0xff4F4F4F) : const Color.fromARGB(255, 56, 55, 55);
  }

  static Color getSwitchColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppTheme.lightSecondButtonColor
        : AppTheme.lightPrimaryColor;
  }

  /// Method helper để lấy màu background phù hợp với theme hiện tại
  static Color getTopBarBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color.fromARGB(255, 71, 71, 71)
        : lightBackgroundColor;
  }

  static Color getIconColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkTextSecondaryColor : lightTextColor;
  }

  static Color getTextError(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? darkErrorColor : lightErrorColor;
  }

  /// Method helper để lấy màu surface phù hợp với theme hiện tại
  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? const Color.fromARGB(255, 47, 47, 47) : lightSurfaceColor;
  }

  // Light Theme Colors
  static const Color lightPrimaryColor = Color(0xffF1874C);
  static const Color lightSecondButtonColor = Color(0xFFFFCB05);

  // !
  static const Color lightCard2 = Color(0xFFFFFFFF);

  static Color darkOpacity = Colors.black.withOpacity(0.3);
  static const Color lightSecondaryColor = Color(0xFF03A9F4);
  static const Color lightBackgroundColor = Color(0xFFF5F5F5);
  static const Color lightSurfaceColor = Colors.white;
  static const Color lightErrorColor = Color(0xFFB00020);
  static const Color lightTextColor = Color(0xFF212121);
  static const Color lightTextSecondaryColor = Color(0xFF757575);

  // Dark Theme Colors
  static const Color darkPrimaryColor = Color(0xFF90CAF9);
  static const Color darkSecondaryColor = Color(0xFF64B5F6);
  static const Color darkSurfaceColor = Color(0xFF121212);
  static const Color darkErrorColor = Color(0xFFCF6679);
  static const Color darkTextColor = Color(0xFFE0E0E0);
  static const Color darkTextSecondaryColor = Color(0xFFB0B0B0);
  // ! Card Colors
  static const Color darkCard2 = Color(0xFF4F4F4F);
  static const Color darkUserCardColor = Color(0xFF1E1E1E);
  static const Color lightUserCardColor = Color(0xFFF5F5F5);
  static const Color lightTextFieldColor = Color(0xFFF5F5F5);
  static const Color darkBackgroundColor = Color(0xFF121212);

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: lightPrimaryColor,
    colorScheme: ColorScheme.light(
      primary: lightPrimaryColor,
      secondary: lightSecondaryColor,
      surface: lightSurfaceColor,
      error: lightErrorColor,
    ),
    scaffoldBackgroundColor: lightBackgroundColor,
    cardColor: lightSurfaceColor,
    extensions: <ThemeExtension<dynamic>>[
      const ThemeExtensionUserCard(userCardColor: lightSurfaceColor, card2Color: lightCard2),
    ],
    fontFamily: inter,
    textTheme: TextTheme(
      displayLarge: TextStyle(fontFamily: inter, fontSize: 32, fontWeight: FontWeight.bold, color: lightTextColor),
      displayMedium: TextStyle(fontFamily: inter, fontSize: 28, fontWeight: FontWeight.bold, color: lightTextColor),
      displaySmall: TextStyle(fontFamily: inter, fontSize: 24, fontWeight: FontWeight.bold, color: lightTextColor),
      headlineLarge: TextStyle(fontFamily: inter, fontSize: 20, fontWeight: FontWeight.bold, color: lightTextColor),
      headlineMedium: TextStyle(fontFamily: inter, fontSize: 18, fontWeight: FontWeight.bold, color: lightTextColor),
      headlineSmall: TextStyle(fontFamily: inter, fontSize: 16, fontWeight: FontWeight.bold, color: lightTextColor),
      titleLarge: TextStyle(fontFamily: inter, fontSize: 16, fontWeight: FontWeight.bold, color: lightTextColor),
      titleMedium: TextStyle(fontFamily: inter, fontSize: 14, fontWeight: FontWeight.bold, color: lightTextColor),
      titleSmall: TextStyle(fontFamily: inter, fontSize: 12, fontWeight: FontWeight.bold, color: lightTextColor),
      bodyLarge: TextStyle(fontFamily: inter, fontSize: 16, color: lightTextColor),
      bodyMedium: TextStyle(fontFamily: inter, fontSize: 14, color: lightTextColor),
      bodySmall: TextStyle(fontFamily: inter, fontSize: 12, color: lightTextSecondaryColor),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: lightPrimaryColor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    cardTheme: CardThemeData(
      color: lightSurfaceColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  // Dark
  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: darkPrimaryColor,
    colorScheme: ColorScheme.dark(
      primary: darkPrimaryColor,
      secondary: darkSecondaryColor,
      surface: darkSurfaceColor,
      error: darkErrorColor,
    ),
    extensions: <ThemeExtension<dynamic>>[
      const ThemeExtensionUserCard(userCardColor: darkSurfaceColor, card2Color: darkCard2),
    ],
    scaffoldBackgroundColor: darkBackgroundColor,
    cardColor: darkSurfaceColor,
    fontFamily: inter,

    textTheme: TextTheme(
      displayLarge: TextStyle(fontFamily: inter, fontSize: 50, fontWeight: FontWeight.bold, color: darkTextColor),
      displayMedium: TextStyle(fontFamily: inter, fontSize: 28, fontWeight: FontWeight.bold, color: darkTextColor),
      displaySmall: TextStyle(fontFamily: inter, fontSize: 24, fontWeight: FontWeight.bold, color: darkTextColor),
      headlineLarge: TextStyle(fontFamily: inter, fontSize: 20, fontWeight: FontWeight.bold, color: darkTextColor),
      headlineMedium: TextStyle(fontFamily: inter, fontSize: 18, fontWeight: FontWeight.bold, color: darkTextColor),
      headlineSmall: TextStyle(fontFamily: inter, fontSize: 16, fontWeight: FontWeight.bold, color: darkTextColor),
      titleLarge: TextStyle(fontFamily: inter, fontSize: 16, fontWeight: FontWeight.bold, color: darkTextColor),
      titleMedium: TextStyle(fontFamily: inter, fontSize: 14, fontWeight: FontWeight.bold, color: darkTextColor),
      titleSmall: TextStyle(fontFamily: inter, fontSize: 12, fontWeight: FontWeight.bold, color: darkTextColor),
      bodyLarge: TextStyle(fontFamily: inter, fontSize: 16, color: darkTextColor),
      bodyMedium: TextStyle(fontFamily: inter, fontSize: 14, color: darkTextColor),
      bodySmall: TextStyle(fontFamily: inter, fontSize: 12, color: darkTextSecondaryColor),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: darkSurfaceColor,
      foregroundColor: darkTextColor,
      elevation: 0,
      centerTitle: true,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: darkPrimaryColor,
        foregroundColor: darkBackgroundColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    cardTheme: CardThemeData(
      color: darkSurfaceColor,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );
}

class ThemeExtensionUserCard extends ThemeExtension<ThemeExtensionUserCard> {
  final Color userCardColor;
  final Color card2Color;
  const ThemeExtensionUserCard({required this.userCardColor, required this.card2Color});

  @override
  ThemeExtensionUserCard copyWith({Color? userCardColor, Color? card2Color}) {
    return ThemeExtensionUserCard(
      userCardColor: userCardColor ?? this.userCardColor,
      card2Color: card2Color ?? this.card2Color,
    );
  }

  @override
  ThemeExtensionUserCard lerp(ThemeExtensionUserCard? other, double t) {
    if (other is! ThemeExtensionUserCard) return this;
    return ThemeExtensionUserCard(
      userCardColor: Color.lerp(userCardColor, other.userCardColor, t)!,
      card2Color: Color.lerp(card2Color, other.card2Color, t)!,
    );
  }
}
