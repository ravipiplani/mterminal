import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_schemes.g.dart';
import 'colors.dart';
import 'constants.dart';

final ThemeData kLightTheme = _buildLightTheme();
final ThemeData kDarkTheme = _buildDarkTheme();

ThemeData _buildLightTheme() {
  final base = ThemeData.light().copyWith(useMaterial3: true, colorScheme: lightColorScheme, textTheme: GoogleFonts.baloo2TextTheme());
  return base.copyWith(
    appBarTheme: base.appBarTheme.copyWith(color: Colors.transparent, elevation: 0),
    tabBarTheme: base.tabBarTheme.copyWith(
      labelPadding: const EdgeInsets.symmetric(vertical: kPadding * 2),
    ),
    inputDecorationTheme: base.inputDecorationTheme.copyWith(border: const OutlineInputBorder()),
    filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
            padding: MaterialStateProperty.all<EdgeInsets>(const EdgeInsets.symmetric(vertical: kButtonVerticalPadding, horizontal: 16.0)),
            shape: MaterialStateProperty.all<OutlinedBorder>(const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(kButtonRadius)))))),
    floatingActionButtonTheme:
        base.floatingActionButtonTheme.copyWith(elevation: 0, focusElevation: 0, hoverElevation: 0, highlightElevation: 0, disabledElevation: 0),
    cardTheme: base.cardTheme.copyWith(color: Colors.white, surfaceTintColor: Colors.white),
  );
}

ThemeData _buildDarkTheme() {
  return ThemeData(useMaterial3: true, colorScheme: darkColorScheme, primaryColor: kPrimaryDark, textTheme: GoogleFonts.baloo2TextTheme());
}
