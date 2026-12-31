import 'package:flutter/material.dart';

/// Variantes da marca Festa Pro.
enum BrandLogoVariant {
  /// Logo horizontal para fundos brancos ou claros.
  onLight('logo_fundo_claro', horizontal: true),

  /// Logo horizontal para fundos escuros.
  onDark('logo_fundo_escuro', horizontal: true),

  /// Logo horizontal branca, para fundos roxos ou fotos.
  white('logo_branca', horizontal: true),

  /// Símbolo roxo, funciona em fundos claros e escuros.
  symbol('simbolo'),

  /// Símbolo com calendário índigo, para fundos claros.
  symbolOnLight('simbolo_fundo_claro'),

  /// Símbolo branco, para fundos roxos ou escuros.
  symbolWhite('simbolo_branco'),

  /// Ícone do app com cantos arredondados.
  icon('icone'),

  /// Ícone do app sem cantos, para recortes (ex.: avatar circular).
  iconSquare('icone_quadrado');

  const BrandLogoVariant(this._file, {this.horizontal = false});

  final String _file;
  final bool horizontal;

  String get asset => 'assets/brand/$_file.png';

  double get aspectRatio => horizontal ? 771 / 180 : 1;
}

/// Exibe a logo, o símbolo ou o ícone do Festa Pro.
///
/// Informe apenas [width] ou [height] para manter a proporção original.
class BrandLogo extends StatelessWidget {
  final BrandLogoVariant variant;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;

  const BrandLogo({
    super.key,
    this.variant = BrandLogoVariant.onLight,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = variant.aspectRatio;
    final w = width ?? (height != null ? height! * ratio : null);
    final h = height ?? (width != null ? width! / ratio : null);

    return Image.asset(
      variant.asset,
      width: w,
      height: h,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Festa Pro',
    );
  }
}
