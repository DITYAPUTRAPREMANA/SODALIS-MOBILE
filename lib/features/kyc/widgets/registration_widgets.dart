import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';

/// "✓ Step 1 Role ———— (2) Step 2 of 2 Personal Data"
class RegistrationStepper extends StatelessWidget {
  const RegistrationStepper({super.key, required this.stepTwoLabel});

  final String stepTwoLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: AppColors.surfaceHigh, shape: BoxShape.circle),
          child: const Icon(Icons.check, size: 16, color: AppColors.primary),
        ),
        const SizedBox(width: 8),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Step 1', style: AppText.caption),
            Text(
              'Role',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textMuted),
            ),
          ],
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: AppColors.primary,
          ),
        ),
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.navy, shape: BoxShape.circle),
          child: const Text(
            '2',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 2 of 2',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primary),
            ),
            Text(
              stepTwoLabel,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy),
            ),
          ],
        ),
      ],
    );
  }
}

/// Judul kartu registrasi: ikon + judul + deskripsi.
class RegistrationTitle extends StatelessWidget {
  const RegistrationTitle({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon, background: const Color(0xFFE5E9F0), size: 48, radius: 12),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.h3.copyWith(fontSize: 18)),
              const SizedBox(height: 2),
              Text(subtitle, style: AppText.bodySm),
            ],
          ),
        ),
      ],
    );
  }
}

/// Label kecil di kanan field ("Verified ID", "Max 5MB").
class FieldHint extends StatelessWidget {
  const FieldHint(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AppColors.primary),
    );
  }
}
