import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/loan.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  final _service = BorrowerService.instance;
  int _filterIndex = 0;

  @override
  void initState() {
    super.initState();
    _service.getLoans();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final allLoans = _service.currentLoans;
        final pendingLoans = allLoans.where((l) => l.isPending).toList();
        final activeLoans = allLoans.where((l) => l.isActive).toList();
        final paidLoans = allLoans.where((l) => l.isPaid).toList();

        final filterLabels = [
          'All (${allLoans.length})',
          'Pending Funding (${pendingLoans.length})',
          'Active (${activeLoans.length})',
          'Paid (${paidLoans.length})',
        ];

        List<Loan> displayedLoans;
        switch (_filterIndex) {
          case 1:
            displayedLoans = pendingLoans;
            break;
          case 2:
            displayedLoans = activeLoans;
            break;
          case 3:
            displayedLoans = paidLoans;
            break;
          default:
            displayedLoans = allLoans;
        }

        return Scaffold(
          bottomNavigationBar: const AppBottomNav.borrower(current: 0),
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                const PortalHeader(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () => _service.getLoans(),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                      children: [
                        const Row(
                          children: [
                            Expanded(child: Text('My Loans & Status', style: AppText.h1)),
                            IconBadge(Icons.account_balance, background: AppColors.navy, foreground: Colors.white),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Track active student disbursements, and monthly installment deadlines',
                          style: AppText.bodySm,
                        ),
                        const SizedBox(height: 14),
                        FilterPills(
                          options: filterLabels,
                          selected: _filterIndex,
                          onChanged: (i) => setState(() => _filterIndex = i),
                        ),
                        const SizedBox(height: 16),
                        if (displayedLoans.isEmpty)
                          AppCard(
                            padding: const EdgeInsets.all(28),
                            child: Center(
                              child: Column(
                                children: [
                                  const Icon(Icons.inbox_outlined, size: 48, color: AppColors.textMuted),
                                  const SizedBox(height: 12),
                                  const Text('Tidak ada pinjaman dalam kategori ini.', style: AppText.bodySm),
                                  const SizedBox(height: 16),
                                  AppButton(
                                    label: 'Ajukan Pinjaman Baru',
                                    height: 42,
                                    onPressed: () => context.push(AppRoutes.applyLoan),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          for (int idx = 0; idx < displayedLoans.length; idx++) ...[
                            _buildDynamicLoanCard(context, displayedLoans[idx], idx + 1),
                            const SizedBox(height: 14),
                          ],
                        const SizedBox(height: 16),
                        const AppCard(
                          gradient: AppColors.darkCardGradient,
                          child: Row(
                            children: [
                              IconBadge(Icons.shield_outlined, background: Color(0x26FFFFFF), foreground: Colors.white),
                              SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '100% Protected by OJK',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                                    ),
                                    Text(
                                      'Disbursements execution by OJK regulated escrow',
                                      style: TextStyle(fontSize: 12, color: AppColors.textOnDark),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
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

  Widget _buildDynamicLoanCard(BuildContext context, Loan loan, int index) {
    final statusChip = loan.isActive
        ? const StatusChip.success('ACTIVE')
        : (loan.isPaid
            ? const StatusChip(
                'PAID OFF',
                background: AppColors.successBg,
                foreground: AppColors.success,
              )
            : const StatusChip.pending('PENDING'));

    final tagIcon = loan.purpose.toLowerCase().contains('hardware') || loan.purpose.toLowerCase().contains('laptop')
        ? Icons.laptop_mac
        : (loan.purpose.toLowerCase().contains('thesis')
            ? Icons.school_outlined
            : Icons.receipt_long);

    final isHardwareOrStudy = loan.purpose;

    final infoItems = <InfoItem>[
      InfoItem(
        loan.isActive ? 'FUNDED AMOUNT' : 'AMOUNT NEEDED',
        formatRupiah(loan.amount),
        valueSize: 15,
      ),
      InfoItem('TENOR', '${loan.tenorMonths} Months', valueSize: 15),
      InfoItem('INSTALLMENT/MO', formatRupiah(loan.monthlyInstallment), valueSize: 15),
      if (loan.isActive)
        InfoItem(
          'REPAID TO DATE',
          '${loan.repaidInstallments} of ${loan.tenorMonths} Mo',
          valueSize: 15,
          valueColor: AppColors.successText,
        )
      else
        InfoItem('PURPOSE', loan.purpose, valueSize: 15),
    ];

    Widget actionButton;
    if (loan.isActive) {
      actionButton = AppButton(
        label: 'Pay Installment (${formatRupiah(loan.monthlyInstallment)})',
        icon: Icons.payments_outlined,
        onPressed: () => context.push(AppRoutes.paymentDetail),
      );
    } else if (loan.isPaid) {
      actionButton = const AppButton(
        label: 'Loan Fully Repaid',
        variant: AppButtonVariant.soft,
        icon: Icons.check_circle,
        onPressed: null,
      );
    } else {
      actionButton = AppButton(
        label: 'View Application Status',
        trailingIcon: Icons.arrow_forward,
        onPressed: () => context.push(AppRoutes.scoreDetail),
      );
    }

    return _LoanCard(
      initials: 'B$index',
      name: loan.borrowerName,
      subtitle: '${loan.major} • ${loan.loanCode}',
      status: statusChip,
      tagIcon: tagIcon,
      tag: isHardwareOrStudy,
      items: infoItems,
      scoreLabel: 'FICO / AI Risk Score',
      score: '${loan.aiScore}',
      scoreColor: loan.aiScore >= 740 ? AppColors.successText : const Color(0xFFC2410C),
      scoreChip: StatusChip(
        loan.aiScore >= 740 ? 'APPROVED' : 'CONSIDERED',
        background: loan.aiScore >= 740 ? AppColors.successBg : AppColors.surfaceHigh,
        foreground: loan.aiScore >= 740 ? AppColors.successText : AppColors.warning,
        fontSize: 10,
      ),
      progress: loan.progress > 0 ? loan.progress : 0.85,
      progressColor: loan.isPaid ? AppColors.success : (loan.isActive ? AppColors.primary : AppColors.warning),
      button: actionButton,
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({
    required this.initials,
    required this.name,
    required this.subtitle,
    required this.status,
    required this.tagIcon,
    required this.tag,
    required this.items,
    required this.scoreLabel,
    required this.score,
    required this.scoreColor,
    required this.scoreChip,
    required this.progress,
    required this.progressColor,
    required this.button,
  });

  final String initials;
  final String name;
  final String subtitle;
  final Widget status;
  final IconData tagIcon;
  final String tag;
  final List<InfoItem> items;
  final String scoreLabel;
  final String score;
  final Color scoreColor;
  final Widget scoreChip;
  final double progress;
  final Color progressColor;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              InitialsAvatar(initials),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: AppText.h3),
                    const SizedBox(height: 2),
                    Text(subtitle, style: AppText.caption),
                  ],
                ),
              ),
              status,
            ],
          ),
          const SizedBox(height: 12),
          AppTile(
            color: AppColors.surfaceMid,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Icon(tagIcon, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(tag, style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary))),
              ],
            ),
          ),
          const SizedBox(height: 14),
          InfoGrid(items: items),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scoreLabel, style: AppText.label),
                    const SizedBox(height: 2),
                    Text(
                      score,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: scoreColor),
                    ),
                  ],
                ),
              ),
              scoreChip,
            ],
          ),
          const SizedBox(height: 10),
          ProgressLine(value: progress, color: progressColor),
          const SizedBox(height: 14),
          button,
        ],
      ),
    );
  }
}
