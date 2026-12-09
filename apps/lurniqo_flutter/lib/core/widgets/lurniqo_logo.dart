import 'package:flutter/material.dart';

/// The supplied LURNIQO brand mark.
class LurniqoLogo extends StatelessWidget {
  const LurniqoLogo({
    super.key,
    this.size = 40,
    this.semanticLabel = 'LURNIQO',
  });

  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: semanticLabel,
      child: Image.asset(
        'assets/branding/lurniqo_logo.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        excludeFromSemantics: true,
      ),
    );
  }
}
