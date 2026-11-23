import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';
import 'package:myapp/features/investor/widgets/investor_state.dart';

class InvestorLedgerScreen extends StatefulWidget {
  const InvestorLedgerScreen({super.key});

  @override
  State<InvestorLedgerScreen> createState() => _InvestorLedgerScreenState();
}

class _InvestorLedgerScreenState extends State<InvestorLedgerScreen> {
  List<InvestorReturn> _returns = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refreshReturns();
  }

  Future<void> _refreshReturns() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      if (!SupabaseConfig.isConfigured) {
        throw StateError(
          'Supabase is not configured. Pass SUPABASE_URL and '
          'SUPABASE_ANON_KEY with --dart-define.',
        );
      }

      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw StateError('Sign in as an investor to view return history.');
      }

      final profile = await client
          .from('investor_profiles')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();
      if (profile == null) {
        throw StateError('Investor profile was not found.');
      }

      final rows = await client
          .from('investor_returns')
          .select(
            'id,investment_id,loan_id,installment_number,amount,'
            'principal_amount,yield_amount,received_at',
          )
          .eq('investor_id', profile['id'])
          .eq('status', 'settled')
          .order('received_at', ascending: false);

      if (!mounted) return;
      setState(() {
        _returns = rows
            .map(
              (row) => InvestorReturn.fromJson(Map<String, dynamic>.from(row)),
            )
            .toList(growable: false);
        _hasLoaded = true;
      });
    } on PostgrestException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _hasLoaded = true;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _hasLoaded = true;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
    final returns = _returns;
    final totalPrincipal = returns.fold<int>(
      0,
      (s, r) => s + r.principalAmount,
    );
    final totalYield = returns.fold<int>(0, (s, r) => s + r.yieldAmount);
    final totalReturn = returns.fold<int>(0, (s, r) => s + r.amount);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleTopBar('Yield & Return Ledger'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshReturns,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    if (_error != null)
                      InvestorErrorBanner(
                        message: _error!,
                        onRetry: _refreshReturns,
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
                    if (_isLoading && !_hasLoaded)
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
