import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/services/investor_service.dart';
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
  final _service = InvestorService.instance;

  @override
  void initState() {
    super.initState();
    _service.refreshAll();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final profile = _service.profile;
        final firstName = (profile?.fullName.trim().split(' ').first) ?? '';
        final open = _service.openLoans;
        final apr = _service.weightedApr;

        return Scaffold(
          bottomNavigationBar: const AppBottomNav.investor(current: 0),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const PortalHeader(isInvestor: true),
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
                          capital: _service.totalActiveCapital,
                          apr: apr,
                          onManage: () =>
                              context.push(AppRoutes.investorLedger),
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
                                  value:
                                      '${_service.repayingCount + _service.fundingCount} Loans',
                                  footer: LiveDot(
                                    '${_service.repayingCount} Repaying • ${_service.fundingCount} Funding',
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SmallStat(
                                  title: 'Total Yield Paid',
                                  icon: Icons.insights,
                                  value: formatRupiah(
                                    _service.totalYieldReceived,
                                  ),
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
                                          '${_service.returns.length} payouts received',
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
                                onTap: () =>
                                    context.push(AppRoutes.investorLedger),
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
                        if (_service.isLoading && !_service.hasLoaded)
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
      },
    );
  }
}

class _CapitalCard extends StatelessWidget {
  const _CapitalCard({
    required this.capital,
    required this.apr,
    required this.onManage,
  });

  final int capital;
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
                const Expanded(
                  child: Text(
                    'Protected',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                AppLink(
                  'Manage',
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
