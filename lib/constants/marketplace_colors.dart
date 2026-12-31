import 'package:flutter/material.dart';

/// Identidade visual do marketplace EncontraFesta.
/// Não usar estas cores na gestão Festa Pro.
class MarketplaceColors {
  static const Color background = Color(0xFFF8F9FA);
  static const Color action = Color(0xFF1967D2);
  static const Color actionPressed = Color(0xFF1557B0);
  static const Color text = Color(0xFF1F1F1F);
  static const Color textSecondary = Color(0xFF5F6368);
  static const Color white = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE8EAED);
  static const Color chip = Color(0xFFFFFFFF);
  static const Color chipSelected = Color(0xFFE8F0FE);
  static const Color sponsored = Color(0xFFFBBC05);
  static const Color whatsapp = Color(0xFF25D366);
  static const Color error = Color(0xFFC5221F);
  static const Color success = Color(0xFF188038);
  static const Color mutedFill = Color(0xFFEEF1F4);

  static const double radiusSm = 14;
  static const double radiusMd = 20;
  static const double radiusLg = 28;
  static const double radiusPill = 999;

  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 18,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> navShadow = [
    BoxShadow(
      color: Color(0x1A000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
