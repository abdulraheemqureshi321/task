import 'package:flutter/material.dart';

class R {
  final double w;  // screen width
  final double h;  // screen height

  R(BuildContext context)
      : w = MediaQuery.of(context).size.width,
        h = MediaQuery.of(context).size.height;

  bool get isMobile  => w < 600;
  bool get isTablet  => w >= 600 && w < 1024;
  bool get isDesktop => w >= 1024;

  // Font sizes — clamp prevents too small / too large
  double fs(double mobile, {double? tablet, double? desktop}) {
    if (isDesktop) return (desktop ?? tablet ?? mobile) * 1.0;
    if (isTablet)  return (tablet  ?? mobile) * 1.0;
    return mobile;
  }

  // Spacing
  double get xs => w * 0.020;   // ~8px
  double get sm => w * 0.030;   // ~12px
  double get md => w * 0.040;   // ~16px
  double get lg => w * 0.055;   // ~22px
  double get xl => w * 0.075;   // ~30px

  // Adaptive sizes
  double get imageH       => isDesktop ? 260 : isTablet ? 220 : h * 0.22;
  double get buttonH      => isDesktop ? 54  : isTablet ? 50  : 46;
  double get filterBarH   => isDesktop ? 58  : isTablet ? 54  : 48;
  double get radius       => isDesktop ? 18  : isTablet ? 16  : 14;
  double get hPad         => isDesktop ? w * 0.08 : isTablet ? w * 0.05 : w * 0.04;
  int    get gridCols     => isDesktop ? 3 : isTablet ? 2 : 1;

  // Auth form max width
  double get formMaxW     => isDesktop ? 500 : isTablet ? 460 : double.infinity;
}