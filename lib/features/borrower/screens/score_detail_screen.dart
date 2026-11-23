import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/ai_scoring.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class ScoreDetailScreen extends StatefulWidget {
  const ScoreDetailScreen({super.key});

  @override
  State<ScoreDetailScreen> createState() => _ScoreDetailScreenState();
}

class _ScoreDetailScreenState extends State<ScoreDetailScreen> {
  bool _isLoading = false;

  Future<void> _submitApplication(
    AiScoringInput input,
    AiScoringResult result,
  ) async {
    setState(() => _isLoading = true);
    try {
      final loan = await BorrowerService.instance.applyLoan(
        input: input,
        scoreResult: result,
      );

      if (!mounted) return;
      showInfo(
        context,
        'Pengajuan pinjaman ${loan.loanCode} berhasil disimpan ke Supabase!',
      );
      context.go(AppRoutes.borrowerDashboard);
    } catch (e) {
      if (!mounted) return;
      showInfo(context, 'Gagal menyimpan pengajuan: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final input =
        BorrowerService.instance.draftInput ??
        const AiScoringInput(
          amount: 5000000,
          tenor: 6,
          purpose: 'Tuition Fee / UKT Semester',
          major: 'Computer Science',
          homeOwnership: 'Family Owned',
          parentJob: 'Private Corporate Employee',
          residenceType: 'Permanent Residence (Rumah Sendiri)',
          previousLoan: false,
          workingStudent: true,
          paymentHistoryMonths: 12,
          parentalIncome: 7500000,
          sks: 21,
          attendance: 96.0,
          gpa: 3.78,
          dependents: 2,
        );

    final result =
        BorrowerService.instance.draftScoreResult ??
        BorrowerService.instance.calculateScore(input);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const PortalHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  _ScoreCard(input: input, result: result),
                  const SizedBox(height: 16),
                  _LoanTermsCard(input: input),
                  const SizedBox(height: 16),
                  _CreditFactorsCard(input: input),
                  const SizedBox(height: 16),
                  const _OnboardingStepsCard(),
                  const SizedBox(height: 20),
                  AppButton(
                    label: _isLoading
                        ? 'Submitting to Supabase...'
                        : 'Accept & Submit Loan Application',
                    trailingIcon: _isLoading ? null : Icons.arrow_forward,
                    height: 54,
                    onPressed: _isLoading
                        ? null
                        : () => _submitApplication(input, result),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.input, required this.result});

  final AiScoringInput input;
  final AiScoringResult result;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      child: Column(
        children: [
          const StatusChip(
            'Pre-Approved for Financing',
            background: Color(0x3310B981),
            foreground: AppColors.mint,
            icon: Icons.check_circle,
          ),
          const SizedBox(height: 18),
          ScoreRing(
            value: result.score / result.maxScore,
            size: 160,
            strokeWidth: 14,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${result.score}',
                  style: const TextStyle(
                    fontSize: 44,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  result.tier,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.mint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text.rich(
            TextSpan(
              text: 'Based on verified academic standing ',
              children: [
                TextSpan(
                  text:
                      '(IPK ${input.gpa.toStringAsFixed(2)}, ${input.sks} SKS)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const TextSpan(
                  text:
                      ' and automated household underwriting, your loan application has officially qualified.',
                ),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppText.body.copyWith(color: AppColors.textOnDark),
          ),
          const SizedBox(height: 16),
          AppTile(
            color: const Color(0x14FFFFFF),
            child: Row(
              children: [
                const Icon(
                  Icons.workspace_premium_outlined,
                  color: Colors.white,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Max Pre-Approved Limit',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textOnDark,
                        ),
                      ),
                      Text(
                        formatRupiah(result.recommendedMaxAmount),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const StatusChip(
                  '+50% Higher',
                  background: AppColors.successDark,
                  foreground: AppColors.mint,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoanTermsCard extends StatelessWidget {
  const _LoanTermsCard({required this.input});

  final AiScoringInput input;

  @override
  Widget build(BuildContext context) {
    const monthlyRate = 0.02;
    final interest = (input.amount * monthlyRate * input.tenor).round();
    final total = input.amount + interest;
    final installment = input.tenor == 0 ? 0 : (total / input.tenor).round();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              IconBadge(
                Icons.account_balance_wallet_outlined,
                size: 36,
                radius: 10,
              ),
              SizedBox(width: 10),
              Expanded(child: Text('Approved Loan Terms', style: AppText.h3)),
              StatusChip.info('Standard Tier'),
            ],
          ),
          const SizedBox(height: 16),
          InfoGrid(
            separate: true,
            items: [
              InfoItem(
                'Approved Principal',
                formatRupiah(input.amount),
                valueSize: 19,
              ),
              InfoItem(
                'Financing Tenor',
                '${input.tenor} Months',
                valueSize: 19,
              ),
              const InfoItem(
                'Interest Rate',
                '2.0% / month (flat)',
                valueSize: 14,
              ),
              InfoItem('Total Repayment', formatRupiah(total), valueSize: 14),
            ],
          ),
          const SizedBox(height: 12),
          AppTile(
            color: AppColors.surfaceMid,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('MONTHLY INSTALLMENT', style: AppText.label),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          text: formatRupiah(installment),
                          children: const [
                            TextSpan(
                              text: ' /mo',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        style: AppText.h2.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                const IconBadge(
                  Icons.event_note_outlined,
                  background: AppColors.primaryContainer,
                  foreground: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          AppTile(
            color: const Color(0xFFEFF4FF),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.bolt, color: AppColors.primary, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text.rich(
                    const TextSpan(
                      text: 'Instant disbursement to your verified ',
                      children: [
                        TextSpan(
                          text: 'BNI Account (•••• 8291)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(
                          text:
                              ' within 15 minutes of electronic document signoff.',
                        ),
                      ],
                    ),
                    style: AppText.bodySm.copyWith(color: AppColors.navy),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Factor {
  const _Factor(
    this.title,
    this.weight,
    this.points,
    this.value,
    this.detail,
    this.chip,
  );

  final String title;
  final String weight;
  final String points;
  final double value;
  final String detail;
  final String chip;
}

class _CreditFactorsCard extends StatelessWidget {
  const _CreditFactorsCard({required this.input});

  final AiScoringInput input;

  @override
  Widget build(BuildContext context) {
    final factors = [
      _Factor(
        'Academic Merit',
        '(Weight 40%)',
        '+38 / 40 pts',
        0.95,
        'IPK ${input.gpa.toStringAsFixed(2)} • ${input.attendance.toStringAsFixed(0)}% Class Attendance • ${input.sks} SKS',
        'High Honor',
      ),
      _Factor(
        'Household Stability',
        '(Weight 30%)',
        '+26 / 30 pts',
        0.87,
        'Rp ${(input.parentalIncome / 1000000).toStringAsFixed(1)} jt/mo income • ${input.residenceType.split('(').first.trim()}',
        'Verified',
      ),
      _Factor(
        'Repayment History',
        '(Weight 30%)',
        '+24 / 30 pts',
        0.80,
        'Clean ${input.paymentHistoryMonths} months record • Zero defaults',
        'Low Risk',
      ),
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(Icons.analytics_outlined, size: 36, radius: 10),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('AI Credit Factor Weights', style: AppText.h3),
              ),
              StatusChip.navy('FICO 745+ Compatible', fontSize: 10),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < factors.length; i++) ...[
            if (i > 0) const Divider(height: 22, color: AppColors.divider),
            _FactorRow(factor: factors[i]),
          ],
        ],
      ),
    );
  }
}

class _FactorRow extends StatelessWidget {
  const _FactorRow({required this.factor});

  final _Factor factor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    factor.title,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  Text(factor.weight, style: AppText.caption),
                ],
              ),
            ),
            Text(
              factor.points,
              style: AppText.caption.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.successText,
              ),
            ),
            const SizedBox(width: 6),
            StatusChip.success(factor.chip, fontSize: 10),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: factor.value,
          backgroundColor: AppColors.surfaceHigh,
          color: AppColors.success,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
        ),
        const SizedBox(height: 6),
        Text(factor.detail, style: AppText.caption),
      ],
    );
  }
}

class _OnboardingStepsCard extends StatelessWidget {
  const _OnboardingStepsCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      padding: EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(
                Icons.assignment_turned_in_outlined,
                size: 36,
                radius: 10,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text('Remaining Verification Steps', style: AppText.h3),
              ),
            ],
          ),
          SizedBox(height: 14),
          _StepTile(
            number: '1',
            title: 'Electronic Agreement Signoff',
            subtitle: 'PrivyID digital signature via SMS OTP token',
            status: StatusChip.success('READY', fontSize: 10),
          ),
          SizedBox(height: 10),
          _StepTile(
            number: '2',
            title: 'Disbursement Escrow',
            subtitle: 'Direct transfer to Universitas Udayana / Student VA',
            status: StatusChip.pending('QUEUED', fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  final String number;
  final String title;
  final String subtitle;
  final Widget status;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      child: Row(
        children: [
          InitialsAvatar(
            number,
            size: 28,
            background: AppColors.surfaceHigh,
            foreground: AppColors.navy,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppText.body.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(subtitle, style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          status,
        ],
      ),
    );
  }
}
