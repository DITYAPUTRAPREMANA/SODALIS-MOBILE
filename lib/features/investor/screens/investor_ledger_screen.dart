import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';
import 'package:myapp/features/investor/services/investor_service.dart';
import 'package:myapp/features/investor/widgets/investor_state.dart';

class InvestorLedgerScreen extends StatefulWidget {
  const InvestorLedgerScreen({super.key});

  @override
  State<InvestorLedgerScreen> createState() => _InvestorLedgerScreenState();
}

class _InvestorLedgerScreenState extends State<InvestorLedgerScreen> {
  final _service = InvestorService.instance;

  @override
  void initState() {
    super.initState();
    if (!_service.hasLoaded) {
      _service.refreshAll();
    }
  }

  static String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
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
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final returns = _service.returns;
        final totalPrincipal = returns.fold<int>(
          0,
          (s, r) => s + r.principalAmount,
        );
        final totalYield = returns.fold<int>(0, (s, r) => s + r.yieldAmount);
        final totalReturn = _service.totalReturnReceived;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const TitleTopBar('Yield & Return Ledger'),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _service.refreshAll,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        if (_service.error != null)
                          InvestorErrorBanner(
                            message: _service.error!,
                            onRetry: _service.refreshAll,
                          ),
                        AppCard(
                          gradient: AppColors.darkCardGradient,
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TOTAL RETURN RECEIVED',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textOnDark,
                                  letterSpacing: 0.6,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                formatRupiah(totalReturn),
                                style: const TextStyle(
                                  fontSize: 30,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 14),
                              AppTile(
                                color: const Color(0x14FFFFFF),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Principal Returned',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textOnDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            formatRupiah(totalPrincipal),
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Net Yield Earned',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: AppColors.textOnDark,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '+${formatRupiah(totalYield)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.mint,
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
                        const SizedBox(height: 20),
                        SectionLabel(
                          'Repayment Payout History',
                          trailing: Text(
                            '${returns.length} entries',
                            style: AppText.caption,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (_service.isLoading && !_service.hasLoaded)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (returns.isEmpty)
                          const InvestorEmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: 'Belum ada dana masuk',
                            message:
                                'Pengembalian pokok dan yield akan otomatis tercatat di sini saat borrower membayar cicilan.',
                          )
                        else
                          for (final r in returns) ...[
                            _ReturnTile(
                              item: r,
                              dateLabel: _formatDate(r.receivedAt),
                            ),
                            const SizedBox(height: 10),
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

class _ReturnTile extends StatelessWidget {
  const _ReturnTile({required this.item, required this.dateLabel});

  final InvestorReturn item;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          InitialsAvatar(
            '#${item.installmentNumber}',
            size: 42,
            background: AppColors.successBg,
            foreground: AppColors.success,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+${formatRupiah(item.amount)}',
                  style: AppText.h3.copyWith(
                    fontSize: 15.5,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pokok ${formatRupiah(item.principalAmount)} • Yield +${formatRupiah(item.yieldAmount)}',
                  style: AppText.bodySm,
                ),
                Text(dateLabel, style: AppText.caption),
              ],
            ),
          ),
          const StatusChip.success('Settled', fontSize: 10),
        ],
      ),
    );
  }
}
