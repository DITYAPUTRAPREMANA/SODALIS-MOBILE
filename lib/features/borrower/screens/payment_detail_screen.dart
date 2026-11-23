import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class PaymentDetailScreen extends StatefulWidget {
  const PaymentDetailScreen({super.key});

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  static const _vaNumber = '8808 0812 9942 819';
  Duration _remaining = const Duration(hours: 23, minutes: 56, seconds: 59);
  Timer? _timer;
  bool _showBreakdown = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining.inSeconds <= 1) t.cancel();
      setState(() => _remaining -= const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _copyVa() {
    Clipboard.setData(ClipboardData(text: _vaNumber.replaceAll(' ', '')));
    showInfo(context, 'Nomor Virtual Account disalin.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleTopBar('Payment Details'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('TRANSACTION ID', style: AppText.label),
                                  SizedBox(height: 2),
                                  Text(
                                    '#TRX-20241120-8194',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusChip.info('Awaiting Payment', dot: true),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const AppTile(
                          color: AppColors.surfaceMid,
                          padding: EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Installment 4 of 6 • UKT Semester 5',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Rp 933.333',
                                style: TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        AppTile(
                          color: AppColors.errorBg,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.timer_outlined,
                                size: 18,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 6),
                              const Expanded(
                                child: Text(
                                  'Pay within',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                              Text(
                                formatDuration(_remaining),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.error,
                                  fontFeatures: [FontFeature.tabularFigures()],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Row(
                    children: [
                      Expanded(
                        child: Text('Payment Method', style: AppText.h2),
                      ),
                      StatusChip(
                        'Instant Check',
                        background: Color(0xFFECFDF5),
                        foreground: AppColors.successText,
                        icon: Icons.verified_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceHigh,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'BNI',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BNI Virtual Account',
                                    style: AppText.h3,
                                  ),
                                  Text(
                                    'Automated verification (24/7)',
                                    style: AppText.bodySm,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        AppTile(
                          color: AppColors.surfaceMid,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Virtual Account Number',
                                style: AppText.bodySm,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        _vaNumber,
                                        style: TextStyle(
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.text,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  AppButton(
                                    label: 'Copy',
                                    icon: Icons.copy,
                                    expand: false,
                                    height: 36,
                                    fontSize: 13,
                                    onPressed: _copyVa,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              const Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 110,
                                    child: Text(
                                      'Beneficiary Name',
                                      style: AppText.bodySm,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Sodalis Escrow • Aditya Pratama Putra',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Theme(
                          data: Theme.of(
                            context,
                          ).copyWith(dividerColor: Colors.transparent),
                          child: const ExpansionTile(
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: EdgeInsets.only(bottom: 8),
                            leading: Icon(
                              Icons.help_outline,
                              color: AppColors.navy,
                            ),
                            title: Text(
                              'Payment Instructions (BNI Mobile Banking, Internet Banking, ATM)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                            children: [
                              _InstructionStep(
                                1,
                                'Open BNI Mobile Banking, choose Transfer → Virtual Account Billing.',
                              ),
                              _InstructionStep(
                                2,
                                'Enter the Virtual Account number above.',
                              ),
                              _InstructionStep(
                                3,
                                'Check the amount (Rp 933.333), then confirm with your PIN.',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    child: Column(
                      children: [
                        InkWell(
                          onTap: () =>
                              setState(() => _showBreakdown = !_showBreakdown),
                          child: Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Payment Breakdown',
                                  style: AppText.h3,
                                ),
                              ),
                              Icon(
                                _showBreakdown
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                color: AppColors.navy,
                              ),
                            ],
                          ),
                        ),
                        if (_showBreakdown) ...[
                          const SizedBox(height: 12),
                          const _BreakdownRow(
                            'Principal Installment (4/6)',
                            'Rp 833.333',
                          ),
                          const SizedBox(height: 6),
                          const _BreakdownRow(
                            'Platform Service Fee',
                            'Rp 100.000',
                          ),
                          const Divider(height: 22, color: AppColors.divider),
                          const Row(
                            children: [
                              Expanded(
                                child: Text('Total Payable', style: AppText.h3),
                              ),
                              Text(
                                'Rp 933.333',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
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
            BottomActionBar(
              child: AppButton(
                label: 'I Have Completed Payment',
                variant: AppButtonVariant.dark,
                icon: Icons.check_circle_outline,
                onPressed: () {
                  // TODO(tim borrower): cek status pembayaran ke payment gateway.
                  showInfo(
                    context,
                    'Pembayaran sedang diverifikasi (simulasi).',
                  );
                  safeBack(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppText.body)),
        Text(value, style: AppText.body.copyWith(color: AppColors.text)),
      ],
    );
  }
}

class _InstructionStep extends StatelessWidget {
  const _InstructionStep(this.number, this.text);

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InitialsAvatar(
            '$number',
            size: 22,
            background: AppColors.surfaceHigh,
            foreground: AppColors.navy,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: AppText.bodySm)),
        ],
      ),
    );
  }
}
