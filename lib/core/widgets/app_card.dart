import 'package:flutter/material.dart';

import 'package:myapp/core/theme/app_colors.dart';

const kCardShadow = [
  BoxShadow(color: Color(0x100B1B3F), blurRadius: 16, offset: Offset(0, 4)),
];

/// Kartu putih standar dengan sudut membulat dan bayangan halus.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.color = AppColors.surface,
    this.gradient,
    this.radius = 16,
    this.border,
    this.shadow = true,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final Gradient? gradient;
  final double radius;
  final BoxBorder? border;
  final bool shadow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? color : null,
        gradient: gradient,
        borderRadius: borderRadius,
        border: border,
        boxShadow: shadow ? kCardShadow : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Kotak ungu muda di dalam kartu (untuk ringkasan angka, info, dsb).
class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.margin,
    this.color = AppColors.surfaceLow,
    this.radius = 12,
    this.border,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final Color color;
  final double radius;
  final BoxBorder? border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: padding,
      margin: margin,
      color: color,
      radius: radius,
      border: border,
      shadow: false,
      onTap: onTap,
      child: child,
    );
  }
}
