import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/routes/app_router.dart';

class _Milestone {
  const _Milestone(
    this.title,
    this.subtitle, {
    this.done = true,
    this.status = 'Verified',
  });

  final String title;
  final String subtitle;
  final bool done;
  final String status;
}

/// "Menunggu Verifikasi Admin", dipakai borrower dan investor.
class WaitingVerificationScreen extends StatelessWidget {
  const WaitingVerificationScreen({super.key, required this.isInvestor});

  final bool isInvestor;

  Future<void> _checkStatus(BuildContext context) async {
    try {
      final profile = await AuthService.instance.refreshApprovalStatus();
      if (!context.mounted) return;
      if (profile == null) {
        showInfo(
          context,
          'Your account profile was not found. Please sign in again.',
        );
        return;
      }
      if (profile.isVerified) {
        context.go(
          profile.role == AuthRole.investor.value
              ? AppRoutes.investorDashboard
              : AppRoutes.borrowerDashboard,
        );
      } else {
        showInfo(
          context,
          'Your documents are still waiting for admin approval.',
        );
      }
    } on AuthException catch (error) {
      if (context.mounted) showInfo(context, error.message);
    } on PostgrestException catch (error) {
      if (context.mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (context.mounted) showInfo(context, error.message);
    }
  }

  List<_Milestone> get _milestones => isInvestor
      ? const [
          _Milestone(
            'Identity & Tax ID (NPWP)',
            'Aditya Pratama Putra • Individual Investor',
          ),
          _Milestone(
            'AML & Regulatory Screening',
            'OJK & PPATK clearing verified',
          ),
          _Milestone(
            'BNI Custodian Escrow Setup',
            'Estimated wait: ~2–5 mins',
            done: false,
            status: 'Reviewing',
          ),
        ]
      : const [
          _Milestone(
            'Academic Enrollment & PDDikti',
            'Aditya Pratama Putra • Teknik Informatika',
          ),
          _Milestone(
            'Transcript & IPK Validation',
            'IPK 3.78 • 21 SKS verified',
          ),
          _Milestone(
            'Identity & Household Screening',
            'Estimated wait: ~2–5 mins',
            done: false,
            status: 'Under Review',
          ),
        ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const StepProgress(
              label: 'Step 3 of 3: Verification in Progress',
              trailing: '90%',
              value: 0.9,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                      child: Column(
                        children: [
                          const _HeroBadge(),
                          const SizedBox(height: 16),
                          const Text(
                            'Verification in Progress',
                            style: AppText.h2,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Our automated academic verification engine and campus partner '
                            'are reviewing your credentials.',
                            textAlign: TextAlign.center,
                            style: AppText.body,
                          ),
                          const SizedBox(height: 14),
                          StatusChip.neutral(
                            'Application ID: SOD-2025-${isInvestor ? '0843' : '0842'}',
                            icon: Icons.history,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const SectionLabel(
                      'Verification Milestones',
                      trailing: LiveDot('Live sync'),
                    ),
                    const SizedBox(height: 10),
                    AppCard(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        children: [
                          for (final m in _milestones) ...[
                            _MilestoneTile(m),
                            if (m != _milestones.last)
                              const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTile(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const IconBadge(
                            Icons.notifications_active_outlined,
                            background: AppColors.primaryContainer,
                            foreground: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'No need to stay on this screen',
                                  style: AppText.h3,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "We'll send an instant email notification to "
                                  '${isInvestor ? 'aditya.pratama@gmail.com' : 'aditya.pratama@unud.ac.id'} '
                                  'once verification is complete.',
                                  style: AppText.bodySm,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const InitialsAvatar('AP'),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isInvestor
                                      ? 'Accredited Individual Investor'
                                      : 'Udayana University',
                                  style: AppText.h3,
                                ),
                                Text(
                                  isInvestor
                                      ? 'Tier 1 Institutional Lending Pool'
                                      : 'NIM: 13521094',
                                  style: AppText.bodySm,
                                ),
                              ],
                            ),
                          ),
                          IconBadge(
                            isInvestor
                                ? Icons.account_balance_outlined
                                : Icons.school_outlined,
                            size: 36,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: AppButton(
                label: 'Check Status Now',
                icon: Icons.refresh,
                onPressed: () => _checkStatus(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: const BoxDecoration(
        color: AppColors.surfaceMid,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: SizedBox(
        width: 76,
        height: 76,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            const IconBadge(
              Icons.verified_user,
              background: AppColors.navy,
              foreground: Colors.white,
              size: 76,
              iconSize: 34,
            ),
            Positioned(
              right: -4,
              bottom: -2,
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: const IconBadge(
                  Icons.hourglass_bottom,
                  background: AppColors.primary,
                  foreground: Colors.white,
                  size: 28,
                  iconSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile(this.m);

  final _Milestone m;

  @override
  Widget build(BuildContext context) {
    return AppTile(
      color: m.done ? AppColors.surfaceLow : AppColors.surfaceHigh,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          m.done
              ? const IconBadge(
                  Icons.check,
                  background: AppColors.successDark,
                  foreground: AppColors.mint,
                  size: 36,
                  radius: 10,
                )
              : const IconBadge(
                  Icons.sync,
                  background: AppColors.primaryContainer,
                  foreground: AppColors.primary,
                  size: 36,
                  radius: 10,
                ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.title, style: AppText.h3.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (!m.done) ...[
                      const Icon(
                        Icons.schedule,
                        size: 13,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Expanded(child: Text(m.subtitle, style: AppText.bodySm)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          m.done ? StatusChip.success(m.status) : StatusChip.pending(m.status),
        ],
      ),
    );
  }
}
