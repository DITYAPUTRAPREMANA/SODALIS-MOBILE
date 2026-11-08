import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  static const _filters = ['All (24)', 'Pending Funding (4)', 'Active (18)', 'Paid (2)'];
  int _filter = 1;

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
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                children: [
                  const Row(
                    children: [
                      Expanded(child: Text('My Loans & Status', style: AppText.h1)),
                      IconBadge(Icons.account_balance, background: AppColors.navy, foreground: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Track active student disbursements, and monthly installment deadlines',
                    style: AppText.bodySm,
                  ),
                  const SizedBox(height: 14),
                  FilterPills(
                    options: _filters,
                    selected: _filter,
                    onChanged: (i) => setState(() => _filter = i),
                  ),
                  const SizedBox(height: 16),
                  _LoanCard(
                    initials: 'B1',
                    name: 'Borrower 1',
                    subtitle: 'Computer Science • Semester 6',
                    status: const StatusChip.pending('PENDING'),
                    tagIcon: Icons.school_outlined,
                    tag: 'Hardware Grant',
                    items: const [
                      InfoItem('AMOUNT NEEDED', 'Rp 5.000.000', valueSize: 15),
                      InfoItem('TENOR', '12 Months', valueSize: 15),
                      InfoItem('INSTALLMENT/MO', 'Rp 458.333', valueSize: 15),
                      InfoItem('PURPOSE', 'Final Thesis Prep', valueSize: 15),
                    ],
                    scoreLabel: 'FICO / AI Risk Score',
                    score: '745',
                    scoreColor: AppColors.successText,
                    scoreChip: const StatusChip.success('APPROVED', fontSize: 10),
                    progress: 0.87,
                    progressColor: AppColors.success,
                    button: AppButton(
                      label: 'View Application Status',
                      trailingIcon: Icons.arrow_forward,
                      onPressed: () => context.push(AppRoutes.scoreDetail),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _LoanCard(
                    initials: 'B2',
                    name: 'Borrower 2',
                    subtitle: 'Economics & Business • Semester 4',
                    status: const StatusChip.success('ACTIVE'),
                    tagIcon: Icons.storefront_outlined,
                    tag: 'Commercial Practice',
                    items: const [
                      InfoItem('FUNDED AMOUNT', 'Rp 8.000.000', valueSize: 15),
                      InfoItem('TENOR', '24 Months', valueSize: 15),
                      InfoItem('MONTHLY RETURN', 'Rp 366.667', valueSize: 15),
                      InfoItem('REPAID TO DATE', '6 of 24 Mo', valueSize: 15, valueColor: AppColors.successText),
                    ],
                    scoreLabel: 'FICO Score Rating',
                    score: '680',
                    scoreColor: Color(0xFFC2410C),
                    scoreChip: const StatusChip.pending('CONSIDERED', fontSize: 10),
                    progress: 0.72,
                    progressColor: AppColors.warning,
                    button: AppButton(
                      label: 'Pay Installment (Rp 366.667)',
                      icon: Icons.payments_outlined,
                      onPressed: () => context.push(AppRoutes.paymentDetail),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const AppCard(
                    gradient: AppColors.darkCardGradient,
                    child: Row(
                      children: [
                        IconBadge(Icons.shield_outlined, background: Color(0x26FFFFFF), foreground: Colors.white),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '100% Protected by OJK',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                              Text(
                                'Disbursements execution by OJK',
                                style: TextStyle(fontSize: 12, color: AppColors.textOnDark),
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
          ],
        ),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.status,
    required this.tagIcon,
    required this.tag,
    required this.items,
    required this.scoreLabel,
    required this.score,
    required this.scoreColor,
    required this.scoreChip,
    required this.progress,
    required this.progressColor,
    required this.button,
  });

  final String initials;
  final String name;
  final String subtitle;
  final Widget status;
  final IconData tagIcon;
  final String tag;
  final List<InfoItem> items;
  final String scoreLabel;
  final String score;
  final Color scoreColor;
  final Widget scoreChip;
  final double progress;
  final Color progressColor;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(initials),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(name, style: AppText.h3.copyWith(fontSize: 17)),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_outlined, size: 17, color: AppColors.primary),
                      ],
                    ),
                    Text(subtitle, style: AppText.bodySm),
                  ],
                ),
              ),
              status,
            ],
          ),
          const SizedBox(height: 12),
          AppTile(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              children: [
                Icon(tagIcon, size: 17, color: AppColors.navy),
                const SizedBox(width: 8),
                Text(
                  tag,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          InfoGrid(items: items, separate: true, labelStyle: AppText.label.copyWith(fontSize: 10.5)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  scoreLabel,
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.text),
                ),
              ),
              Text(
                score,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: scoreColor),
              ),
              const SizedBox(width: 6),
              scoreChip,
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: progress, color: progressColor),
          const SizedBox(height: 16),
          button,
        ],
      ),
    );
  }
}
