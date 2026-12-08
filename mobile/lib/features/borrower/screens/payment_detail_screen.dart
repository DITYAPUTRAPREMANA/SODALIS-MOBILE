import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/services/xendit_gateway_service.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/installment.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class PaymentDetailScreen extends StatefulWidget {
  const PaymentDetailScreen({super.key, this.installmentId});

  final String? installmentId;

  @override
  State<PaymentDetailScreen> createState() => _PaymentDetailScreenState();
}

class _PaymentDetailScreenState extends State<PaymentDetailScreen> {
  static const List<({String code, String label, String group})> _channels = [
    (code: 'BCA', label: 'BCA VA', group: 'VA'),
    (code: 'BNI', label: 'BNI VA', group: 'VA'),
    (code: 'BRI', label: 'BRI VA', group: 'VA'),
    (code: 'MANDIRI', label: 'Mandiri VA', group: 'VA'),
    (code: 'PERMATA', label: 'Permata VA', group: 'VA'),
    (code: 'QRIS', label: 'QRIS', group: 'QRIS'),
    (code: 'OVO', label: 'OVO', group: 'E-Wallet'),
    (code: 'DANA', label: 'DANA', group: 'E-Wallet'),
    (code: 'SHOPEEPAY', label: 'ShopeePay', group: 'E-Wallet'),
    (code: 'LINKAJA', label: 'LinkAja', group: 'E-Wallet'),
  ];

  final _borrowerService = BorrowerService.instance;
  final _gateway = XenditGatewayService.instance;

