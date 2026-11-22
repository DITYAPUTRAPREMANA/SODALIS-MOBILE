import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class BorrowerDashboardScreen extends StatelessWidget {
  const BorrowerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.borrower(current: 0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const Row(
                    children: [
                      Expanded(child: Text('Hello, Aditya', style: AppText.h2)),
                      StatusChip(
                        'Verified Student',
                        background: AppColors.surfaceHigh,
                        foreground: AppColors.navy,
                        icon: Icons.verified,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Universitas Udayana • CS Major',
                    style: AppText.bodySm,
                  ),
                  const SizedBox(height: 16),
                  _LoanBalanceCard(
                    onApply: () => context.push(AppRoutes.applyLoan),
                    onRepayment: () => context.push(AppRoutes.payments),
                  ),
                  const SizedBox(height: 12),
                  const IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _MiniStat(
                            title: 'Eligibility',
                            icon: Icons.fact_check_outlined,
                            value: 'In Review',
                            footer: StatusChip.pending('Pending', dot: true),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: _MiniStat(
                            title: 'Active Tenor',
                            icon: Icons.calendar_month_outlined,
                            value: '12 Mo',
                            footer: Text(
                              'Fixed 6.5% APR',
                              style: AppText.bodySm,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppCard(
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  IconBadge(
                                    Icons.task_alt,
                                    background: AppColors.navy,
                                    foreground: Colors.white,
                                    size: 30,
                                  ),
                                  SizedBox(width: 8),
                                  Text('Loan Status', style: AppText.bodySm),
                                ],
                              ),
                              SizedBox(height: 6),
                              Text('2 of 5', style: AppText.h2),
                              Text('Has been Accepted', style: AppText.bodySm),
                            ],
                          ),
                        ),
                        AppButton(
                          label: 'See Detail',
                          variant: AppButtonVariant.dark,
                          expand: false,
                          height: 34,
                          fontSize: 12,
                          onPressed: () => context.push(AppRoutes.myLoans),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text('Recent Activity', style: AppText.h2),
                      ),
                      AppLink(
                        'See All',
                        trailingIcon: Icons.chevron_right,
                        style: AppText.link.copyWith(color: AppColors.navy),
                        onTap: () => context.push(AppRoutes.myLoans),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppCard(
                    onTap: () => context.push(AppRoutes.myLoans),
                    child: Column(
                      children: [
                        const Row(
                          children: [
                            IconBadge(
                              Icons.laptop_mac,
                              background: AppColors.navy,
                              foreground: Colors.white,
                              size: 44,
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Computer Science Final Project',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.h3,
                                  ),
                                  Text(
                                    'ID: #SDL-29014 • 12 Months',
                                    style: AppText.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8),
                            StatusChip(
                              'Funded',
                              background: AppColors.surfaceHigh,
                              foreground: AppColors.successText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        InfoGrid(
                          items: const [
                            InfoItem(
                              'Disbursed',
                              'Rp 5.000.000',
                              valueSize: 15,
                            ),
                            InfoItem(
                              'Installment',
                              'Rp 458.333 /mo',
                              valueSize: 15,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            IconBadge(Icons.school_outlined, size: 44),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Semester 7 Tuition Support',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppText.h3,
                                  ),
                                  Text(
                                    'Applied 2 days ago • Rp 3.500.000',
                                    style: AppText.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 8),
                            StatusChip.neutral('Under Review'),
                          ],
                        ),
                        SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(
                              Icons.smart_toy_outlined,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Your application is being reviewed.',
                                style: AppText.bodySm,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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

class _LoanBalanceCard extends StatelessWidget {
  const _LoanBalanceCard({required this.onApply, required this.onRepayment});

  final VoidCallback onApply;
  final VoidCallback onRepayment;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              IconBadge(Icons.account_balance_wallet_outlined, size: 36),
              SizedBox(width: 10),
              Expanded(
                child: Text('ACTIVE LOAN BALANCE', style: AppText.label),
              ),
              StatusChip.navy('1 Active'),
            ],
          ),
          const SizedBox(height: 12),
          const Text.rich(
            TextSpan(
              text: 'Rp ',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
              children: [
                TextSpan(
                  text: '5.000.000',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
          const Row(
            children: [
              Expanded(
                child: Text('Due 15 Oct (Monthly)', style: AppText.bodySm),
              ),
              Text(
                'Rp 458.333',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Repayment Progress',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '16.6% (2/12 mo)',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const ProgressLine(value: 0.166, color: AppColors.navy, height: 10),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Apply Loan',
                  icon: Icons.add_circle_outline,
                  height: 48,
                  onPressed: onApply,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Repayment',
                  icon: Icons.receipt_long_outlined,
                  variant: AppButtonVariant.soft,
                  height: 48,
                  onPressed: onRepayment,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.title,
    required this.icon,
    required this.value,
    required this.footer,
  }) : suffix = null;

  final String title;
  final IconData icon;
  final String value;
  final String? suffix;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppText.bodySm.copyWith(color: AppColors.text),
                ),
              ),
              IconBadge(
                icon,
                background: AppColors.navy,
                foreground: Colors.white,
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text: value,
              style: AppText.h2,
              children: [
                if (suffix != null)
                  TextSpan(text: ' $suffix', style: AppText.bodySm),
              ],
            ),
          ),
          const SizedBox(height: 6),
          footer,
        ],
      ),
    );
  }
}
