import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/borrower_loan_model.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  late Future<List<BorrowerLoanModel>> _loans;

  @override
  void initState() {
    super.initState();
    _loans = BorrowerService.instance.getMyLoans();
  }

  void _reload() {
    setState(() {
      _loans = BorrowerService.instance.getMyLoans();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.borrower(current: 0),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(),
            Expanded(
              child: FutureBuilder<List<BorrowerLoanModel>>(
                future: _loans,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return _Message(
                      message:
                          'Daftar pengajuan belum dapat dimuat. Periksa koneksi, lalu coba lagi.',
                      onRetry: _reload,
                    );
                  }

                  final loans = snapshot.requireData;
                  if (loans.isEmpty) {
                    return _Message(
                      message: 'Belum ada pengajuan pinjaman.',
                      onRetry: _reload,
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async => _reload(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                      children: [
                        const Text('My Loans & Status', style: AppText.h1),
                        const SizedBox(height: 4),
                        const Text(
                          'Lihat status dan detail umum pengajuan pinjaman Anda.',
                          style: AppText.bodySm,
                        ),
                        const SizedBox(height: 16),
                        for (final loan in loans) ...[
                          _LoanCard(loan: loan),
                          const SizedBox(height: 12),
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

class _LoanCard extends StatelessWidget {
  const _LoanCard({required this.loan});

  final BorrowerLoanModel loan;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(Icons.school_outlined),
              const SizedBox(width: 10),
              Expanded(child: Text(loan.loanCode, style: AppText.h3)),
              StatusChip.neutral(loan.status),
            ],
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
          const SizedBox(height: 12),
          AppButton(
            label: 'View Application Status',
            trailingIcon: Icons.arrow_forward,
            onPressed: () =>
                context.push(AppRoutes.applicationStatusPath(loan.id)),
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
              label: const Text('Muat ulang'),
            ),
          ],
        ),
      ),
    );
  }
}
