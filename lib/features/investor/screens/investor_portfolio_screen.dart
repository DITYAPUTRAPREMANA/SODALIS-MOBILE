import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';
import 'package:myapp/features/investor/widgets/fund_loan_sheet.dart';
import 'package:myapp/features/investor/widgets/investor_state.dart';
import 'package:myapp/features/investor/screens/investor_ledger_screen.dart';

class InvestorPortfolioScreen extends StatefulWidget {
  const InvestorPortfolioScreen({super.key});

  @override
  State<InvestorPortfolioScreen> createState() =>
      _InvestorPortfolioScreenState();
}

class _InvestorPortfolioScreenState extends State<InvestorPortfolioScreen> {
  List<Investment> _investments = [];
  List<InvestorReturn> _returns = [];
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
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
        throw StateError('Sign in as an investor to view your portfolio.');
      }

      final profile = await client
          .from('investor_profiles')
          .select('id')
          .eq('user_id', user.id)
          .maybeSingle();
      if (profile == null) {
        throw StateError('Investor profile was not found.');
      }

      final investmentRows = await client
          .from('investments')
          .select(
            'id,investor_id,loan_id,investment_code,amount,investor_share,'
            'annual_yield_rate,status,returned_amount,created_at,'
            'loans(id,borrower_id,loan_code,borrower_name,major,amount,'
            'tenor_months,monthly_interest_rate,interest_amount,total_amount,'
            'monthly_installment,purpose,status,funded_amount,repaid_amount,'
            'repaid_installments,created_at,updated_at)',
          )
          .eq('investor_id', profile['id'])
          .order('created_at', ascending: false);
      final returnRows = await client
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
        _investments = investmentRows
            .map((row) => Investment.fromJson(Map<String, dynamic>.from(row)))
            .toList(growable: false);
        _returns = returnRows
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

  int get _totalInvested =>
      _investments.fold<int>(0, (sum, investment) => sum + investment.amount);

  int get _totalReturnReceived =>
      _returns.fold<int>(0, (sum, payout) => sum + payout.amount);

  double? get _weightedApr {
    final totalInvested = _totalInvested;
    if (totalInvested == 0) return null;
    final weightedRate = _investments.fold<double>(
      0,
      (sum, investment) => sum + investment.amount * investment.annualYieldRate,
    );
    return weightedRate / totalInvested * 100;
  }

  void _openLedger(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const InvestorLedgerScreen()),
    );
  }

  Widget _buildContractCard(BuildContext context, Investment inv) {
    final m = inv.loan;
    final loan = m?.loan;
    final initials = m?.initials ?? 'LN';
    final name = m?.displayName ?? 'Loan #${inv.code}';
    final major = m?.campusLine ?? '-';

    final isCompleted = inv.isCompleted || (loan?.isPaid ?? false);
    final isRepaying = !isCompleted && (loan?.isActive ?? false);
    final isFunded = !isCompleted && !isRepaying && (loan?.isFunded ?? false);

    final statusChip = isCompleted
        ? const StatusChip.neutral(
            '100% Settled',
            icon: Icons.verified_outlined,
          )
        : isRepaying
        ? const StatusChip.success('Active • Repaying', dot: true)
        : isFunded
        ? const StatusChip.info('Funded • Disbursing', dot: true)
        : const StatusChip.info('Funding', dot: true);

    final tenor = loan?.tenorMonths ?? 0;
    final repaidCount = loan?.repaidInstallments ?? 0;
    final remainingMos = (tenor - repaidCount).clamp(0, tenor);

    final double progress;
    final String progressLabel;
    final String progressValueText;
    final Color progressColor;
    final Color progressValueColor;

    if (isCompleted) {
      progress = 1.0;
      progressLabel = 'Lifecycle Status';
      progressValueText = 'Closed & Settled';
      progressColor = AppColors.success;
      progressValueColor = AppColors.successText;
    } else if (isRepaying) {
      progress = tenor > 0 ? (repaidCount / tenor).clamp(0.0, 1.0) : 0.0;
      progressLabel = 'Payment Progress';
      progressValueText =
          '${(progress * 100).toStringAsFixed(0)}% ($repaidCount / $tenor Paid)';
      progressColor = AppColors.primary;
      progressValueColor = AppColors.text;
    } else {
      progress = m?.fundedRatio ?? 0.0;
      progressLabel = 'Funding Progress';
      progressValueText = '${(progress * 100).toStringAsFixed(0)}% Funded';
      progressColor = AppColors.primary;
      progressValueColor = AppColors.primary;
    }

    final items = isCompleted
        ? [
            InfoItem(
              'PRINCIPAL INVESTED',
              formatRupiah(inv.amount),
              valueSize: 13.5,
            ),
            InfoItem(
              'TOTAL RETURNED',
              formatRupiah(inv.returnedAmount),
              valueSize: 13.5,
              valueColor: AppColors.successText,
            ),
          ]
        : [
            InfoItem('AMOUNT', formatRupiah(inv.amount), valueSize: 13.5),
            InfoItem(
              'EST. MONTHLY',
              formatRupiah(inv.expectedMonthlyReturn),
              valueSize: 13.5,
            ),
            InfoItem(
              isRepaying ? 'REMAINING' : 'TENOR',
              isRepaying ? '$remainingMos Mos' : '$tenor Mos',
              valueSize: 13.5,
              valueColor: isRepaying ? AppColors.primary : AppColors.text,
            ),
          ];

    return _ContractCard(
      initials: initials,
      avatarColor: isCompleted ? AppColors.successDark : AppColors.navy,
      name: name,
      major: major,
      status: statusChip,
      items: items,
      progressLabel: progressLabel,
      progressValueText: progressValueText,
      progressValueColor: progressValueColor,
      progress: progress,
      progressColor: progressColor,
      footer: Column(
        children: [
          Row(
            children: [
              Icon(
                isCompleted
                    ? Icons.check_circle_outline
                    : isRepaying
                    ? Icons.payments_outlined
                    : Icons.shield_outlined,
                size: 15,
                color: (isCompleted || isRepaying)
                    ? AppColors.successText
                    : AppColors.textMuted,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isRepaying || isCompleted
                      ? 'Returned: ${formatRupiah(inv.returnedAmount)}'
                      : (loan?.isFunded ?? false)
                      ? '100% Funded • Menunggu pencairan Xendit'
                      : 'Waiting for 100% loan funding',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: (isCompleted || isRepaying)
                        ? AppColors.successText
                        : AppColors.textMuted,
                  ),
                ),
              ),
              Text(
                inv.code,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (m != null)
                Expanded(
                  child: AppButton(
                    label: 'View Dossier',
                    icon: Icons.visibility_outlined,
                    variant: AppButtonVariant.soft,
                    height: 44,
                    fontSize: 13.5,
                    onPressed: () => showLoanDossier(context, m),
                  ),
                ),
              if (m != null) const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'View Ledger',
                  icon: Icons.receipt_long_outlined,
                  variant: AppButtonVariant.soft,
                  height: 44,
                  fontSize: 13.5,
                  onPressed: () => _openLedger(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = _investments;
    final active = all.where((investment) => !investment.isCompleted).toList();
    final completed = all
        .where((investment) => investment.isCompleted)
        .toList();
    final visible = _tab == 0
        ? all
        : _tab == 1
        ? active
        : completed;
    final labels = [
      'All (${all.length})',
      'Active (${active.length})',
      'Paid (${completed.length})',
    ];

    return Scaffold(
      bottomNavigationBar: const AppBottomNav.investor(current: 2),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(isInvestor: true),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshAll,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    if (_error != null)
                      InvestorErrorBanner(
                        message: _error!,
                        onRetry: _refreshAll,
                      ),
                    Row(
                      children: [
                        const Text('My Portfolio', style: AppText.h1),
                        const SizedBox(width: 8),
                        InitialsAvatar(
                          '${all.length}',
                          size: 24,
                          background: AppColors.surfaceHigh,
                          foreground: AppColors.primary,
                        ),
                        const Spacer(),
                        AppCard(
                          color: AppColors.surfaceHigh,
                          shadow: false,
                          radius: 10,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          onTap: () => _openLedger(context),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 16,
                                color: AppColors.navy,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Ledger',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'All student loans you have funded & active yields.',
                      style: AppText.bodySm,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 142,
                      child: _SummaryCarousel(
                        totalInvested: _totalInvested,
                        totalReturn: _totalReturnReceived,
                        apr: _weightedApr,
                        payoutCount: _returns.length,
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Row(
                      children: [
                        Expanded(
                          child: Text('Funded Contracts', style: AppText.h2),
                        ),
                        Text(
                          'Synced with Supabase',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _PortfolioTabs(
                      labels: labels,
                      selected: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 14),
                    if (_isLoading && !_hasLoaded)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (visible.isEmpty)
                      const InvestorEmptyState(
                        icon: Icons.pie_chart_outline,
                        title: 'Belum ada kontrak pendanaan',
                        message:
                            'Pilih pinjaman di Marketplace untuk mulai mendanai mahasiswa.',
                      )
                    else
                      for (final inv in visible) ...[
                        _buildContractCard(context, inv),
                        const SizedBox(height: 14),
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

class _SummaryCarousel extends StatelessWidget {
  const _SummaryCarousel({
    required this.totalInvested,
    required this.totalReturn,
    required this.apr,
    required this.payoutCount,
  });

  final int totalInvested;
  final int totalReturn;
  final double? apr;
  final int payoutCount;

  @override
  Widget build(BuildContext context) {
    return ListView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      children: [
        _SummaryCard(
          title: 'Total Invested',
          value: formatRupiah(totalInvested),
          icon: Icons.account_balance_wallet_outlined,
          chip: StatusChip.info(
            apr != null ? '${apr!.toStringAsFixed(1)}% APR' : '0% APR',
            icon: Icons.trending_up,
            fontSize: 10,
          ),
          caption: 'active & settled',
        ),
        const SizedBox(width: 12),
        _SummaryCard(
          title: 'Total Return Received',
          value: formatRupiah(totalReturn),
          valueColor: AppColors.success,
          icon: Icons.payments_outlined,
          chip: StatusChip.success(
            '$payoutCount payouts',
            icon: Icons.autorenew,
            fontSize: 10,
          ),
          caption: 'from repayments',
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
                Expanded(
                  child: Text(
                    title,
                    style: AppText.bodySm.copyWith(color: AppColors.text),
                  ),
                ),
                IconBadge(icon, size: 34, radius: 10),
              ],
            ),
            const Spacer(),
            Text(
              value,
              style: AppText.h2.copyWith(fontSize: 22, color: valueColor),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                chip,
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    caption,
                    style: AppText.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PortfolioTabs extends StatelessWidget {
  const _PortfolioTabs({
    required this.labels,
    required this.selected,
    required this.onChanged,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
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
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                progressValueText,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: progressValueColor,
                ),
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
