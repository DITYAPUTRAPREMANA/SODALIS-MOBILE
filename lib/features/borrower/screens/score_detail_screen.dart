import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class ScoreDetailScreen extends StatelessWidget {
  const ScoreDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PortalHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const _ScoreCard(),
                  const SizedBox(height: 16),
                  const _LoanTermsCard(),
                  const SizedBox(height: 16),
                  const _CreditFactorsCard(),
                  const SizedBox(height: 16),
                  const _OnboardingStepsCard(),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Accept & Submit Loan Application',
                    trailingIcon: Icons.arrow_forward,
                    height: 54,
                    onPressed: () {
                      // TODO(tim borrower): kirim persetujuan pengajuan ke API.
                      showInfo(context, 'Pengajuan pinjaman dikirim (simulasi).');
                      context.go(AppRoutes.borrowerDashboard);
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        children: [
          const StatusChip(
            'Pre-Approved for Financing',
            background: Color(0x3310B981),
            foreground: AppColors.mint,
            icon: Icons.check_circle,
          ),
          const SizedBox(height: 18),
          const ScoreRing(
            value: 745 / 850,
            size: 160,
            strokeWidth: 14,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '745',
                  style: TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: Colors.white, height: 1),
                ),
                SizedBox(height: 4),
                Text(
                  'TIER 1 • LOW RISK',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.mint),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text.rich(
            const TextSpan(
              text: 'Based on verified academic standing ',
              children: [
                TextSpan(
                  text: '(IPK 3.78, 21 SKS)',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                ),
                TextSpan(
                  text: ' and automated household underwriting, your loan application has officially qualified.',
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.textOnDark),
          ),
          const SizedBox(height: 16),
          const AppTile(
            color: Color(0x14FFFFFF),
            child: Row(
              children: [
                Icon(Icons.workspace_premium_outlined, color: Colors.white, size: 22),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Max Pre-Approved Limit', style: TextStyle(fontSize: 11.5, color: AppColors.textOnDark)),
                      Text(
                        'Rp 7.500.000',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                StatusChip(
                  '+50% Higher',
                  background: AppColors.successDark,
                  foreground: AppColors.mint,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanTermsCard extends StatelessWidget {
  const _LoanTermsCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              IconBadge(Icons.account_balance_wallet_outlined, size: 36, radius: 10),
              SizedBox(width: 10),
              Expanded(child: Text('Approved Loan Terms', style: AppText.h3)),
              StatusChip.info('Standard Tier'),
            ],
          ),
          const SizedBox(height: 16),
          const InfoGrid(
            separate: true,
            items: [
              InfoItem('Approved Principal', 'Rp 5.000.000', valueSize: 19),
              InfoItem('Financing Tenor', '6 Months', valueSize: 19),
              InfoItem('Interest Rate', '2.0% / month (flat)', valueSize: 14),
              InfoItem('Total Repayment', 'Rp 5.600.000', valueSize: 14),
            ],
          ),
          const SizedBox(height: 12),
          AppTile(
            color: AppColors.surfaceMid,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MONTHLY INSTALLMENT', style: AppText.label),
                      const SizedBox(height: 4),
                      Text.rich(
                        const TextSpan(
                          text: 'Rp 933.333',
                          children: [
                            TextSpan(
                              text: ' /mo',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                        style: AppText.h2.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const IconBadge(
                  Icons.event_note_outlined,
                  background: AppColors.primaryContainer,
                  foreground: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppTile(
            color: const Color(0xFFEFF4FF),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.bolt, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    const TextSpan(
                      text: 'Instant disbursement to your verified ',
                      children: [
                        TextSpan(text: 'BNI Account (•••• 8291)', style: TextStyle(fontWeight: FontWeight.w700)),
                        TextSpan(text: ' within 15 minutes of electronic document signoff.'),
                      ],
                    ),
                    style: AppText.bodySm.copyWith(color: AppColors.navy),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Factor {
  const _Factor(this.title, this.weight, this.points, this.value, this.detail, this.chip);

  final String title;
  final String weight;
  final String points;
  final double value;
  final String detail;
  final String chip;
}

class _CreditFactorsCard extends StatelessWidget {
  const _CreditFactorsCard();

  static const _factors = [
    _Factor('Academic Merit', '(Weight 40%)', '+38 / 40 pts', 0.95,
        'IPK 3.78 • 96% Class Attendance • 21 SKS', 'High Honor'),
    _Factor('Household Stability', '(Weight 30%)', '+26 / 30 pts', 0.87,
        'Rp 7.500.000/mo income • Permanent Residence', 'Verified'),
    _Factor('Repayment History', '(Weight 30%)', '+24 / 30 pts', 0.8,
        'Clean 12 months record • Zero defaults', 'Low Risk'),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              IconBadge(Icons.insights, size: 36, radius: 10),
              SizedBox(width: 10),
              Expanded(child: Text('Credit Factor Analysis', style: AppText.h3)),
              Text(
                'Explainable AI',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Automated statistical weighting synthesized from official academic and socioeconomic inputs.',
            style: AppText.bodySm,
          ),
          for (final f in _factors) ...[
            const SizedBox(height: 12),
            AppTile(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: f.title,
                            children: [
                              TextSpan(text: '  ${f.weight}', style: AppText.caption),
                            ],
                          ),
                          style: AppText.h3.copyWith(fontSize: 14),
                        ),
                      ),
                      Text(
                        f.points,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.successText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ProgressLine(value: f.value, color: AppColors.primary, height: 7),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: Text(f.detail, style: AppText.caption)),
                      const SizedBox(width: 8),
                      StatusChip.neutral(f.chip, fontSize: 10),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OnboardingStepsCard extends StatelessWidget {
  const _OnboardingStepsCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Remaining Onboarding Steps', style: AppText.h3),
          SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconBadge(Icons.check, background: AppColors.successDark, foreground: AppColors.mint, size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AI Eligibility Assessment', style: AppText.h3),
                    Text('Risk algorithm calibrated and credit threshold qualified.', style: AppText.bodySm),
                  ],
                ),
              ),
              Text(
                'Done',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.successText),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar('2', size: 32),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Fund Disbursement', style: AppText.h3),
                    Text('Automated transfer to your designated BNI account.', style: AppText.bodySm),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
