import 'package:flutter/material.dart';

class BrandTagStyle {
  const BrandTagStyle({required this.background, required this.foreground});

  final Color background;
  final Color foreground;
}

BrandTagStyle brandTagStyle(String brand) {
  final upper = brand.toUpperCase();
  if (upper.contains('CPS')) {
    return const BrandTagStyle(
      background: Color(0xFFFFF3CD),
      foreground: Color(0xFF856404),
    );
  }
  if (upper.contains('FLASH')) {
    return const BrandTagStyle(
      background: Color(0xFFFCE8E6),
      foreground: Color(0xFFC2410C),
    );
  }
  if (upper.contains('PETROMAX')) {
    return const BrandTagStyle(
      background: Color(0xFFE3F2FD),
      foreground: Color(0xFF1565C0),
    );
  }
  return const BrandTagStyle(
    background: Color(0xFFE9F5EF),
    foreground: Color(0xFF1B7F5C),
  );
}
