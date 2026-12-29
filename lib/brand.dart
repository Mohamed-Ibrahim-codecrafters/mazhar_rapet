import 'package:flutter/material.dart';

/// Shared TIBR brand palette, sampled from the supplied logo.
abstract final class BrandColors {
  static const black = Color(0xFF05090D);
  static const kohley = Color.fromARGB(255, 4, 16, 27);
  static const teal = Color(0xFF07566A);
  static const deepTeal = Color(0xFF064354);
  static const nightTeal = Color(0xFF092B35);
  static const gold = Color(0xFFC1A15B);
  static const background = Color(0xFFF5F5F1);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF17323B);
  static const muted = Color(0xFF64767B);
  static const outline = Color(0xFFD9E1DE);
  static const tealSoft = Color(0xFFE8F0F1);
}

abstract final class BrandGradients {
  static const page = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      BrandColors.black,
      BrandColors.nightTeal,
      BrandColors.deepTeal,
      BrandColors.teal,
      Color(0xFF17140D),
    ],
    stops: [0, .22, .5, .78, 1],
  );

  static const appBar = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [BrandColors.black, BrandColors.deepTeal, BrandColors.teal],
  );

  static const card = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [BrandColors.deepTeal, BrandColors.teal],
  );
}
