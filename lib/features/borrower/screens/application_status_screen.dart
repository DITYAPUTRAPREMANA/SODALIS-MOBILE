import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/borrower_loan_model.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';

class ApplicationStatusScreen extends StatefulWidget {
  const ApplicationStatusScreen({super.key, required this.loanId});

  final String loanId;

  @override
  State<ApplicationStatusScreen> createState() =>
      _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen> {
  late Future<BorrowerLoanModel> _loan;

  @override
  void initState() {
    super.initState();
    _loan = BorrowerService.instance.getLoanStatus(widget.loanId);
  }

  void _reload() {
    setState(() {
      _loan = BorrowerService.instance.getLoanStatus(widget.loanId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.borrower(current: 1),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(),
            Expanded(
              child: FutureBuilder<BorrowerLoanModel>(
                future: _loan,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _StatusMessage(
                      message:
                          'Status pengajuan belum dapat dimuat. Periksa koneksi, lalu coba lagi.',
                      onRetry: _reload,
                    );
                  }

                  final loan = snapshot.requireData;
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Icon(
                        Icons.assignment_turned_in_outlined,
                        color: AppColors.primary,
                        size: 52,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Application Status',
                        style: AppText.h1,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        loan.status.toUpperCase(),
                        style: AppText.h2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Application ${loan.loanCode}',
                              style: AppText.h3,
                            ),
                            const SizedBox(height: 12),
                            InfoGrid(
                              separate: true,
                              items: [
                                InfoItem('AMOUNT', formatRupiah(loan.amount)),
                                InfoItem('TENOR', '${loan.tenorMonths} months'),
                                InfoItem('PURPOSE', loan.purpose),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _reload,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Refresh status'),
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

class _StatusMessage extends StatelessWidget {
  const _StatusMessage({required this.message, required this.onRetry});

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
