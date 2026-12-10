import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/services/xendit_gateway_service.dart';
import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';
import 'package:myapp/features/investor/screens/investor_ledger_screen.dart';
import 'package:myapp/features/investor/widgets/fund_loan_sheet.dart';
import 'package:myapp/features/investor/widgets/investor_state.dart';
import 'package:myapp/features/investor/widgets/loan_request_card.dart';
import 'package:myapp/routes/app_router.dart';

class InvestorDashboardScreen extends StatefulWidget {
  const InvestorDashboardScreen({super.key});

  @override
  State<InvestorDashboardScreen> createState() =>
      _InvestorDashboardScreenState();
}

class _InvestorDashboardScreenState extends State<InvestorDashboardScreen> {
  InvestorProfile? _profile;
  List<MarketplaceLoan> _openLoans = [];
  List<Investment> _investments = [];
  List<InvestorReturn> _returns = [];
  int _availableBalance = 0;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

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
        throw StateError('Sign in as an investor to view the dashboard.');
      }

      final profileRow = await client
          .from('investor_profiles')
          .select(
            'id,user_id,full_name,email,phone,investor_type,bank_name,'
            'bank_account,total_invested,total_return,is_verified',
          )
          .eq('user_id', user.id)
          .maybeSingle();
      if (profileRow == null) {
        throw StateError('Investor profile was not found.');
      }

      final openLoanRows = await client
          .from('loans')
          .select(
            'id,borrower_id,loan_code,borrower_name,major,amount,tenor_months,'
            'monthly_interest_rate,interest_amount,total_amount,'
            'monthly_installment,purpose,home_ownership,parent_job,'
            'residence_type,previous_loan,working_student,'
            'payment_history_months,parental_income,sks,attendance,gpa,'
            'dependents,ai_score,risk_tier,status,funded_amount,repaid_amount,'
            'repaid_installments,created_at,updated_at',
          )
          .inFilter('status', [
            'pending',
            'under_review',
            'approved',
            'approved_disburse',
          ])
          .not('ai_score', 'is', null)
          .order('created_at', ascending: false);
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
          .eq('investor_id', profileRow['id'])
          .order('created_at', ascending: false);
      final returnRows = await client
          .from('investor_returns')
          .select(
            'id,investment_id,loan_id,installment_number,amount,'
            'principal_amount,yield_amount,received_at',
          )
          .eq('investor_id', profileRow['id'])
          .eq('status', 'settled')
          .order('received_at', ascending: false);

      final availableBalance = await XenditGatewayService.instance
          .getInvestorAvailableBalance();

      if (!mounted) return;
      setState(() {
        _availableBalance = availableBalance;
        _profile = InvestorProfile.fromJson(
          Map<String, dynamic>.from(profileRow),
        );
        _openLoans = openLoanRows
            .map(
              (row) => MarketplaceLoan.fromJson(Map<String, dynamic>.from(row)),
            )
            .where((loan) => loan.isOpen)
            .toList(growable: false);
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

  int get _totalActiveCapital => _investments
      .where((investment) => investment.isActive)
      .fold<int>(0, (sum, investment) => sum + investment.amount);

  int get _repayingCount => _investments
      .where((investment) => investment.loan?.loan.isActive ?? false)
      .map((investment) => investment.loanId)
      .toSet()
      .length;

  int get _fundingCount => _investments
      .where((investment) => investment.loan?.loan.isPending ?? false)
      .map((investment) => investment.loanId)
      .toSet()
      .length;

  int get _totalYieldReceived =>
      _returns.fold<int>(0, (sum, payout) => sum + payout.yieldAmount);

  double? get _weightedApr {
    final activeInvestments = _investments
        .where((investment) => investment.isActive)
        .toList(growable: false);
    final totalCapital = activeInvestments.fold<int>(
      0,
      (sum, investment) => sum + investment.amount,
    );
    if (totalCapital == 0) return null;
    final weightedRate = activeInvestments.fold<double>(
      0,
      (sum, investment) => sum + investment.amount * investment.annualYieldRate,
    );
    return weightedRate / totalCapital * 100;
  }

  void _openLedger(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const InvestorLedgerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    final firstName = (profile?.fullName.trim().split(' ').first) ?? '';
    final open = _openLoans;
    final apr = _weightedApr;

    return Scaffold(
      bottomNavigationBar: const AppBottomNav.investor(current: 0),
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
                        Expanded(
                          child: Text(
                            firstName.isEmpty
                                ? 'Welcome 👋'
                                : 'Welcome, $firstName 👋',
                            style: AppText.h1,
                          ),
                        ),
                        StatusChip(
                          (profile?.isVerified ?? false)
                              ? 'Verified'
                              : 'Under Review',
                          background: AppColors.surfaceHigh,
                          foreground: AppColors.navy,
                          icon: Icons.verified,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Row(
                      children: [
                        Flexible(
                          child: Text(
                            'SODALIS Institutional & Micro-Lending Portal',
                            style: AppText.bodySm,
                          ),
                        ),
                        SizedBox(width: 6),
                        LiveDot(''),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _CapitalCard(
                      capital: _totalActiveCapital,
                      availableBalance: _availableBalance,
                      apr: apr,
                      onManage: () => _openLedger(context),
                    ),
                    const SizedBox(height: 12),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _SmallStat(
                              title: 'Active Loans',
                              icon: Icons.folder_shared_outlined,
                              value: '${_repayingCount + _fundingCount} Loans',
                              footer: LiveDot(
                                '$_repayingCount Repaying • $_fundingCount Funding',
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _SmallStat(
                              title: 'Total Yield Paid',
                              icon: Icons.insights,
                              value: formatRupiah(_totalYieldReceived),
                              valueColor: AppColors.success,
                              footer: Row(
                                children: [
                                  const Icon(
                                    Icons.verified_outlined,
                                    size: 14,
                                    color: AppColors.successText,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      '${_returns.length} payouts received',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const SectionLabel('Quick Actions'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.person_search_outlined,
                            label: 'Browse\nStudents',
                            highlighted: true,
                            onTap: () => context.go(AppRoutes.marketplace),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.pie_chart_outline,
                            label: 'My Portfolio',
                            onTap: () => context.go(AppRoutes.portfolio),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickAction(
                            icon: Icons.savings_outlined,
                            label: 'Yield Ledger',
                            onTap: () => _openLedger(context),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        const Icon(
                          Icons.notifications_active_outlined,
                          color: AppColors.navy,
                          size: 22,
                        ),
                        const SizedBox(width: 8),
                        const Text('New Loan Requests', style: AppText.h2),
                        const SizedBox(width: 8),
                        StatusChip.info('${open.length} open'),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Underwritten via decentralized AI risk assessment',
                      style: AppText.bodySm,
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading && !_hasLoaded)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (open.isEmpty)
                      const InvestorEmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'Belum ada permintaan pinjaman',
                        message:
                            'Pengajuan pinjaman baru dari borrower akan muncul di sini.',
                      )
                    else
                      for (final r in open.take(3)) ...[
                        LoanRequestCard(
                          item: r,
                          onViewDossier: () => showLoanDossier(context, r),
                          onFund: () => showFundLoanSheet(context, r),
                        ),
                        const SizedBox(height: 14),
                      ],
                    if (open.length > 3)
                      AppButton(
                        label: 'See All in Marketplace',
                        variant: AppButtonVariant.soft,
                        trailingIcon: Icons.arrow_forward,
                        onPressed: () => context.go(AppRoutes.marketplace),
                      ),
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

class _CapitalCard extends StatelessWidget {
  const _CapitalCard({
    required this.capital,
    required this.availableBalance,
    required this.apr,
    required this.onManage,
  });

  final int capital;
  final int availableBalance;
  final double? apr;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'TOTAL ACTIVE CAPITAL',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textOnDark,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (apr != null)
                      StatusChip(
                        '${apr!.toStringAsFixed(1)}% APR',
                        background: const Color(0x2610B981),
                        foreground: AppColors.mint,
                        icon: Icons.trending_up,
                        fontSize: 10,
                      ),
                    const Spacer(),
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      color: Color(0x80FFFFFF),
                      size: 30,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    formatRupiah(capital),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0x14FFFFFF),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 16,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Saldo Tersedia: ${formatRupiah(availableBalance)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                AppLink(
                  'Tarik / Ledger',
                  trailingIcon: Icons.arrow_forward,
                  style: AppText.link.copyWith(
                    color: Colors.white,
                    fontSize: 12.5,
                  ),
                  onTap: onManage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({
    required this.title,
    required this.icon,
    required this.value,
    required this.footer,
    this.valueColor = AppColors.text,
  });

  final String title;
  final IconData icon;
  final String value;
  final Color valueColor;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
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
              IconBadge(icon, size: 30, radius: 8),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppText.h2.copyWith(color: valueColor)),
          ),
          const SizedBox(height: 6),
          footer,
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted ? Colors.white : AppColors.navy;
    return AppCard(
      onTap: onTap,
      color: highlighted ? AppColors.primary : Colors.white,
      radius: 12,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      child: SizedBox(
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: fg, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
