import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/installment.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  final _service = BorrowerService.instance;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _service.getInstallments();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final allInstallments = _service.currentInstallments;
        final upcoming = allInstallments.where((i) => !i.isPaid).toList();
        final paid = allInstallments.where((i) => i.isPaid).toList();

        final items = _tab == 0 ? upcoming : paid;
        final nextPayment = _service.getNextUnpaidInstallment();

        final totalCount = allInstallments.length;
        final paidCount = paid.length;
        final totalAmount = allInstallments.fold<int>(
          0,
          (sum, i) => sum + i.amount,
        );
        final remainingAmount = upcoming.fold<int>(
          0,
          (sum, i) => sum + i.amount,
        );
        final progress = totalCount > 0 ? (paidCount / totalCount) : 0.0;

        return Scaffold(
          bottomNavigationBar: const AppBottomNav.borrower(current: 2),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const PortalHeader(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _service.getInstallments(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 15,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'REPAYMENT OVERVIEW',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Payments & Installments',
                          style: AppText.h1,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Track upcoming student loan installments and payment history.',
                          style: AppText.bodySm,
                        ),
                        const SizedBox(height: 16),
                        if (_service.isLoadingInstallments &&
                            allInstallments.isEmpty)
                          const AppCard(
                            padding: EdgeInsets.all(20),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text('Memuat jadwal cicilan...'),
                              ],
                            ),
                          )
                        else if (_service.installmentsError != null)
                          AppCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Gagal memuat cicilan',
                                  style: AppText.h3,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _service.installmentsError!,
                                  style: AppText.bodySm,
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () => _service.getInstallments(),
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Coba lagi'),
                                ),
                              ],
                            ),
                          )
                        else if (allInstallments.isEmpty)
                          const AppCard(
                            padding: EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.event_note_outlined,
                                  color: AppColors.textMuted,
                                  size: 32,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Belum ada jadwal cicilan',
                                        style: AppText.h3,
                                      ),
                                      Text(
                                        'Jadwal akan muncul setelah pinjaman '
                                        'disetujui dan dicairkan.',
                                        style: AppText.bodySm,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (nextPayment != null)
                          _NextPaymentCard(
                            installment: nextPayment,
                            onPay: () async {
                              await context.push(
                                AppRoutes.paymentDetail,
                                extra: nextPayment.id,
                              );
                              if (mounted) {
                                await _service.getInstallments();
                              }
                            },
                          )
                        else
                          const AppCard(
                            padding: EdgeInsets.all(20),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  color: AppColors.success,
                                  size: 32,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Semua Cicilan Lunas!',
                                        style: AppText.h3,
                                      ),
                                      Text(
                                        'Tidak ada tagihan tertunda untuk saat ini.',
                                        style: AppText.bodySm,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        if (allInstallments.isNotEmpty &&
                            _service.installmentsError == null) ...[
                          const SizedBox(height: 14),
                          _ProgressCard(
                            progress: progress,
                            paidCount: paidCount,
                            totalCount: totalCount,
                            remainingAmount: remainingAmount,
                            totalAmount: totalAmount,
                          ),
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Schedule & History',
                                  style: AppText.h2,
                                ),
                              ),
                              AppLink(
                                'View Loans',
                                onTap: () => context.push(AppRoutes.myLoans),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          AppSegmented(
                            options: [
                              'Upcoming (${upcoming.length})',
                              'Paid History (${paid.length})',
                            ],
                            selectedIndex: _tab,
                            onChanged: (i) => setState(() => _tab = i),
                          ),
                          const SizedBox(height: 12),
                          if (items.isEmpty)
                            AppCard(
                              padding: const EdgeInsets.all(24),
                              child: Center(
                                child: Text(
                                  _tab == 0
                                      ? 'Tidak ada cicilan mendatang.'
                                      : 'Belum ada riwayat pembayaran.',
                                  style: AppText.bodySm,
                                ),
                              ),
                            )
                          else
                            for (final item in items) ...[
                              _InstallmentTile(
                                item: item,
                                urgent: _tab == 0 && item == items.first,
                                onTap: _tab == 0
                                    ? () async {
                                        await context.push(
                                          AppRoutes.paymentDetail,
                                          extra: item.id,
                                        );
                                        if (mounted) {
                                          await _service.getInstallments();
                                        }
                                      }
                                    : null,
                              ),
                              const SizedBox(height: 10),
                            ],
                        ],
                      ],
                    ),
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

class _NextPaymentCard extends StatelessWidget {
  const _NextPaymentCard({required this.installment, required this.onPay});

