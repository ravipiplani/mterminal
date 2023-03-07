import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'color_schemes.g.dart';
import 'colors.dart';
import 'constants.dart';

final ThemeData kLightTheme = _buildLightTheme();
final ThemeData kDarkTheme = _buildDarkTheme();

ThemeData _buildLightTheme() {
  final base =
      ThemeData.light().copyWith(useMaterial3: true, colorScheme: lightColorScheme, primaryColor: kPrimaryLight, textTheme: GoogleFonts.baloo2TextTheme());
  return base.copyWith(
      appBarTheme: base.appBarTheme.copyWith(color: Colors.transparent, elevation: 0),
      tabBarTheme: base.tabBarTheme.copyWith(
        labelPadding: const EdgeInsets.symmetric(vertical: kPadding * 2),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(border: const OutlineInputBorder()),
      floatingActionButtonTheme:
          base.floatingActionButtonTheme.copyWith(elevation: 0, focusElevation: 0, hoverElevation: 0, highlightElevation: 0, disabledElevation: 0)
      // cardTheme: base.cardTheme.copyWith(
      //     elevation: 0,
      //     shape: RoundedRectangleBorder(
      //         side: BorderSide(color: darkColorScheme.onSurfaceVariant), borderRadius: const BorderRadius.all(Radius.circular(kCardRadius))))
      );
}

ThemeData _buildDarkTheme() {
  return ThemeData(useMaterial3: true, colorScheme: darkColorScheme, primaryColor: kPrimaryDark, textTheme: GoogleFonts.baloo2TextTheme());
}
