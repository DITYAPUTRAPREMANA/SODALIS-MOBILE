import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:myapp/core/services/xendit_gateway_service.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class PaymentGatewayScreen extends StatefulWidget {
  const PaymentGatewayScreen({super.key, this.paymentExtra});

  final Object? paymentExtra;

  @override
  State<PaymentGatewayScreen> createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  final _gateway = XenditGatewayService.instance;
  final _borrowerService = BorrowerService.instance;
  XenditPayment? _payment;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    if (widget.paymentExtra is XenditPayment) {
      _payment = widget.paymentExtra as XenditPayment;
    }
  }

  Future<void> _refreshStatus() async {
    final p = _payment;
    if (p == null) return;
    setState(() => _checking = true);
    try {
      final latest = await _gateway.getLatestPaymentForInstallment(
        p.installmentId,
      );
      await _borrowerService.getInstallments();
      if (!mounted) return;
      setState(() => _payment = latest ?? p);
      if (latest?.isPaid ?? false) {
        showInfo(context, 'Pembayaran lunas terverifikasi.');
        safeBack(context);
      } else {
        showInfo(context, 'Status: ${latest?.status ?? p.status}');
      }
    } catch (e) {
      if (mounted) showInfo(context, 'Gagal memuat status: $e');
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _copy(String value, String label) {
    Clipboard.setData(ClipboardData(text: value));
    showInfo(context, '$label disalin.');
  }

  @override
  Widget build(BuildContext context) {
    final p = _payment;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleTopBar('Xendit Checkout'),
            Expanded(
              child: p == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.payment_outlined,
                              size: 52,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Belum Ada Sesi Pembayaran',
                              style: AppText.h2,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Pilih cicilan lalu buat tagihan Xendit dari halaman Payment Details.',
                              textAlign: TextAlign.center,
                              style: AppText.bodySm,
                            ),
                            const SizedBox(height: 20),
                            AppButton(
                              label: 'Kembali',
                              onPressed: () => safeBack(context),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      p.channel,
                                      style: AppText.h2,
                                    ),
                                  ),
                                  p.isPaid
                                      ? const StatusChip.success('PAID')
                                      : StatusChip.info(p.status),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                formatRupiah(p.amount),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Ref: ${p.externalId}',
                                style: AppText.caption,
                              ),
                            ],
                          ),
                        ),
                        if (p.vaNumber != null && p.vaNumber!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Nomor Virtual Account',
                                  style: AppText.h3,
                                ),
                                const SizedBox(height: 6),
                                SelectableText(
                                  p.vaNumber!,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                AppButton(
                                  label: 'Salin Nomor VA',
                                  icon: Icons.copy,
                                  variant: AppButtonVariant.soft,
                                  onPressed: () => _copy(
                                    p.vaNumber!.replaceAll(' ', ''),
                                    'Nomor VA',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (p.qrString != null && p.qrString!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Payload QRIS',
                                  style: AppText.h3,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  p.qrString!,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.caption,
                                ),
                                const SizedBox(height: 10),
                                AppButton(
                                  label: 'Salin QRIS String',
                                  icon: Icons.qr_code,
                                  variant: AppButtonVariant.soft,
                                  onPressed: () =>
                                      _copy(p.qrString!, 'QRIS String'),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (p.invoiceUrl != null &&
                            p.invoiceUrl!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Link Pembayaran Xendit (VA / QRIS / E-Wallet)',
                                  style: AppText.h3,
                                ),
                                const SizedBox(height: 6),
                                SelectableText(
                                  p.invoiceUrl!,
                                  style: AppText.bodySm.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                AppButton(
                                  label: 'Salin Link Checkout Xendit',
                                  icon: Icons.copy,
                                  onPressed: () => _copy(
                                    p.invoiceUrl!,
                                    'Link checkout Xendit',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
            if (p != null)
              BottomActionBar(
                child: AppButton(
                  label: _checking
                      ? 'Memeriksa Status...'
                      : 'Cek Status Pembayaran',
                  variant: AppButtonVariant.dark,
                  icon: Icons.refresh,
                  onPressed: _checking ? null : _refreshStatus,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
