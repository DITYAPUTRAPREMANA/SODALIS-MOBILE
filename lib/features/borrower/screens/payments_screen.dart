import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class _Installment {
  const _Installment(this.no, this.amount, this.due, this.note, this.tag, this.status);

  final int no;
  final String amount;
  final String due;
  final String note;
  final String tag;
  final String status;
}

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  int _tab = 0;

  static const _upcoming = [
    _Installment(4, 'Rp 933.333', 'Due 25 Nov 2024', 'BCA Auto-debit scheduled', 'Due Soon', 'Not Pay'),
    _Installment(5, 'Rp 933.333', 'Due 25 Dec 2024', 'Auto-renewal verified', 'Scheduled', 'Pending'),
    _Installment(6, 'Rp 933.334', 'Due 25 Jan 2025', 'Loan Completion', 'Final Note', 'Pending'),
  ];

  static const _paid = [
    _Installment(3, 'Rp 933.333', 'Paid 25 Oct 2024', 'Paid via BCA Virtual Account', 'On Time', 'Paid'),
    _Installment(2, 'Rp 933.333', 'Paid 25 Sep 2024', 'Paid via BCA Virtual Account', 'On Time', 'Paid'),
    _Installment(1, 'Rp 933.333', 'Paid 25 Aug 2024', 'Paid via QRIS', 'On Time', 'Paid'),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _tab == 0 ? _upcoming : _paid;
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.borrower(current: 2),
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
                      Icon(Icons.receipt_long_outlined, size: 15, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text('REPAYMENT OVERVIEW', style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                        letterSpacing: 0.6,
                      )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text('Payments & Installments', style: AppText.h1),
                  const SizedBox(height: 4),
                  const Text(
                    'Track upcoming student loan installments and payment history.',
                    style: AppText.bodySm,
                  ),
                  const SizedBox(height: 16),
                  _NextPaymentCard(onPay: () => context.push(AppRoutes.paymentDetail)),
                  const SizedBox(height: 14),
                  const _ProgressCard(),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(child: Text('Schedule & History', style: AppText.h2)),
                      AppLink('Loan #SDL-2024-819', onTap: () => context.push(AppRoutes.myLoans)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppSegmented(
                    options: const ['Upcoming (3)', 'Paid History (3)'],
                    selectedIndex: _tab,
                    onChanged: (i) => setState(() => _tab = i),
                  ),
                  const SizedBox(height: 12),
                  for (final item in items) ...[
                    _InstallmentTile(
                      item: item,
                      urgent: _tab == 0 && item == items.first,
                      onTap: _tab == 0 ? () => context.push(AppRoutes.paymentDetail) : null,
                    ),
                    const SizedBox(height: 10),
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

class _NextPaymentCard extends StatelessWidget {
  const _NextPaymentCard({required this.onPay});

  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    const white70 = TextStyle(fontSize: 12, color: AppColors.textOnDark);
    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              IconBadge(
                Icons.event_available,
                background: Color(0x26FFFFFF),
                foreground: AppColors.mint,
                size: 38,
                radius: 10,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NEXT PAYMENT DUE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnDark,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      'Due in 5 days (25 Nov 2024)',
                      style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),
              StatusChip(
                'Due Soon',
                background: Color(0x1A6FFBBE),
                foreground: AppColors.mint,
                dot: true,
              ),
            ],
          ),
          const Divider(height: 26, color: Color(0x26FFFFFF)),
          const Text('Installment Amount', style: white70),
          const SizedBox(height: 2),
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Rp 933.333',
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white),
                ),
              ),
              StatusChip(
                'Installment 4 of 6',
                background: Color(0x26FFFFFF),
                foreground: Colors.white,
              ),
            ],
          ),
          const Row(
            children: [
              Icon(Icons.description_outlined, size: 14, color: AppColors.textOnDark),
              SizedBox(width: 4),
              Text(
                'Payment ID: #SDL-2024-819',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textOnDark),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppTile(
            color: const Color(0x0FFFFFFF),
            border: Border.all(color: const Color(0x26FFFFFF)),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Principal', style: white70),
                      Text('Rp 833.333', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Platform / Interest (2%)', style: white70),
                      Text('Rp 100.000', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppButton(label: 'Pay Now', variant: AppButtonVariant.light, onPressed: onPay),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LiveDot('BCA Virtual Account', textColor: AppColors.textOnDark),
              Text('•  QRIS', style: white70),
              Text('•  GoPay', style: white70),
              Text('•  Bank Transfer', style: white70),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('REPAYMENT PROGRESS', style: AppText.label),
                    SizedBox(height: 4),
                    Text('50% Completed', style: AppText.h2),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Remaining Balance', style: AppText.bodySm),
                  SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: 'Rp 2.800.000',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text),
                      children: [
                        TextSpan(text: ' / 5.6M', style: AppText.bodySm),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12),
          ProgressLine(value: 0.5, color: AppColors.primary, height: 10),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: Text('3 of 6 installments paid', style: AppText.bodySm)),
              Text(
                '3 remaining',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InstallmentTile extends StatelessWidget {
  const _InstallmentTile({required this.item, required this.urgent, this.onTap});

  final _Installment item;
  final bool urgent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tagChip = switch (item.tag) {
      'Due Soon' => StatusChip.danger(item.tag, fontSize: 10),
      'Final Note' || 'On Time' => StatusChip.success(item.tag, fontSize: 10),
      _ => StatusChip.neutral(item.tag, fontSize: 10),
    };
    final statusChip = switch (item.status) {
      'Not Pay' => StatusChip.danger(item.status),
      'Paid' => StatusChip.success(item.status),
      _ => StatusChip.neutral(item.status),
    };

    return AppCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: urgent ? AppColors.error : Colors.transparent,
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Row(
                  children: [
                    InitialsAvatar(
                      '#${item.no}',
                      background: AppColors.surfaceHigh,
                      foreground: AppColors.primary,
                      size: 42,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(item.amount, style: AppText.h3.copyWith(fontSize: 15)),
                              tagChip,
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(item.due, style: AppText.bodySm.copyWith(color: AppColors.text)),
                          Text(item.note, style: AppText.caption),
                        ],
                      ),
                    ),
                    statusChip,
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
