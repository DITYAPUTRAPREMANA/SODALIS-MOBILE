import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/services/xendit_gateway_service.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/borrower_loan_model.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class ApplicationStatusScreen extends StatefulWidget {
  const ApplicationStatusScreen({super.key, required this.loanId});

  final String loanId;

  @override
  State<ApplicationStatusScreen> createState() =>
      _ApplicationStatusScreenState();
}

class _ApplicationStatusScreenState extends State<ApplicationStatusScreen> {
  late Future<({BorrowerLoanModel loan, LoanDisbursement? disbursement})>
  _future;
  bool _disbursing = false;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<({BorrowerLoanModel loan, LoanDisbursement? disbursement})>
  _load() async {
    final loan = await BorrowerService.instance.getLoanStatus(widget.loanId);
    final disbursement = await XenditGatewayService.instance
        .getLoanDisbursement(widget.loanId);
    return (loan: loan, disbursement: disbursement);
  }

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  Future<void> _refreshStatus() async {
    final future = _load();
    setState(() {
      _future = future;
    });

    try {
      final data = await future;
      if (!mounted) return;
      if (data.loan.status.toLowerCase() == 'approved_disburse') {
        context.go(AppRoutes.borrowerDashboard);
      }
    } catch (error) {
      if (mounted) showInfo(context, 'Gagal memperbarui status: $error');
    }
  }

  Future<void> _triggerDisbursement() async {
    setState(() => _disbursing = true);
    try {
      await XenditGatewayService.instance.triggerDisbursement(widget.loanId);
      if (!mounted) return;
      showInfo(context, 'Permintaan pencairan dana telah dikirim ke Xendit.');
      _reload();
    } catch (e) {
      if (mounted) showInfo(context, 'Gagal mencairkan dana: $e');
    } finally {
      if (mounted) setState(() => _disbursing = false);
    }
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
              child:
                  FutureBuilder<
                    ({BorrowerLoanModel loan, LoanDisbursement? disbursement})
                  >(
                    future: _future,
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

                      final data = snapshot.requireData;
                      final loan = data.loan;
                      final disb = data.disbursement;
                      final canTriggerDisbursement =
                          loan.status == 'funded' &&
                          (disb == null ||
                              disb.isFailed ||
                              disb.status == 'ACCEPTED');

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
                                    InfoItem(
                                      'AMOUNT',
                                      formatRupiah(loan.amount),
                                    ),
                                    InfoItem(
                                      'TENOR',
                                      '${loan.tenorMonths} months',
                                    ),
                                    InfoItem('PURPOSE', loan.purpose),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (disb != null || canTriggerDisbursement) ...[
                            const SizedBox(height: 14),
                            AppCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Expanded(
                                        child: Text(
                                          'Pencairan Dana (Xendit)',
                                          style: AppText.h3,
                                        ),
                                      ),
                                      StatusChip.info(
                                        disb?.status ?? 'READY',
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  if (disb != null) ...[
                                    Text(
                                      'Tujuan: ${disb.bankCode} • ${disb.accountNumber} (${disb.accountName})',
                                      style: AppText.bodySm,
                                    ),
                                    if (disb.failureCode != null &&
                                        disb.failureCode!.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        'Catatan: ${disb.failureCode}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.error,
                                        ),
                                      ),
                                    ],
                                  ] else
                                    const Text(
                                      'Pendanaan telah terpenuhi 100%. Klik tombol di bawah untuk mencairkan dana ke rekening bank Anda.',
                                      style: AppText.bodySm,
                                    ),
                                  if (canTriggerDisbursement) ...[
                                    const SizedBox(height: 12),
                                    AppButton(
                                      label: _disbursing
                                          ? 'Memproses Pencairan...'
                                          : (disb?.status == 'ACCEPTED'
                                                ? 'Cek Status Pencairan Xendit'
                                                : 'Cairkan Dana Pinjaman'),
                                      icon: Icons.account_balance_outlined,
                                      onPressed: _disbursing
                                          ? null
                                          : _triggerDisbursement,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _refreshStatus,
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
