import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_schemes.g.dart';
import 'colors.dart';
import 'constants.dart';

final ThemeData kLightTheme = _buildLightTheme();
final ThemeData kDarkTheme = _buildDarkTheme();

ThemeData _buildLightTheme() {
  final base =
      ThemeData.light().copyWith(useMaterial3: true, colorScheme: lightColorScheme, primaryColor: kPrimaryLight, textTheme: GoogleFonts.notoSansTextTheme());
  return base.copyWith(
      scaffoldBackgroundColor: Colors.white,
      tabBarTheme: base.tabBarTheme.copyWith(
        labelColor: lightColorScheme.onPrimaryContainer,
        labelPadding: const EdgeInsets.symmetric(vertical: kPadding * 2),
      ),
      indicatorColor: lightColorScheme.onPrimaryContainer,
      inputDecorationTheme: base.inputDecorationTheme.copyWith(border: const OutlineInputBorder()),
      cardTheme: base.cardTheme.copyWith(
          elevation: 0,
          shape: RoundedRectangleBorder(
              side: BorderSide(color: darkColorScheme.onSurfaceVariant), borderRadius: const BorderRadius.all(Radius.circular(kCardRadius)))));
}

ThemeData _buildDarkTheme() {
  return ThemeData(useMaterial3: true, colorScheme: darkColorScheme, primaryColor: kPrimaryDark, textTheme: GoogleFonts.notoSansTextTheme());
}
