import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_loan_model.dart';
import 'package:myapp/features/investor/services/investor_service.dart';

class InvestorScoreDetailScreen extends StatefulWidget {
  const InvestorScoreDetailScreen({super.key, required this.loanId});

  final String loanId;

  @override
  State<InvestorScoreDetailScreen> createState() =>
      _InvestorScoreDetailScreenState();
}

class _InvestorScoreDetailScreenState extends State<InvestorScoreDetailScreen> {
  late Future<InvestorLoanModel> _loan;

  @override
  void initState() {
    super.initState();
    _loan = InvestorService.instance.getLoanDetails(widget.loanId);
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
              child: FutureBuilder<InvestorLoanModel>(
                future: _loan,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Investor loan details could not be loaded. Please try again later.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }

                  final loan = snapshot.requireData;
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      const Text('Investor Due Diligence', style: AppText.h1),
                      const SizedBox(height: 12),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loan.borrowerAlias, style: AppText.h2),
                            Text(
                              loan.major,
                              style: AppText.bodySm,
                            ),
                            const SizedBox(height: 12),
                            InfoGrid(
                              separate: true,
                              items: [
                                InfoItem(
                                  'REQUESTED',
                                  formatRupiah(loan.amount),
                                ),
                                InfoItem('TENOR', '${loan.tenorMonths} months'),
                                InfoItem('PURPOSE', loan.purpose),
                                InfoItem('STATUS', loan.status),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      AppCard(
                        gradient: AppColors.darkCardGradient,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'AI RISK ASSESSMENT',
                              style: TextStyle(
                                color: AppColors.textOnDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _Metric(
                              label: 'AI Score',
                              value: '${loan.aiScore} / 850',
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Only the model Credit Score is stored. '
                              'Risk tiers and additional trust scores are not '
                              'provided by the model.',
                              style: AppText.bodySm.copyWith(
                                color: AppColors.textOnDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppText.bodySm.copyWith(color: Colors.white),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
