import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

/// Animasi "Preparing Your Account", lalu otomatis masuk dashboard.
class PreparingAccountScreen extends StatefulWidget {
  const PreparingAccountScreen({super.key, required this.isInvestor});

  final bool isInvestor;

  @override
  State<PreparingAccountScreen> createState() => _PreparingAccountScreenState();
}

class _PreparingAccountScreenState extends State<PreparingAccountScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        context.go(
          widget.isInvestor ? AppRoutes.investorDashboard : AppRoutes.borrowerDashboard,
        );
      }
    })
    ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<(String, String)> get _steps => widget.isInvestor
      ? const [
          ('Verifying Identity', 'e-KTP authenticated'),
          ('Creating Secure Profile & Database Record', 'User account & cryptographic session established'),
          ('Setting Up Investor Portal & Preferences', 'Finalizing investor dashboard access...'),
        ]
      : const [
          ('Verifying Student Credentials & Identity', 'e-KTP & Campus NIM authenticated'),
          ('Creating Secure Profile & Database Record', 'User account & cryptographic session established'),
          ('Setting Up Student Portal & Preferences', 'Finalizing academic dashboard access...'),
        ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final progress = _controller.value;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
              child: Column(
                children: [
                  ScoreRing(
                    value: progress,
                    size: 190,
                    strokeWidth: 12,
                    color: AppColors.navy,
                    track: AppColors.surfaceHigh,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: kCardShadow,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconBadge(
                                widget.isInvestor ? Icons.account_balance : Icons.school,
                                background: const Color(0xFFE5E9F0),
                                size: 44,
                                radius: 12,
                              ),
                              const Positioned(
                                right: -6,
                                bottom: -4,
                                child: IconBadge(
                                  Icons.verified_user,
                                  background: AppColors.success,
                                  foreground: Colors.white,
                                  size: 20,
                                  iconSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text.rich(
                            TextSpan(
                              text: '${(progress * 100).round()}',
                              children: const [
                                TextSpan(text: ' %', style: TextStyle(fontSize: 14, color: AppColors.textMuted)),
                              ],
                            ),
                            style: const TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Text('Preparing Your Account', style: AppText.h2),
                  const SizedBox(height: 6),
                  Text(
                    widget.isInvestor
                        ? 'Setting up your investor profile and secure escrow...'
                        : 'Setting up your personalized student credit profile and secure escrow...',
                    textAlign: TextAlign.center,
                    style: AppText.body,
                  ),
                  const SizedBox(height: 22),
                  AppCard(
                    child: Column(
                      children: [
                        const SectionLabel(
                          'Initialization Log',
                          trailing: StatusChip.info('Step 3 of 3'),
                        ),
                        for (var i = 0; i < _steps.length; i++) ...[
                          const SizedBox(height: 14),
                          _LogRow(
                            title: _steps[i].$1,
                            subtitle: _steps[i].$2,
                            done: progress >= (i + 1) / _steps.length,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppTile(
                    color: AppColors.surfaceHigh,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const IconBadge(
                          Icons.lightbulb,
                          background: AppColors.navy,
                          foreground: Colors.white,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Expanded(child: Text('DID YOU KNOW?', style: AppText.label)),
                                  Icon(Icons.trending_up, size: 15, color: AppColors.navy),
                                  SizedBox(width: 4),
                                  Text(
                                    'Score Perk',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text.rich(
                                const TextSpan(
                                  text: 'Maintaining on-time payments boosts your credit score by up to ',
                                  children: [
                                    TextSpan(
                                      text: '+15 points per semester',
                                      style: TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                    TextSpan(
                                      text: ', unlocking lower interest rates for your next UKT tuition cycle.',
                                    ),
                                  ],
                                ),
                                style: AppText.bodySm.copyWith(color: AppColors.navy),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LogRow extends StatelessWidget {
  const _LogRow({required this.title, required this.subtitle, required this.done});

  final String title;
  final String subtitle;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        done
            ? const IconBadge(
                Icons.check,
                background: AppColors.successDark,
                foreground: AppColors.mint,
                size: 28,
              )
            : Container(
                width: 28,
                height: 28,
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: AppColors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
              ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.h3.copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppText.bodySm.copyWith(color: done ? null : AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
