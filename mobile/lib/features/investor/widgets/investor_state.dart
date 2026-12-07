import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';

class InvestorErrorBanner extends StatelessWidget {
  const InvestorErrorBanner({super.key, required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppTile(
        color: AppColors.errorBg,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.error_outline, size: 18, color: AppColors.error),
                SizedBox(width: 8),
                Text(
                  'Gagal memuat data investor',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              message,
              style: const TextStyle(fontSize: 12, color: AppColors.error),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 8),
              AppLink('Coba lagi', onTap: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

class InvestorEmptyState extends StatelessWidget {
  const InvestorEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icon, size: 44, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(title, style: AppText.h3),
          const SizedBox(height: 4),
          Text(message, textAlign: TextAlign.center, style: AppText.bodySm),
        ],
      ),
    );
  }
}
