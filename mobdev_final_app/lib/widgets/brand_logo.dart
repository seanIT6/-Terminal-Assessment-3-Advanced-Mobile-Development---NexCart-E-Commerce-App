import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows the real brand asset (no color filter) on a soft red tile.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.assetPath,
    this.size = 40,
  });

  final String assetPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.brandRed.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(size * 0.2),
        border: Border.all(color: AppTheme.brandRed.withValues(alpha: 0.2)),
      ),
      clipBehavior: Clip.antiAlias,
      padding: EdgeInsets.all(size * 0.06),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.image_outlined,
          size: size * 0.5,
          color: AppTheme.brandRed,
        ),
      ),
    );
  }
}
