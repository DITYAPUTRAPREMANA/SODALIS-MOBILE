import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/widgets/loan_request_card.dart';
import 'package:myapp/routes/app_router.dart';

class InvestorDashboardScreen extends StatelessWidget {
  const InvestorDashboardScreen({super.key});

  static const _requests = [
    LoanRequest(
      initials: 'UI',
      initialsDark: true,
      borrowerId: 'Borrower #1084',
      campus: 'Comp. Science • Univ. Indonesia',
      photo: AppAssets.photoBorrower1084,
      title: 'Final Thesis Hardware & Lab Fees',
      target: 'Target Graduation: Q4 2025 (GPA: 3.84)',
      amount: 'Rp 5.000.000',
      tenor: '12 Months',
      installment: 'Rp 458.333',
      investorYield: '9.5% APR',
      score: 745,
    ),
    LoanRequest(
      initials: 'ITB',
      initialsDark: false,
      borrowerId: 'Borrower #1092',
      campus: 'Data Science • Inst. Teknologi Bandung',
      photo: AppAssets.photoBorrower1092,
      title: 'AWS Cloud Certification & Tuition',
      target: 'Target Graduation: Q2 2026 (GPA: 3.91)',
      amount: 'Rp 7.500.000',
      tenor: '6 Months',
      installment: 'Rp 1.314.500',
      investorYield: '10.2% APR',
      score: 720,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.investor(current: 0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(isInvestor: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const Row(
                    children: [
                      Expanded(child: Text('Welcome, Arya 👋', style: AppText.h1)),
                      StatusChip(
                        'Accredited',
                        background: AppColors.surfaceHigh,
                        foreground: AppColors.navy,
                        icon: Icons.verified,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Flexible(
                        child: Text('SODALIS Institutional & Micro-Lending Portal', style: AppText.bodySm),
                      ),
                      SizedBox(width: 6),
                      LiveDot(''),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _CapitalCard(),
                  const SizedBox(height: 12),
                  const IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _SmallStat(
                            title: 'Active Loans',
                            icon: Icons.folder_shared_outlined,
                            value: '3 Loans',
                            footer: LiveDot('2 Repaying • 1 Underwriting', color: AppColors.primary),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _SmallStat(
                            title: 'Total Yield Paid',
                            icon: Icons.insights,
                            value: 'Rp 2.033.332',
                            valueColor: AppColors.success,
                            footer: Row(
                              children: [
                                Icon(Icons.verified_outlined, size: 14, color: AppColors.successText),
                                SizedBox(width: 4),
                                Text(
                                  '98.2% On-time',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const SectionLabel('Quick Actions'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.person_search_outlined,
                          label: 'Browse\nStudents',
                          highlighted: true,
                          onTap: () => context.go(AppRoutes.marketplace),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.pie_chart_outline,
                          label: 'My Portfolio',
                          onTap: () => context.go(AppRoutes.portfolio),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _QuickAction(
                          icon: Icons.savings_outlined,
                          label: 'Yield Vault',
                          onTap: () => showComingSoon(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Row(
                    children: [
                      Icon(Icons.notifications_active_outlined, color: AppColors.navy, size: 22),
                      SizedBox(width: 8),
                      Text('New Loan Requests', style: AppText.h2),
                      SizedBox(width: 8),
                      StatusChip.info('4 pending'),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text('Underwritten via decentralized AI risk assessment', style: AppText.bodySm),
                  const SizedBox(height: 12),
                  for (final r in _requests) ...[
                    LoanRequestCard(
                      request: r,
                      onViewDossier: () => showComingSoon(context),
                      onFund: () => showComingSoon(context),
                    ),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CapitalCard extends StatelessWidget {
  const _CapitalCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'TOTAL ACTIVE CAPITAL',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnDark,
                        letterSpacing: 0.6,
                      ),
                    ),
                    SizedBox(width: 8),
                    StatusChip(
                      '+12.4% APR',
                      background: Color(0x2610B981),
                      foreground: AppColors.mint,
                      icon: Icons.trending_up,
                      fontSize: 10,
                    ),
                    Spacer(),
                    Icon(Icons.account_balance_wallet_outlined, color: Color(0x80FFFFFF), size: 30),
                  ],
                ),
                SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Rp 23.000.000',
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0x14FFFFFF),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, size: 16, color: Colors.white),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Protected',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
                AppLink(
                  'Manage',
                  trailingIcon: Icons.arrow_forward,
                  style: AppText.link.copyWith(color: Colors.white, fontSize: 12.5),
                  onTap: () => showComingSoon(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({
    required this.title,
    required this.icon,
    required this.value,
    required this.footer,
    this.valueColor = AppColors.text,
  });

  final String title;
  final IconData icon;
  final String value;
  final Color valueColor;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.bodySm.copyWith(color: AppColors.text))),
              IconBadge(icon, size: 30, radius: 8),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppText.h2.copyWith(color: valueColor)),
          ),
          const SizedBox(height: 6),
          footer,
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? Colors.white : AppColors.navy;
    return AppCard(
      onTap: onTap,
      color: highlighted ? AppColors.primary : Colors.white,
      radius: 12,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: SizedBox(
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fg, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg, height: 1.15),
            ),
          ],
        ),
      ),
    );
  }
}
