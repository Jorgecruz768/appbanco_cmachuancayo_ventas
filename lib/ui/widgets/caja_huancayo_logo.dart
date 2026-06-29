import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum CajaHuancayoLogoVariant { full, iconOnly }

enum CajaHuancayoLogoTone { onRed, onDark }

/// Logo oficial: imagen PNG para el símbolo + tipografía para "Caja Huancayo".
class CajaHuancayoLogo extends StatelessWidget {
  final CajaHuancayoLogoVariant variant;
  final CajaHuancayoLogoTone tone;
  final double height;

  const CajaHuancayoLogo({
    super.key,
    this.variant = CajaHuancayoLogoVariant.full,
    this.tone = CajaHuancayoLogoTone.onRed,
    this.height = 56,
  });

  Color get _textColor {
    switch (tone) {
      case CajaHuancayoLogoTone.onRed:
        return AppTheme.blanco;
      case CajaHuancayoLogoTone.onDark:
        return AppTheme.rojo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconSize = variant == CajaHuancayoLogoVariant.full ? height * 0.85 : height;

    final icon = Image.asset(
      'assets/images/logo_caja_huancayo_icon.png',
      height: iconSize,
      width: iconSize,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );

    if (variant == CajaHuancayoLogoVariant.iconOnly) {
      return icon;
    }

    final cajaSize = height * 0.34;
    final huancayoSize = height * 0.52;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        icon,
        SizedBox(width: height * 0.14),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Caja',
              style: TextStyle(
                color: _textColor,
                fontSize: cajaSize,
                fontWeight: FontWeight.w500,
                height: 1.0,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(height: height * 0.04),
            Text(
              'Huancayo',
              style: TextStyle(
                color: _textColor,
                fontSize: huancayoSize,
                fontWeight: FontWeight.w800,
                height: 1.0,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
