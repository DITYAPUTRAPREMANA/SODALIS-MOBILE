import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/loan.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class BorrowerDashboardScreen extends StatefulWidget {
  const BorrowerDashboardScreen({super.key});

  @override
  State<BorrowerDashboardScreen> createState() => _BorrowerDashboardScreenState();
}

class _BorrowerDashboardScreenState extends State<BorrowerDashboardScreen> {
  final _service = BorrowerService.instance;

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
        final profile = _service.currentProfile;
        final loans = _service.currentLoans;
        final activeLoans = loans.where((l) => l.isActive).toList();
        final pendingLoans = loans.where((l) => l.isPending).toList();

        // Cari pinjaman aktif utama
        final primaryLoan = activeLoans.isNotEmpty ? activeLoans.first : null;
        final nextInstallment = _service.getNextUnpaidInstallment();

        // Hitung total saldo pinjaman aktif dari database
        final activeBalance = primaryLoan?.amount ?? 0;
        final progress = primaryLoan?.progress ?? 0.0;
        final repaidCount = primaryLoan?.repaidInstallments ?? 0;
        final totalTenor = primaryLoan?.tenorMonths ?? 0;

        return Scaffold(
          bottomNavigationBar: const AppBottomNav.borrower(current: 0),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const PortalHeader(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _service.refreshAll(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('Hello, ${profile.fullName.split(' ').first}', style: AppText.h2)),
                            StatusChip(
                              profile.isVerified ? 'Verified Student' : 'Under Review',
                              background: AppColors.surfaceHigh,
                              foreground: AppColors.navy,
                              icon: Icons.verified,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text('${profile.university} • ${profile.major}', style: AppText.bodySm),
                        const SizedBox(height: 16),
                        _LoanBalanceCard(
                          balance: activeBalance,
                          installmentAmount: nextInstallment?.amount ?? (primaryLoan?.monthlyInstallment ?? 0),
                          dueDateString: nextInstallment != null
                              ? 'Due ${nextInstallment.dueDate.day} ${_monthName(nextInstallment.dueDate.month)}'
                              : 'Belum ada tagihan aktif',
                          progress: progress,
                          repaidMonths: repaidCount,
                          totalMonths: totalTenor,
                          activeCount: activeLoans.length,
                          onApply: () => context.push(AppRoutes.applyLoan),
                          onRepayment: () => context.push(AppRoutes.payments),
                        ),
                        const SizedBox(height: 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _MiniStat(
                                  title: 'AI Trust Score',
                                  icon: Icons.psychology_outlined,
                                  value: '${profile.aiTrustScore}',
                                  suffix: '/850',
                                  footer: StatusChip.navy(
                                    profile.aiTrustScore >= 740 ? 'Excellent' : 'Good',
                                    dot: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _MiniStat(
                                  title: 'Active Tenor',
                                  icon: Icons.calendar_month_outlined,
                                  value: primaryLoan != null ? '$totalTenor Mo' : '0 Mo',
                                  footer: primaryLoan != null
                                      ? const Text('Fixed 2.0% Flat', style: AppText.bodySm)
                                      : const Text('No Active Loan', style: AppText.bodySm),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        AppCard(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        IconBadge(
                                          Icons.task_alt,
                                          background: AppColors.navy,
                                          foreground: Colors.white,
                                          size: 30,
                                        ),
                                        SizedBox(width: 8),
                                        Text('Loan Status', style: AppText.bodySm),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text('${activeLoans.length} of ${loans.length}', style: AppText.h2),
                                    Text(
                                      loans.isEmpty
                                          ? 'Belum ada pinjaman'
                                          : (activeLoans.isNotEmpty
                                              ? '${activeLoans.length} Loan Active'
                                              : '${pendingLoans.length} Pending Funding'),
                                      style: AppText.bodySm,
                                    ),
                                  ],
                                ),
                              ),
                              AppButton(
                                label: 'See Detail',
                                variant: AppButtonVariant.dark,
                                expand: false,
                                height: 34,
                                fontSize: 12,
                                onPressed: () => context.push(AppRoutes.myLoans),
                              ),
                            ],
                          ),
                        ),
                        if (loans.isNotEmpty) ...[
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              const Expanded(child: Text('Recent Activity', style: AppText.h2)),
                              AppLink(
                                'See All',
                                trailingIcon: Icons.chevron_right,
                                style: AppText.link.copyWith(color: AppColors.navy),
                                onTap: () => context.push(AppRoutes.myLoans),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final loan in loans.take(3)) ...[
                            _RecentLoanCard(
                              loan: loan,
                              onTap: () => context.push(AppRoutes.myLoans),
                            ),
                            const SizedBox(height: 12),
                          ],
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

  static String _monthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }
}

class _LoanBalanceCard extends StatelessWidget {
  const _LoanBalanceCard({
    required this.balance,
    required this.installmentAmount,
    required this.dueDateString,
    required this.progress,
    required this.repaidMonths,
    required this.totalMonths,
    required this.activeCount,
    required this.onApply,
    required this.onRepayment,
  });

  final int balance;
  final int installmentAmount;
  final String dueDateString;
  final double progress;
  final int repaidMonths;
  final int totalMonths;
  final int activeCount;
  final VoidCallback onApply;
  final VoidCallback onRepayment;

  @override
  Widget build(BuildContext context) {
    final progressPct = (progress * 100).toStringAsFixed(1);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(Icons.account_balance_wallet_outlined, size: 36),
              const SizedBox(width: 10),
              const Expanded(child: Text('ACTIVE LOAN BALANCE', style: AppText.label)),
              StatusChip.navy('$activeCount Active'),
            ],
          ),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              text: 'Rp ',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.primary),
              children: [
                TextSpan(
                  text: formatRupiah(balance, withSymbol: false),
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: AppColors.navy),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(dueDateString, style: AppText.bodySm)),
              Text(
                formatRupiah(installmentAmount),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Repayment Progress',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.text),
                ),
              ),
              Text(
                '$progressPct% ($repaidMonths/$totalMonths mo)',
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.text),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: progress, color: AppColors.navy, height: 10),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Apply Loan',
                  icon: Icons.add_circle_outline,
                  height: 48,
                  onPressed: onApply,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: 'Repayment',
                  icon: Icons.receipt_long_outlined,
                  variant: AppButtonVariant.soft,
                  height: 48,
                  onPressed: onRepayment,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.title,
    required this.icon,
    required this.value,
    required this.footer,
    this.suffix,
  });

  final String title;
  final IconData icon;
  final String value;
  final String? suffix;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: AppText.bodySm.copyWith(color: AppColors.text))),
              IconBadge(icon, background: AppColors.navy, foreground: Colors.white, size: 30),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text: value,
              style: AppText.h2,
              children: [
                if (suffix != null) TextSpan(text: ' $suffix', style: AppText.bodySm),
              ],
            ),
          ),
          const SizedBox(height: 6),
          footer,
        ],
      ),
    );
  }
}

class _RecentLoanCard extends StatelessWidget {
  const _RecentLoanCard({
    required this.loan,
    required this.onTap,
  });

  final Loan loan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            children: [
              IconBadge(
                loan.purpose.toLowerCase().contains('hardware') || loan.purpose.toLowerCase().contains('laptop')
                    ? Icons.laptop_mac
                    : Icons.school_outlined,
                background: AppColors.navy,
                foreground: Colors.white,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.purpose,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.h3,
                    ),
                    Text('${loan.loanCode} • ${loan.tenorMonths} Months', style: AppText.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusChip(
                loan.status.toUpperCase(),
                background: loan.isActive ? AppColors.surfaceHigh : (loan.isPaid ? AppColors.successBg : AppColors.surfaceMid),
                foreground: loan.isActive ? AppColors.successText : (loan.isPaid ? AppColors.success : AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(
            items: [
              InfoItem('Principal', formatRupiah(loan.amount), valueSize: 15),
              InfoItem('Installment', '${formatRupiah(loan.monthlyInstallment)} /mo', valueSize: 15),
            ],
          ),
        ],
      ),
    );
  }
}
