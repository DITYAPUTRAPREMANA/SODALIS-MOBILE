import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class _Check {
  const _Check(this.icon, this.title, this.status);

  final IconData icon;
  final String title;
  final String status;
}

class _NextStep {
  const _NextStep(this.title, this.subtitle, {this.current = false});

  final String title;
  final String subtitle;
  final bool current;
}

/// Akun berhasil diverifikasi, dipakai borrower dan investor.
class VerificationCompletedScreen extends StatelessWidget {
  const VerificationCompletedScreen({super.key, required this.isInvestor});

  final bool isInvestor;

  @override
  Widget build(BuildContext context) {
    final checks = isInvestor
        ? const [
            _Check(Icons.badge_outlined, 'National ID (e-KTP)', '100% Valid'),
            _Check(Icons.account_balance_wallet_outlined, 'BNI Custodian Escrow Account', 'Connected'),
            _Check(Icons.workspace_premium_outlined, 'Accredited Lending Tier', 'Tier 1 Verified'),
          ]
        : const [
            _Check(Icons.badge_outlined, 'Academic Transcript', '100% Valid'),
            _Check(Icons.school_outlined, 'GPA 3.78 • 21 Active Credits', 'PDDikti Valid'),
            _Check(Icons.account_balance_wallet_outlined, 'Student Escrow (BNI Virtual Account)', 'Connected'),
          ];
    final steps = isInvestor
        ? const [
            _NextStep('Identity & Investor KYC Approved',
                'Compliance verification completed through Dukcapil and financial regulatory screening.'),
            _NextStep('Dedicated BNI Escrow Account Active',
                'Secure custodian escrow opened for automated disbursements and direct installment returns.'),
            _NextStep('Start Funding Student Tuition',
                'Browse verified student loan applications backed by AI academic eligibility scores.',
                current: true),
          ]
        : const [
            _NextStep('Identity & Academic Data Validated',
                'Verification completed through Dukcapil and Ministry of Higher Education synchronization.'),
            _NextStep('Student BNI Escrow Account Active',
                'Direct payment gateway linked to university tuition treasury.'),
            _NextStep('Apply for Semester Tuition Financing',
                'Flexible installment tenors with zero hidden fees.',
                current: true),
          ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const StepProgress(
              label: 'Step 3 of 3',
              trailing: '100% Completed',
              value: 1,
              trailingDone: true,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: Column(
                        children: [
                          Image.asset(AppAssets.verifiedHero, width: 104, height: 104),
                          const SizedBox(height: 12),
                          StatusChip.neutral(
                            'Application ID: SOD-2025-${isInvestor ? '0843' : '0842'} • Verified Today',
                            dot: true,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Account Successfully Verified!',
                            textAlign: TextAlign.center,
                            style: AppText.h2,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Congratulations! Your identity and academic eligibility data have been '
                            'officially verified through the PDDikti higher education registry and '
                            'campus banking partner.',
                            textAlign: TextAlign.center,
                            style: AppText.body,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          isInvestor ? const _InvestorProfile() : const _BorrowerProfile(),
                          const SizedBox(height: 14),
                          AppTile(
                            child: Row(
                              children: [
                                IconBadge(
                                  isInvestor ? Icons.shield_outlined : Icons.account_balance,
                                  background: Colors.white,
                                  size: 40,
                                  radius: 10,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isInvestor ? 'Institutional & Retail Custody' : 'Udayana University',
                                        style: AppText.h3.copyWith(fontSize: 14),
                                      ),
                                      Text(
                                        isInvestor
                                            ? 'BNI Custodian Securities Escrow Account'
                                            : 'Bachelor of Information Technology / Informatics',
                                        style: AppText.bodySm,
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: AppColors.textSubtle),
                              ],
                            ),
                          ),
                          for (final c in checks) ...[
                            const SizedBox(height: 8),
                            AppTile(
                              color: AppColors.surfaceMid,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                              child: Row(
                                children: [
                                  Icon(c.icon, size: 19, color: AppColors.successDark),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      c.title,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ),
                                  const Icon(Icons.check, size: 15, color: AppColors.successText),
                                  const SizedBox(width: 3),
                                  Text(
                                    c.status,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.successText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Expanded(child: Text('Next Steps', style: AppText.h3)),
                              Text(
                                'All Documents Ready',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          for (final s in steps) ...[
                            const SizedBox(height: 14),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                s.current
                                    ? const IconBadge(
                                        Icons.arrow_forward,
                                        background: AppColors.navy,
                                        foreground: Colors.white,
                                        size: 28,
                                      )
                                    : const IconBadge(
                                        Icons.check,
                                        background: AppColors.surfaceHigh,
                                        foreground: AppColors.navy,
                                        size: 28,
                                      ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(s.title, style: AppText.h3.copyWith(fontSize: 14)),
                                      const SizedBox(height: 2),
                                      Text(s.subtitle, style: AppText.bodySm),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: AppButton(
                label: isInvestor ? 'Go to Investor Dashboard' : 'Go to Student Dashboard',
                trailingIcon: Icons.arrow_forward,
                onPressed: () => context.go(
                  isInvestor ? AppRoutes.preparingInvestor : AppRoutes.preparingBorrower,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BorrowerProfile extends StatelessWidget {
  const _BorrowerProfile();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(child: Text('Aditya Pratama Putra', style: AppText.h3)),
                  SizedBox(width: 4),
                  Icon(Icons.verified, size: 18, color: AppColors.primary),
                ],
              ),
              SizedBox(height: 2),
              Text('NIM: 13521094 • Semester 6', style: AppText.bodySm),
            ],
          ),
        ),
        StatusChip.info('Active 2024/2025'),
      ],
    );
  }
}

class _InvestorProfile extends StatelessWidget {
  const _InvestorProfile();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        InitialsAvatar('AP', size: 44),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aditya Pratama Putra', style: AppText.h3),
              SizedBox(height: 2),
              Text('Accredited Individual Investor', style: AppText.bodySm),
            ],
          ),
        ),
        StatusChip.info('2024/2025'),
      ],
    );
  }
}
