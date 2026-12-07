import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';

class LoanRequestCard extends StatelessWidget {
  const LoanRequestCard({
    super.key,
    required this.item,
    required this.onViewDossier,
    required this.onFund,
  });

  final MarketplaceLoan item;
  final VoidCallback onViewDossier;
  final VoidCallback onFund;

  @override
  Widget build(BuildContext context) {
    final l = item.loan;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(item.initials),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.displayName,
                            style: AppText.h3.copyWith(fontSize: 17),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_outlined,
                          size: 17,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    Text(item.campusLine, style: AppText.bodySm),
                  ],
                ),
              ),
              const StatusChip.pending('Pending'),
            ],
          ),
          const SizedBox(height: 12),
          AppTile(
            child: Row(
              children: [
                const IconBadge(Icons.school_outlined, size: 38, radius: 19),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.purpose,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        'GPA: ${l.gpa.toStringAsFixed(2)} • ${l.sks} SKS',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          InfoGrid(
            items: [
              InfoItem('Loan Amount', formatRupiah(l.amount)),
              InfoItem('Tenor / Duration', '${l.tenorMonths} Months'),
              InfoItem('Installment / mo', formatRupiah(l.monthlyInstallment)),
              InfoItem(
                'Investor Yield (Est.)',
                '${item.investorApr.toStringAsFixed(1)}% APR',
                valueColor: AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Funded ${formatRupiah(l.fundedAmount)} of ${formatRupiah(l.amount)}',
                  style: AppText.bodySm,
                ),
              ),
              Text(
                '${(item.fundedRatio * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ProgressLine(value: item.fundedRatio, color: AppColors.primary),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.psychology_outlined,
                size: 15,
                color: AppColors.success,
              ),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'Sodalis AI Credit Metric',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '${l.aiScore} / 850',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: l.aiScore / 850),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'View Dossier',
                  icon: Icons.visibility_outlined,
                  variant: AppButtonVariant.soft,
                  height: 44,
                  fontSize: 13.5,
                  onPressed: onViewDossier,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Fund Loan',
                  icon: Icons.handshake_outlined,
                  height: 44,
                  fontSize: 13.5,
                  onPressed: onFund,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
