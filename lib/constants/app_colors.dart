import 'package:flutter/material.dart';

/// Identidade visual Festa Pro.
/// Cor primária: Roxo (#6C2BD9). Destaque: Roxo claro (#A855F7).
class AppColors {
  // Cores principais do tema
  static const Color primary = Color(0xFF6C2BD9); // Roxo principal (botões, links, item ativo)
  static const Color primaryDark = Color(0xFF5A21BA); // Hover
  static const Color primaryActive = Color(0xFF4A1A9C); // Pressionado
  static const Color primaryLight = Color(0xFFA855F7); // Gradientes e detalhes em fundo escuro
  static const Color primarySoft = Color(0xFFF3EEFD); // Fundo suave
  static const Color primaryBorder = Color(0xFFD9C8F7); // Borda suave
  static const Color accent = Color(0xFF4A1A9C); // Roxo com contraste para texto em fundo branco
  static const Color accentLight = Color(0xFFA855F7);

  static const Color dark = Color(0xFF080F1F); // Azul escuro
  static const Color tech = Color(0xFF3B82F6); // Azul tech

  static const Color white = Colors.white;
  static const Color grey = Colors.grey;

  // Gradientes (uso moderado)
  // primaryGradient recebe texto branco pequeno, por isso usa os tons escuros.
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryActive],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient accentGradient = LinearGradient(
    colors: [primary, accentLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Cores de estado (tons escuros para texto e fundos com texto branco)
  static const Color success = Color(0xFF15803D);
  static const Color successDark = Color(0xFF166534);
  static const Color successLight = Color(0xFF22C55E);
  static const Color successSoft = Color(0xFFF0FDF4);
  static const Color error = Color(0xFFC62828);
  static const Color warning = Color(0xFFC2410C);
  static const Color warningDark = Color(0xFF9A3412);
  static const Color warningLight = Color(0xFFF97316);
  static const Color warningSoft = Color(0xFFFFF7ED);
  static const Color info = Color(0xFF2563EB);
  static const Color infoSoft = Color(0xFFEFF6FF);

  // Cores de texto
  static const Color textPrimary = Color(0xFF080F1F);
  static const Color textSecondary = Colors.black54;
  static const Color textLight = Colors.white;
  static const Color textLightSecondary = Colors.white70;

  // Cores de fundo
  static const Color background = Colors.white;
  static const Color surface = Color(0xFFF8FAFC);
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
  static const BorderRadius cardBorderRadius = BorderRadius.all(Radius.circular(22));
  static const BorderRadius buttonBorderRadius = BorderRadius.all(Radius.circular(18));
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
