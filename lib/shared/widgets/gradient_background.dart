import 'package:flutter/material.dart';
import '../../core/design_system.dart';

/// Beautiful gradient background widget using design system
class GradientBackground extends StatelessWidget {
  final Widget child;
  
  const GradientBackground({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: MetanoiaDesignSystem.backgroundGradient,
      ),
      child: child,
    );
  }
}

