import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';
import 'package:myapp/features/investor/services/investor_service.dart';
import 'package:myapp/features/investor/widgets/fund_loan_sheet.dart';
import 'package:myapp/features/investor/widgets/investor_state.dart';

enum _Sort { newest, score, yield, amount }

class LoanMarketplaceScreen extends StatefulWidget {
  const LoanMarketplaceScreen({super.key});

  @override
  State<LoanMarketplaceScreen> createState() => _LoanMarketplaceScreenState();
}

class _LoanMarketplaceScreenState extends State<LoanMarketplaceScreen> {
  final _service = InvestorService.instance;

  int _filter = 1;
  String _query = '';
  _Sort _sort = _Sort.newest;

  @override
  void initState() {
    super.initState();
    _service.refreshAll();
  }

  bool _matchesFilter(MarketplaceLoan m, int filter) {
    switch (filter) {
      case 1:
        return m.isOpen;
      case 2:
        return m.loan.isActive;
      case 3:
        return m.loan.isPaid;
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final all = _service.marketplace;
        final filters = [
          'All (${all.length})',
          'Open for Funding (${all.where((m) => _matchesFilter(m, 1)).length})',
          'Active (${all.where((m) => _matchesFilter(m, 2)).length})',
          'Paid (${all.where((m) => _matchesFilter(m, 3)).length})',
        ];

        final q = _query.toLowerCase();
        final listings = all
            .where((m) => _matchesFilter(m, _filter))
            .where(
              (m) =>
                  q.isEmpty ||
                  '${m.displayName} ${m.campusLine} ${m.loan.purpose}'
                      .toLowerCase()
                      .contains(q),
            )
            .toList();
        switch (_sort) {
          case _Sort.newest:
            break;
          case _Sort.score:
            listings.sort((a, b) => b.loan.aiScore.compareTo(a.loan.aiScore));
          case _Sort.yield:
            listings.sort((a, b) => b.investorApr.compareTo(a.investorApr));
          case _Sort.amount:
            listings.sort((a, b) => b.loan.amount.compareTo(a.loan.amount));
        }

        final openCount = all.where((m) => m.isOpen).length;
        final totalFunded = all.fold<int>(0, (s, m) => s + m.loan.fundedAmount);

        return Scaffold(
          bottomNavigationBar: const AppBottomNav.investor(current: 1),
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
                            const Expanded(
                              child: Text('Browse Borrowers', style: AppText.h1),
                            ),
                            StatusChip(
                              '$openCount Open',
                              background: AppColors.surfaceHigh,
                              foreground: AppColors.navy,
                              dot: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                onChanged: (v) => setState(() => _query = v),
                                textInputAction: TextInputAction.search,
                                decoration: appInputDecoration(
                                  hint: 'Search borrower, campus, major...',
                                  prefixIcon: Icons.search,
                                  fillColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            PopupMenuButton<_Sort>(
                              tooltip: 'Sort',
                              onSelected: (s) => setState(() => _sort = s),
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: _Sort.newest,
                                  child: Text('Newest'),
                                ),
                                PopupMenuItem(
                                  value: _Sort.score,
                                  child: Text('Highest AI Score'),
                                ),
                                PopupMenuItem(
                                  value: _Sort.yield,
                                  child: Text('Highest Yield'),
                                ),
                                PopupMenuItem(
                                  value: _Sort.amount,
                                  child: Text('Largest Amount'),
                                ),
                              ],
                              child: const AppCard(
                                padding: EdgeInsets.all(13),
                                radius: 12,
                                child: Icon(Icons.tune, color: AppColors.navy),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        FilterPills(
                          options: filters,
                          selected: _filter,
                          onChanged: (i) => setState(() => _filter = i),
                        ),
                        const SizedBox(height: 16),
                        _ImpactPoolCard(
                          totalFunded: totalFunded,
                          loanCount: all.length,
                        ),
                        const SizedBox(height: 16),
                        if (_service.isLoading && !_service.hasLoaded)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (listings.isEmpty)
                          const InvestorEmptyState(
                            icon: Icons.search_off,
                            title: 'Tidak ada borrower',
                            message:
                                'Belum ada pinjaman yang cocok dengan filter atau pencarian ini.',
                          ),
                        for (final l in listings) ...[
                          _ListingCard(
                            item: l,
                            onFund: () => showFundLoanSheet(context, l),
                          ),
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
      },
    );
  }
}

class _ImpactPoolCard extends StatelessWidget {
  const _ImpactPoolCard({required this.totalFunded, required this.loanCount});

  final int totalFunded;
  final int loanCount;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.darkCardGradient,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'COMMUNITY IMPACT POOL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF93C5FD),
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Empower Next-Gen Engineers & Scholars',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatRupiah(totalFunded)} funded across $loanCount student loans on Sodalis.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textOnDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              AppAssets.photoCommunity,
              width: 84,
              height: 84,
              fit: BoxFit.cover,
            ),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.item, required this.onFund});

  final MarketplaceLoan item;
  final VoidCallback onFund;

  @override
  Widget build(BuildContext context) {
    final l = item.loan;
    final statusChip = l.isPaid
        ? const StatusChip.neutral('PAID', fontSize: 10)
        : l.isActive
        ? const StatusChip.success('ACTIVE', fontSize: 10)
        : const StatusChip.pending('PENDING', fontSize: 10);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(item.initials, size: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            item.displayName,
                            style: AppText.h3.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    Text(item.campusLine, style: AppText.bodySm),
                  ],
                ),
              ),
              statusChip,
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(
            items: [
              InfoItem('Amount Needed', formatRupiah(l.amount), valueSize: 20),
              InfoItem('Tenor', '${l.tenorMonths} Months', valueSize: 15),
              InfoItem(
                'Installment / mo',
                formatRupiah(l.monthlyInstallment),
                valueSize: 15,
              ),
              InfoItem('Purpose', l.purpose, valueSize: 15),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Funded ${formatRupiah(l.fundedAmount)} of ${formatRupiah(l.amount)}',
                  style: AppText.bodySm,
                ),
              ),
              Text(
                '${(item.fundedRatio * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ProgressLine(value: item.fundedRatio, color: AppColors.primary),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: 'AI Score: ',
                    children: [
                      TextSpan(
                        text: '${l.aiScore}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                  style: AppText.bodySm.copyWith(color: AppColors.text),
                ),
              ),
              StatusChip.success(l.riskTier, fontSize: 10),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: l.aiScore / 850),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.percent, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                '${item.investorApr.toStringAsFixed(1)}% Est. APR',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Dossier',
                  icon: Icons.visibility_outlined,
                  variant: AppButtonVariant.soft,
                  height: 48,
                  onPressed: () => showLoanDossier(context, item),
                ),
              ),
              if (item.isOpen) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: 'Fund Loan',
                    icon: Icons.handshake_outlined,
                    height: 48,
                    onPressed: onFund,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
