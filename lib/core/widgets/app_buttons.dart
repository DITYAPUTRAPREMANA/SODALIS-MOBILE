import 'package:flutter/material.dart';

import 'package:myapp/core/theme/app_colors.dart';
import 'package:myapp/core/theme/app_text_styles.dart';

enum AppButtonVariant { primary, dark, soft, outline, light, gradient }

/// Tombol standar Sodalis.
/// - primary  : biru (Apply Loan, Fund Loan)
/// - dark     : navy (Sign In, Complete Registration)
/// - soft     : ungu muda (Repayment, View Dossier)
/// - outline  : putih bergaris (Already Have an Account?)
/// - light    : putih tanpa garis (Pay Now di kartu gelap)
/// - gradient : navy -> biru (Start Academic Journey)
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.height = 52,
    this.expand = true,
    this.fontSize = 15,
    this.gradient = const LinearGradient(
      colors: [AppColors.brand, AppColors.brightBlue],
    ),
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final double height;
  final bool expand;
  final double fontSize;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    final (Color? bg, Color fg, BoxBorder? border, bool shadow) =
        switch (variant) {
          AppButtonVariant.primary => (AppColors.primary, Colors.white, null, true),
          AppButtonVariant.dark => (AppColors.navy, Colors.white, null, true),
          AppButtonVariant.soft => (AppColors.surfaceHigh, AppColors.navy, null, false),
          AppButtonVariant.outline => (
            Colors.white,
            AppColors.navy,
            Border.all(color: AppColors.outline),
            false,
          ),
          AppButtonVariant.light => (Colors.white, AppColors.navy, null, false),
          AppButtonVariant.gradient => (null, Colors.white, null, true),
        };
    final radius = BorderRadius.circular(12);
    final shadowColor = (bg ?? AppColors.brightBlue).withValues(alpha: 0.28);

    return SizedBox(
      width: expand ? double.infinity : null,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          gradient: bg == null ? gradient : null,
          borderRadius: radius,
          border: border,
          boxShadow: shadow
              ? [BoxShadow(color: shadowColor, blurRadius: 14, offset: const Offset(0, 5))]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 19, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(trailingIcon, size: 19, color: fg),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Teks yang bisa diklik (Sign In, Forgot Password?, See All, ...).
class AppLink extends StatelessWidget {
  const AppLink(
    this.text, {
    super.key,
    required this.onTap,
    this.style = AppText.link,
    this.trailingIcon,
  });

  final String text;
  final VoidCallback? onTap;
  final TextStyle style;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(text, style: style),
            if (trailingIcon != null)
              Icon(trailingIcon, size: (style.fontSize ?? 13) + 3, color: style.color),
          ],
        ),
      ),
    );
  }
}

/// "Already have an account? Sign In"
class AppLinkRow extends StatelessWidget {
  const AppLinkRow({
    super.key,
    required this.text,
    required this.linkText,
    required this.onTap,
  });

  final String text;
  final String linkText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: AppText.bodySm),
        AppLink(linkText, onTap: onTap),
      ],
    );
  }
}
