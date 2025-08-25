import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yerase/gen/colors.gen.dart';

themeData() {
  return ThemeData(
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        foregroundColor: Colors.white,
      ),
    ),
    scaffoldBackgroundColor: Colors.black,
    colorSchemeSeed: ColorName.primaryColor,
  );
}
