import 'package:flutter/material.dart';
import 'package:music_player/theme/text_theme.dart';

class AppTheme {
  static ThemeData get theme => ThemeData(
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(iconSize: 16, foregroundColor: Colors.white),
    ),
    iconTheme: IconThemeData(size: 16, color: Colors.white),
    textSelectionTheme: TextSelectionThemeData(cursorColor: Colors.grey),
    inputDecorationTheme: InputDecorationTheme(
      hintStyle: textTheme.labelSmall,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide(width: 1, color: Colors.grey),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide(width: 1, color: Colors.grey),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide(width: 1, color: Colors.grey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide(width: 1, color: Colors.grey),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(32),
        borderSide: BorderSide(width: 1, color: Colors.grey),
      ),
    ),
    scaffoldBackgroundColor: Colors.black,
    textTheme: textTheme,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.black,
      titleTextStyle: textTheme.titleSmall,
    ),
  );
}
