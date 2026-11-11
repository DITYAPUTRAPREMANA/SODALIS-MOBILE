import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/installment.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class PaymentDetailScreen extends StatefulWidget {
  const PaymentDetailScreen({super.key});

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  final _service = BorrowerService.instance;
  Duration _remaining = const Duration(hours: 23, minutes: 56, seconds: 59);
  Timer? _timer;
  bool _showBreakdown = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining.inSeconds <= 1) {
        t.cancel();
      } else {
        setState(() => _remaining -= const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _copyVa(String vaNumber) {
    Clipboard.setData(ClipboardData(text: vaNumber.replaceAll(' ', '')));
    showInfo(context, 'Nomor Virtual Account disalin.');
  }

  Future<void> _completePayment(Installment inst) async {
    setState(() => _isProcessing = true);
    try {
      await _service.payInstallment(
        installmentId: inst.id,
        paymentMethod: 'BCA Virtual Account',
      );

      if (!mounted) return;
      showInfo(
        context,
        'Pembayaran angsuran #${inst.installmentNumber} (${formatRupiah(inst.amount)}) berhasil diverifikasi & tercatat di Supabase!',
      );
      safeBack(context);
    } catch (e) {
      if (!mounted) return;
      showInfo(context, 'Gagal memproses pembayaran: $e');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unpaid = _service.getNextUnpaidInstallment();
    final Installment? inst =
        unpaid ??
        (_service.currentInstallments.isNotEmpty
            ? _service.currentInstallments.first
            : null);

    if (inst == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const TitleTopBar('Payment Details'),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 56,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 16),
                        Text('Tidak Ada Tagihan Aktif', style: AppText.h2),
                        const SizedBox(height: 8),
                        Text(
                          'Tagihan cicilan hanya muncul setelah pengajuan pinjaman disetujui dan berstatus aktif.',
                          textAlign: TextAlign.center,
                          style: AppText.body.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 24),
                        AppButton(
                          label: 'Kembali',
                          onPressed: () => safeBack(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final trxId =
        inst.transactionId ?? 'TRX-${inst.id.substring(0, 8).toUpperCase()}';
    final vaNumber = inst.vaNumber;
    final profile = _service.currentProfile;

    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');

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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'TRANSACTION ID',
                                    style: AppText.label,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '#$trxId',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            StatusChip(
                              inst.isPaid ? 'Paid' : 'Awaiting Payment',
                              background: inst.isPaid
                                  ? AppColors.successBg
                                  : AppColors.surfaceHigh,
                              foreground: inst.isPaid
                                  ? AppColors.success
                                  : AppColors.primary,
                              dot: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        AppTile(
                          color: AppColors.surfaceMid,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Installment ${inst.installmentNumber} of ${inst.totalInstallments} • Student Financing',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatRupiah(inst.amount),
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (!inst.isPaid)
                          AppTile(
                            color: AppColors.errorBg,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.timer_outlined,
                                  size: 18,
                                  color: AppColors.error,
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Payment Window',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.error,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '$hours : $minutes : $seconds',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.error,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 26, color: AppColors.divider),
                        const Text(
                          'TRANSFER DESTINATION',
                          style: AppText.label,
                        ),
                        const SizedBox(height: 10),
                        AppTile(
                          color: AppColors.surfaceMid,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  IconBadge(
                                    Icons.account_balance,
                                    size: 26,
                                    background: AppColors.navy,
                                    foreground: Colors.white,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Bank Central Asia (BCA)',
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ),
                                  StatusChip.neutral(
                                    'Virtual Account',
                                    fontSize: 10,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      vaNumber,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.primary,
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                  AppButton(
                                    label: 'Copy',
                                    variant: AppButtonVariant.soft,
                                    icon: Icons.copy,
                                    expand: false,
                                    height: 32,
                                    fontSize: 12,
                                    onPressed: () => _copyVa(vaNumber),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    width: 110,
                                    child: Text(
                                      'Beneficiary Name',
                                      style: AppText.bodySm,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      'Sodalis Escrow • ${profile.fullName}',
                                      style: const TextStyle(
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
                              'Payment Instructions (BCA Mobile, myBCA, ATM)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                            children: [
                              _InstructionStep(
                                1,
                                'Buka BCA Mobile, pilih m-Transfer → BCA Virtual Account.',
                              ),
                              _InstructionStep(
                                2,
                                'Masukkan nomor Virtual Account yang tertera di atas.',
                              ),
                              _InstructionStep(
                                3,
                                'Periksa nominal tagihan, lalu konfirmasi dengan PIN Anda.',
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
                          _BreakdownRow(
                            'Principal Installment (${inst.installmentNumber}/${inst.totalInstallments})',
                            formatRupiah(inst.principalAmount),
                          ),
                          const SizedBox(height: 6),
                          _BreakdownRow(
                            'Platform Service Fee',
                            formatRupiah(inst.serviceFee),
                          ),
                          const Divider(height: 22, color: AppColors.divider),
                          Row(
                            children: [
                              const Expanded(
                                child: Text('Total Payable', style: AppText.h3),
                              ),
                              Text(
                                formatRupiah(inst.amount),
                                style: const TextStyle(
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
                label: _isProcessing
                    ? 'Memverifikasi di Supabase...'
                    : (inst.isPaid
                          ? 'Sudah Dibayar (Lunas)'
                          : 'I Have Completed Payment'),
                variant: AppButtonVariant.dark,
                icon: inst.isPaid
                    ? Icons.check_circle
                    : Icons.check_circle_outline,
                onPressed: (inst.isPaid || _isProcessing)
                    ? null
                    : () => _completePayment(inst),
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