  String _selectedChannel = 'BNI';
  XenditPayment? _payment;
  bool _loadingInit = true;
  bool _creatingPayment = false;
  bool _checkingStatus = false;
  bool _showBreakdown = true;
  String? _error;
  Duration _remaining = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initData();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final exp = _payment?.expiresAt;
      if (exp == null) return;
      final diff = exp.difference(DateTime.now());
      if (mounted) {
        setState(() {
          _remaining = diff.isNegative ? Duration.zero : diff;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initData() async {
    setState(() {
      _loadingInit = true;
      _error = null;
    });
    try {
      if (_borrowerService.currentInstallments.isEmpty) {
        await _borrowerService.getInstallments();
      }
      final inst = _borrowerService.getInstallmentById(widget.installmentId);
      if (inst != null) {
        final latest = await _gateway.getLatestPaymentForInstallment(inst.id);
        if (mounted && latest != null) {
          setState(() {
            _payment = latest;
            _selectedChannel = latest.channel;
            if (latest.expiresAt != null) {
              final diff = latest.expiresAt!.difference(DateTime.now());
              _remaining = diff.isNegative ? Duration.zero : diff;
            }
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loadingInit = false);
    }
  }

  Future<void> _generatePayment(Installment inst) async {
    setState(() {
      _creatingPayment = true;
      _error = null;
    });
    try {
      final payment = await _gateway.createInstallmentPayment(
        installmentId: inst.id,
        channel: _selectedChannel,
      );
      await _borrowerService.getInstallments();
      if (!mounted) return;
      setState(() {
        _payment = payment;
        if (payment.expiresAt != null) {
          final diff = payment.expiresAt!.difference(DateTime.now());
          _remaining = diff.isNegative ? Duration.zero : diff;
        }
      });
      showInfo(context, 'Tagihan Xendit ($_selectedChannel) siap dibayar.');
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString());
        showInfo(context, 'Gagal membuat pembayaran: $e');
      }
    } finally {
      if (mounted) setState(() => _creatingPayment = false);
    }
  }

  Future<void> _checkStatus(Installment inst) async {
    setState(() {
      _checkingStatus = true;
      _error = null;
    });
    try {
      await _borrowerService.getInstallments();
      final latest = await _gateway.getLatestPaymentForInstallment(inst.id);
      final updatedInst = _borrowerService.getInstallmentById(inst.id);
      if (!mounted) return;
      setState(() {
        _payment = latest;
      });
      if ((updatedInst?.isPaid ?? false) || (latest?.isPaid ?? false)) {
        showInfo(context, 'Pembayaran sudah terkonfirmasi lunas.');
        safeBack(context);
      } else {
        showInfo(
          context,
          'Status saat ini: ${latest?.status ?? 'MENUNGGU PEMBAYARAN'}.',
        );
      }
    } catch (e) {
      if (mounted) showInfo(context, 'Gagal memeriksa status: $e');
    } finally {
      if (mounted) setState(() => _checkingStatus = false);
    }
  }

  void _copyText(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    showInfo(context, '$label disalin.');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _borrowerService,
      builder: (context, _) {
        final inst = _borrowerService.getInstallmentById(widget.installmentId);

        if (_loadingInit && inst == null) {
          return const Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  TitleTopBar('Payment Details'),
                  Expanded(child: Center(child: CircularProgressIndicator())),
                ],
              ),
            ),
          );
        }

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
                            const Icon(
                              Icons.receipt_long_outlined,
                              size: 56,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Tidak Ada Tagihan Aktif',
                              style: AppText.h2,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tagihan cicilan hanya muncul setelah pengajuan pinjaman disetujui, didanai, dan dicairkan.',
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

        final activePayment = _payment;
        final displayAmount = activePayment?.amount ?? inst.amount;
        final trxId =
            activePayment?.externalId ??
            inst.transactionId ??
            'INST-${inst.id.substring(0, inst.id.length >= 8 ? 8 : inst.id.length).toUpperCase()}';

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const TitleTopBar('Payment Details'),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _checkStatus(inst),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        if (_error != null) ...[
                          AppTile(
                            color: AppColors.errorBg,
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              _error!,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'TRANSACTION ID',
                                          style: AppText.label,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '#$trxId',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (inst.isPaid ||
                                      (activePayment?.isPaid ?? false))
                                    const StatusChip.success('Paid', dot: true)
                                  else if (inst.isOverdue)
                                    const StatusChip.danger(
                                      'Overdue (+10%)',
                                      dot: true,
                                    )
                                  else
                                    StatusChip.info(
                                      activePayment?.status ?? 'Awaiting',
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
                                      'Installment ${inst.installmentNumber} of ${inst.totalInstallments}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      formatRupiah(displayAmount),
                                      style: const TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (activePayment != null &&
                                  activePayment.isPending &&
                                  activePayment.expiresAt != null) ...[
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
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Row(
                          children: [
                            Expanded(
                              child: Text('Choose Payment Method', style: AppText.h2),
                            ),
                            StatusChip(
                              'Xendit Auto',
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
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final ch in _channels)
                                    ChoiceChip(
                                      label: Text(ch.label),
                                      selected: _selectedChannel == ch.code,
                                      onSelected: _creatingPayment
                                          ? null
                                          : (_) => setState(
                                              () => _selectedChannel = ch.code,
                                            ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              AppButton(
                                label: _creatingPayment
                                    ? 'Membuat Tagihan...'
                                    : (activePayment != null &&
                                            activePayment.isPending &&
                                            activePayment.channel ==
                                                _selectedChannel
                                        ? 'Perbarui / Muat Ulang Tagihan'
                                        : 'Buat Pembayaran ($_selectedChannel)'),
                                icon: Icons.qr_code_2,
                                onPressed: _creatingPayment || inst.isPaid
                                    ? null
                                    : () => _generatePayment(inst),
                              ),
                            ],
                          ),
                        ),
                        if (activePayment != null) ...[
                          const SizedBox(height: 16),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceHigh,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        activePayment.channel,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.navy,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            activePayment.paymentMethod ??
                                                activePayment.channel,
                                            style: AppText.h3,
                                          ),
                                          const Text(
                                            'Verifikasi otomatis via Webhook Xendit',
                                            style: AppText.bodySm,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (activePayment.vaNumber != null &&
                                    activePayment.vaNumber!.isNotEmpty) ...[
                                  const SizedBox(height: 14),
                                  AppTile(
                                    color: AppColors.surfaceMid,
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Virtual Account Number',
                                          style: AppText.bodySm,
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                activePayment.vaNumber!,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppColors.text,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            AppButton(
                                              label: 'Copy VA',
                                              icon: Icons.copy,
                                              expand: false,
                                              height: 36,
                                              fontSize: 13,
                                              onPressed: () => _copyText(
                                                activePayment.vaNumber!
                                                    .replaceAll(' ', ''),
                                                'Nomor Virtual Account',
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                if (activePayment.invoiceUrl != null &&
                                    activePayment.invoiceUrl!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AppButton(
                                          label: 'Detail Checkout & QRIS',
                                          variant: AppButtonVariant.soft,
                                          icon: Icons.open_in_new,
                                          onPressed: () => context.push(
                                            AppRoutes.paymentGateway,
                                            extra: activePayment,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      AppButton(
                                        label: 'Copy Link',
                                        icon: Icons.link,
                                        expand: false,
                                        onPressed: () => _copyText(
                                          activePayment.invoiceUrl!,
                                          'Link pembayaran Xendit',
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        AppCard(
                          child: Column(
                            children: [
                              InkWell(
                                onTap: () => setState(
                                  () => _showBreakdown = !_showBreakdown,
                                ),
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
                                  'Principal (${inst.installmentNumber}/${inst.totalInstallments})',
                                  formatRupiah(inst.principalAmount),
                                ),
                                const SizedBox(height: 6),
                                _BreakdownRow(
                                  'Interest / Service Portion',
                                  formatRupiah(inst.serviceFee),
                                ),
                                if (inst.hasLateFee ||
                                    (activePayment?.lateFeeAmount ?? 0) > 0) ...[
                                  const SizedBox(height: 6),
                                  _BreakdownRow(
                                    'Denda Keterlambatan (10%)',
                                    formatRupiah(
                                      activePayment?.lateFeeAmount ??
                                          inst.lateFeeAmount,
                                    ),
                                    valueColor: AppColors.error,
                                  ),
                                ],
                                const Divider(
                                  height: 22,
                                  color: AppColors.divider,
                                ),
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Total Payable',
                                        style: AppText.h3,
                                      ),
                                    ),
                                    Text(
                                      formatRupiah(displayAmount),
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
                ),
                BottomActionBar(
                  child: AppButton(
                    label: _checkingStatus
                        ? 'Memeriksa Status...'
                        : 'Cek Status Pembayaran',
                    variant: AppButtonVariant.dark,
                    icon: Icons.refresh,
                    onPressed: _checkingStatus ? null : () => _checkStatus(inst),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppText.body)),
        Text(
          value,
          style: AppText.body.copyWith(color: valueColor ?? AppColors.text),
        ),
      ],
    );
  }
}
