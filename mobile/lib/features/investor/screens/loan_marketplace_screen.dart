import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_loan_model.dart';
import 'package:myapp/features/investor/services/investor_service.dart';
import 'package:myapp/features/investor/widgets/fund_loan_sheet.dart';
import 'package:myapp/routes/app_router.dart';

class LoanMarketplaceScreen extends StatefulWidget {
  const LoanMarketplaceScreen({super.key});

  @override
  State<LoanMarketplaceScreen> createState() => _LoanMarketplaceScreenState();
}

class _LoanMarketplaceScreenState extends State<LoanMarketplaceScreen> {
  late Future<List<InvestorLoanModel>> _loans;
  String _query = '';
  String? _fundingLoanId;

  @override
  void initState() {
    super.initState();
    _loans = InvestorService.instance.getMarketplaceLoans();
  }

  void _reload() {
    setState(() {
      _loans = InvestorService.instance.getMarketplaceLoans();
    });
  }

  Future<void> _fundLoan(InvestorLoanModel loan) async {
    setState(() => _fundingLoanId = loan.id);
    try {
      final fundingLoan = await InvestorService.instance.getFundingLoan(
        loan.id,
      );
      if (!mounted) return;
      await showFundLoanSheet(context, fundingLoan);
      if (mounted) _reload();
    } catch (error) {
      if (mounted) showInfo(context, 'Gagal membuka pendanaan: $error');
    } finally {
      if (mounted) setState(() => _fundingLoanId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.investor(current: 1),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(isInvestor: true),
            Expanded(
              child: FutureBuilder<List<InvestorLoanModel>>(
                future: _loans,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _Message(
                      message:
                          'Marketplace tidak dapat dimuat dari Supabase. Periksa akses database, lalu coba lagi.',
                      onRetry: _reload,
                    );
                  }

                  final query = _query.trim().toLowerCase();
                  final listings = snapshot.requireData
                      .where((loan) {
                        final searchable =
                            '${loan.borrowerAlias} ${loan.borrowerName} ${loan.loanCode} ${loan.major} ${loan.purpose}'
                                .toLowerCase();
                        return query.isEmpty || searchable.contains(query);
                      })
                      .toList(growable: false);

                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Browse Borrowers',
                                style: AppText.h1,
                              ),
                            ),
                            StatusChip(
                              '${listings.length} listings',
                              background: AppColors.surfaceHigh,
                              foreground: AppColors.navy,
                              dot: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          onChanged: (value) => setState(() => _query = value),
                          textInputAction: TextInputAction.search,
                          decoration: appInputDecoration(
                            hint: 'Search borrower, campus, major...',
                            prefixIcon: Icons.search,
                            fillColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (listings.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Text(
                              'Tidak ada pengajuan yang tersedia.',
                              textAlign: TextAlign.center,
                              style: AppText.body,
                            ),
                          ),
                        for (final loan in listings) ...[
                          _ListingCard(
                            loan: loan,
                            isFunding: _fundingLoanId == loan.id,
                            onViewDetails: () => context.push(
                              AppRoutes.investorScoreDetailPath(loan.id),
                            ),
                            onFund: () => _fundLoan(loan),
                          ),
                          const SizedBox(height: 14),
                        ],
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.loan,
    required this.isFunding,
    required this.onViewDetails,
    required this.onFund,
  });

  final InvestorLoanModel loan;
  final bool isFunding;
  final VoidCallback onViewDetails;
  final VoidCallback onFund;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(Icons.school_outlined, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(loan.borrowerAlias, style: AppText.h3),
                    Text(loan.major, style: AppText.bodySm),
                  ],
                ),
              ),
              loan.status == 'approved_disburse'
                  ? const StatusChip.success('APPROVED', fontSize: 10)
                  : StatusChip.pending(loan.status.toUpperCase(), fontSize: 10),
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(
            separate: true,
            items: [
              InfoItem('AMOUNT', formatRupiah(loan.amount)),
              InfoItem('TENOR', '${loan.tenorMonths} months'),
              InfoItem(
                'INSTALLMENT / MO',
                formatRupiah(loan.monthlyInstallment),
              ),
              InfoItem('PURPOSE', loan.purpose),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'AI Credit Metric',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Text(
                '${loan.aiScore} / 850',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: (loan.aiScore / 850).clamp(0, 1)),
          const SizedBox(height: 12),
          AppButton(
            label: 'View Investor Risk Details',
            trailingIcon: Icons.arrow_forward,
            height: 48,
            onPressed: onViewDetails,
          ),
          const SizedBox(height: 8),
          AppButton(
            label: isFunding ? 'Loading...' : 'Fund This Loan',
            icon: Icons.handshake_outlined,
            height: 48,
            onPressed: isFunding ? null : onFund,
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center, style: AppText.body),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