  final Installment installment;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) {
    const white70 = TextStyle(fontSize: 12, color: AppColors.textOnDark);
    final daysRemaining = installment.dueDate.difference(DateTime.now()).inDays;
    final dueSubtitle = daysRemaining >= 0
        ? 'Due in $daysRemaining days (${installment.dueDate.day} ${_monthName(installment.dueDate.month)} ${installment.dueDate.year})'
        : 'Overdue by ${-daysRemaining} days';

    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(
                Icons.event_available,
                background: Color(0x26FFFFFF),
                foreground: AppColors.mint,
                size: 38,
                radius: 10,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NEXT PAYMENT DUE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnDark,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      dueSubtitle,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(
                installment.tag,
                background: const Color(0x1A6FFBBE),
                foreground: AppColors.mint,
                dot: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Amount to Pay', style: white70),
                    Text(
                      formatRupiah(installment.amount),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Installment', style: white70),
                  Text(
                    '${installment.installmentNumber} of ${installment.totalInstallments}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppTile(
            color: const Color(0x14FFFFFF),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Principal Portion', style: white70),
                      Text(
                        formatRupiah(installment.principalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Platform / Fee', style: white70),
                      Text(
                        formatRupiah(installment.serviceFee),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppButton(
            label: 'Pay Now',
            variant: AppButtonVariant.light,
            onPressed: onPay,
          ),
          const SizedBox(height: 12),
          const Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              LiveDot('Virtual Account', textColor: AppColors.textOnDark),
              Text('•  QRIS', style: white70),
              Text('•  OVO / DANA / ShopeePay', style: white70),
            ],
          ),
        ],
      ),
    );
  }

  static String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.progress,
    required this.paidCount,
    required this.totalCount,
    required this.remainingAmount,
    required this.totalAmount,
  });

  final double progress;
  final int paidCount;
  final int totalCount;
  final int remainingAmount;
  final int totalAmount;

  @override
  Widget build(BuildContext context) {
    final pctString = (progress * 100).toStringAsFixed(0);
    final remainingCount = (totalCount - paidCount).clamp(0, totalCount);

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('REPAYMENT PROGRESS', style: AppText.label),
                    const SizedBox(height: 4),
                    Text('$pctString% Completed', style: AppText.h2),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Remaining Balance', style: AppText.bodySm),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      text: formatRupiah(remainingAmount),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                      children: [
                        TextSpan(
                          text:
                              ' / ${(totalAmount / 1000000).toStringAsFixed(1)}M',
                          style: AppText.bodySm,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ProgressLine(value: progress, color: AppColors.primary, height: 10),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$paidCount of $totalCount installments paid',
                  style: AppText.bodySm,
                ),
              ),
              Text(
                '$remainingCount remaining',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InstallmentTile extends StatelessWidget {
  const _InstallmentTile({
    required this.item,
    required this.urgent,
    this.onTap,
  });

  final Installment item;
  final bool urgent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final statusText = item.isPaid
        ? 'Paid'
        : item.isOverdue
        ? 'Overdue'
        : (item.isDueSoon ? 'Due Soon' : 'Not Pay');
    final statusChip = switch (statusText) {
      'Not Pay' => StatusChip.danger(statusText),
      'Paid' => StatusChip.success(statusText),
      _ => StatusChip.neutral(statusText),
    };

    final dateStr = item.isPaid && item.paidDate != null
        ? 'Paid ${item.paidDate!.day} ${_monthName(item.paidDate!.month)} ${item.paidDate!.year}'
        : 'Due ${item.dueDate.day} ${_monthName(item.dueDate.month)} ${item.dueDate.year}';

    final noteStr =
        item.note ??
        (item.isPaid
            ? 'Paid via ${item.paymentMethod ?? 'VA'}'
            : 'Virtual Account billing scheduled');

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
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                child: Row(
                  children: [
                    InitialsAvatar(
                      '#${item.installmentNumber}',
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
                              Text(
                                formatRupiah(item.amount),
                                style: AppText.h3.copyWith(fontSize: 15),
                              ),
                              StatusChip(
                                item.tag,
                                background: item.isPaid
                                    ? AppColors.successBg
                                    : AppColors.surfaceMid,
                                foreground: item.isPaid
                                    ? AppColors.success
                                    : AppColors.primary,
                                fontSize: 10,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dateStr,
                            style: AppText.bodySm.copyWith(
                              color: AppColors.text,
                            ),
                          ),
                          Text(noteStr, style: AppText.caption),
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

  static String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }
}
