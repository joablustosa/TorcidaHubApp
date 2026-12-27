import 'package:flutter/material.dart';

/// Estilo 2: Electric Purple & Violet — Criatividade e Exclusividade
/// Cor primária: Roxo intenso (#4B0082). Destaque: Rosa choque (#E91E63).
class AppColors {
  // Cores principais do tema
  static const Color primary = Color(0xFF4B0082); // Roxo intenso / Violeta escuro
  static const Color primaryDark = Color(0xFF3A0066);
  static const Color primaryLight = Color(0xFF6A1B9A);
  static const Color accent = Color(0xFFE91E63); // Rosa choque (ação/destaque)
  static const Color accentLight = Color(0xFFF06292);

  static const Color white = Colors.white;
  static const Color grey = Colors.grey;

  // Gradientes (uso moderado)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4B0082), Color(0xFF6A1B9A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient accentGradient = LinearGradient(
    colors: [Color(0xFFE91E63), Color(0xFFF06292)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Cores de estado (manter sutis)
  static const Color success = Color(0xFF2E7D32);
  static const Color error = Color(0xFFC62828);
  static const Color warning = Color(0xFFEF6C00);
  static const Color info = Color(0xFF4B0082);

  // Cores de texto
  static const Color textPrimary = Colors.black87;
  static const Color textSecondary = Colors.black54;
  static const Color textLight = Colors.white;
  static const Color textLightSecondary = Colors.white70;

  // Cores de fundo
  static const Color background = Colors.white;
  static const Color surface = Color(0xFFFAFAFA);
  static const Color cardBackground = Colors.white;

  // Sombras
  static const List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black12,
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  // Bordas arredondadas
  static const BorderRadius cardBorderRadius = BorderRadius.all(Radius.circular(16));
  static const BorderRadius buttonBorderRadius = BorderRadius.all(Radius.circular(8));
}

class AppStyles {
  static const TextStyle heading1 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: AppColors.textLight,
  );
  static const TextStyle heading2 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: AppColors.textLight,
  );
  static const TextStyle body1 = TextStyle(
    fontSize: 16,
    color: AppColors.textLight,
  );
  static const TextStyle body2 = TextStyle(
    fontSize: 14,
    color: AppColors.textLightSecondary,
  );
  static const TextStyle button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.textLight,
  );
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  static const double iconSmall = 16.0;
  static const double iconMedium = 24.0;
  static const double iconLarge = 32.0;
  static const double iconXLarge = 48.0;
}
