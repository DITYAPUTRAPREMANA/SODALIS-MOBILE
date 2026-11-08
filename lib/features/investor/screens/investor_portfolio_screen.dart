import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';

class InvestorPortfolioScreen extends StatefulWidget {
  const InvestorPortfolioScreen({super.key});

  @override
  State<InvestorPortfolioScreen> createState() => _InvestorPortfolioScreenState();
}

class _InvestorPortfolioScreenState extends State<InvestorPortfolioScreen> {
  int _tab = 0; // 0 = All, 1 = Active, 2 = Paid

  @override
  Widget build(BuildContext context) {
    final cards = <({bool active, Widget card})>[
      (
        active: true,
        card: _ContractCard(
          initials: 'B1',
          name: 'Borrower 1',
          major: 'Computer Science',
          status: const StatusChip.info('Pending', dot: true),
          items: const [
            InfoItem('AMOUNT', 'Rp 5.000.000', valueSize: 14),
            InfoItem('MONTHLY', 'Rp 458.333', valueSize: 14),
            InfoItem('TENOR', '12 Mos', valueSize: 14),
          ],
          progressLabel: 'Payment Progress',
          progressValueText: '0% (Progress)',
          progressValueColor: AppColors.primary,
          progress: 0,
          progressColor: AppColors.primary,
          footer: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.shield_outlined, size: 15, color: AppColors.textMuted),
                  SizedBox(width: 6),
                  Text('Validation in progress', style: AppText.bodySm),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  AppLink('Details', trailingIcon: Icons.expand_more, onTap: () => showComingSoon(context)),
                  const Spacer(),
                  const Text(
                    'ID: #SDL-2024-819',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        active: true,
        card: _ContractCard(
          initials: 'B2',
          name: 'Borrower 2',
          major: 'Economics & Business',
          status: const StatusChip.success('Active • Good Standing', dot: true),
          items: const [
            InfoItem('AMOUNT', 'Rp 8.000.000', valueSize: 14),
            InfoItem('MONTHLY', 'Rp 366.667', valueSize: 14),
            InfoItem('REMAINING', '18 Mos', valueSize: 14, valueColor: AppColors.primary),
          ],
          progressLabel: 'Payment Progress',
          progressValueText: '25% (6 / 24 Paid)',
          progress: 0.25,
          progressColor: AppColors.primary,
          footer: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.event_available, size: 15, color: AppColors.successText),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Next payout: 15 Nov',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.successText),
                    ),
                  ),
                  Text(
                    '+Rp 366.667',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              AppButton(
                label: 'View Statement',
                icon: Icons.description_outlined,
                variant: AppButtonVariant.soft,
                height: 46,
                fontSize: 14,
                onPressed: () => showComingSoon(context),
              ),
            ],
          ),
        ),
      ),
      (
        active: false,
        card: _ContractCard(
          initials: 'B3',
          avatarColor: AppColors.successDark,
          name: 'Borrower 3',
          major: 'Chemical Engineering',
          status: const StatusChip.neutral('100% Settled', icon: Icons.verified_outlined),
          items: const [
            InfoItem('PRINCIPAL SETTLED', 'Rp 10.000.000', valueSize: 14),
            InfoItem('NET YIELD EARNED', '+Rp 1.040.000', valueSize: 14, valueColor: AppColors.successText),
          ],
          progressLabel: 'Lifecycle Status',
          progressValueText: 'Closed & Archival Verified',
          progressValueColor: AppColors.successText,
          progress: 1,
          progressColor: AppColors.success,
          footer: Column(
            children: [
              const Row(
                children: [
                  Icon(Icons.check_circle_outline, size: 15, color: AppColors.successText),
                  SizedBox(width: 6),
                  Text('Final principal returned on 02 Oct 2024', style: AppText.bodySm),
                ],
              ),
              const SizedBox(height: 14),
              AppButton(
                label: 'Download Tax & Audit Receipt',
                icon: Icons.download,
                variant: AppButtonVariant.soft,
                height: 46,
                fontSize: 14,
                onPressed: () => showComingSoon(context),
              ),
            ],
          ),
        ),
      ),
    ];
    final visible = cards.where((c) => _tab == 0 || (_tab == 1) == c.active).toList();

    return Scaffold(
      bottomNavigationBar: const AppBottomNav.investor(current: 2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(isInvestor: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  Row(
                    children: [
                      const Text('My Portfolio', style: AppText.h1),
                      const SizedBox(width: 8),
                      const InitialsAvatar('3', size: 24, background: AppColors.surfaceHigh, foreground: AppColors.primary),
                      const Spacer(),
                      AppCard(
                        color: AppColors.surfaceHigh,
                        shadow: false,
                        radius: 10,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        onTap: () => showComingSoon(context),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.receipt_long_outlined, size: 16, color: AppColors.navy),
                            SizedBox(width: 6),
                            Text(
                              'Ledger',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.navy),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('All student loans you have funded & active yields.', style: AppText.bodySm),
                  const SizedBox(height: 16),
                  const SizedBox(
                    height: 142,
                    child: _SummaryCarousel(),
                  ),
                  const SizedBox(height: 22),
                  const Row(
                    children: [
                      Expanded(child: Text('Funded Contracts', style: AppText.h2)),
                      Text(
                        'Updated real-time',
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _PortfolioTabs(selected: _tab, onChanged: (i) => setState(() => _tab = i)),
                  const SizedBox(height: 14),
                  for (final c in visible) ...[
                    c.card,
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

class _SummaryCarousel extends StatelessWidget {
  const _SummaryCarousel();

  @override
  Widget build(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      children: const [
        _SummaryCard(
          title: 'Total Invested',
          value: 'Rp 23.000.000',
          icon: Icons.account_balance_wallet_outlined,
          chip: StatusChip.info('+15% Q3', icon: Icons.trending_up, fontSize: 10),
          caption: 'portfolio growth',
        ),
        SizedBox(width: 12),
        _SummaryCard(
          title: 'Total Return Received',
          value: 'Rp 2.033.332',
          valueColor: AppColors.success,
          icon: Icons.payments_outlined,
          chip: StatusChip.success('Auto-Settled', icon: Icons.autorenew, fontSize: 10),
          caption: 'Bank & ICP Vault',
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.chip,
    required this.caption,
    this.valueColor = AppColors.text,
  });

  final String title;
  final String value;
  final IconData icon;
  final Widget chip;
  final String caption;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 270,
      child: AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: AppText.bodySm.copyWith(color: AppColors.text))),
                IconBadge(icon, size: 34, radius: 10),
              ],
            ),
            const Spacer(),
            Text(value, style: AppText.h2.copyWith(fontSize: 22, color: valueColor)),
            const SizedBox(height: 6),
            Row(
              children: [
                chip,
                const SizedBox(width: 6),
                Flexible(child: Text(caption, style: AppText.caption, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PortfolioTabs extends StatelessWidget {
  const _PortfolioTabs({required this.selected, required this.onChanged});

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const labels = ['All (3)', 'Active (2)', 'Paid (1)'];
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceMid,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onChanged(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selected ? AppColors.navy : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: i == selected ? Colors.white : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ContractCard extends StatelessWidget {
  const _ContractCard({
    required this.initials,
    required this.name,
    required this.major,
    required this.status,
    required this.items,
    required this.progressLabel,
    required this.progressValueText,
    required this.progress,
    required this.progressColor,
    required this.footer,
    this.progressValueColor = AppColors.text,
    this.avatarColor = AppColors.navy,
  });

  final String initials;
  final String name;
  final String major;
  final Widget status;
  final List<InfoItem> items;
  final String progressLabel;
  final String progressValueText;
  final Color progressValueColor;
  final double progress;
  final Color progressColor;
  final Widget footer;
  final Color avatarColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(initials, background: avatarColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.h3.copyWith(fontSize: 16)),
                    Text(major, style: AppText.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              status,
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(
            items: items,
            columns: items.length,
            labelStyle: AppText.label.copyWith(fontSize: 10.5),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  progressLabel,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.text),
                ),
              ),
              Text(
                progressValueText,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: progressValueColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: progress, color: progressColor),
          const SizedBox(height: 10),
          footer,
        ],
      ),
    );
  }
}
