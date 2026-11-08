import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';

/// Data contoh permintaan pinjaman (nanti diganti data dari API).
class LoanRequest {
  const LoanRequest({
    required this.initials,
    required this.initialsDark,
    required this.borrowerId,
    required this.campus,
    required this.photo,
    required this.title,
    required this.target,
    required this.amount,
    required this.tenor,
    required this.installment,
    required this.investorYield,
    required this.score,
  });

  final String initials;
  final bool initialsDark;
  final String borrowerId;
  final String campus;
  final String photo;
  final String title;
  final String target;
  final String amount;
  final String tenor;
  final String installment;
  final String investorYield;
  final int score;
}

class LoanRequestCard extends StatelessWidget {
  const LoanRequestCard({
    super.key,
    required this.request,
    required this.onViewDossier,
    required this.onFund,
  });

  final LoanRequest request;
  final VoidCallback onViewDossier;
  final VoidCallback onFund;

  @override
  Widget build(BuildContext context) {
    final r = request;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(
                r.initials,
                background: r.initialsDark ? AppColors.navy : AppColors.primaryContainer,
                foreground: r.initialsDark ? Colors.white : AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text(r.borrowerId, style: AppText.h3.copyWith(fontSize: 17))),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_outlined, size: 17, color: AppColors.primary),
                      ],
                    ),
                    Text(r.campus, style: AppText.bodySm),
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
                ClipOval(child: Image.asset(r.photo, width: 38, height: 38, fit: BoxFit.cover)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.title,
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text),
                      ),
                      Text(r.target, style: AppText.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          InfoGrid(
            items: [
              InfoItem('Loan Amount', r.amount),
              InfoItem('Tenor / Duration', r.tenor),
              InfoItem('Installment / mo', r.installment),
              InfoItem('Investor Yield (Est.)', r.investorYield, valueColor: AppColors.success),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.psychology_outlined, size: 15, color: AppColors.success),
              const SizedBox(width: 4),
              const Expanded(
                child: Text(
                  'Sodalis AI Credit Metric',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
                ),
              ),
              Text(
                '${r.score} / 850',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.text),
              ),
              const SizedBox(width: 6),
              const StatusChip.dark('Approved', fontSize: 10),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: r.score / 850),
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
