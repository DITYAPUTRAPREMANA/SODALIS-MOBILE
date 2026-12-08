import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFC), Color(0xFFF1F7FE), Color(0xFFE8F1FD)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
                    children: [
                      const _Brand(),
                      const SizedBox(height: 12),
                      const _Illustration(),
                      const SizedBox(height: 20),
                      Text.rich(
                        const TextSpan(
                          text: 'Empowering Your Academic\nJourney ',
                          children: [
                            TextSpan(
                              text: 'Through Community\nTrust',
                              style: TextStyle(color: Color(0xFF1E63D6)),
                            ),
                            TextSpan(text: '.'),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: AppText.h1.copyWith(color: AppColors.brand, fontSize: 25),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Student loan ecosystem tailored for university students, '
                        'powered by AI-driven credit scoring.',
                        textAlign: TextAlign.center,
                        style: AppText.bodySm,
                      ),
                      const SizedBox(height: 18),
                      const Row(
                        children: [
                          Expanded(child: _Stat(Icons.school, '500+', 'Users')),
                          SizedBox(width: 10),
                          Expanded(child: _Stat(Icons.local_atm, 'Rp 4,8M', 'Funded')),
                          SizedBox(width: 10),
                          Expanded(child: _Stat(Icons.autorenew, '98.2%', 'Return')),
                        ],
                      ),
                      const SizedBox(height: 36),
                      AppButton(
                        label: 'Start Academic Journey',
                        variant: AppButtonVariant.gradient,
                        trailingIcon: Icons.arrow_forward,
                        onPressed: () => context.push(AppRoutes.register),
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        label: 'Already Have an Account? Sign In',
                        variant: AppButtonVariant.outline,
                        onPressed: () => context.push(AppRoutes.login),
                      ),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: kCardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(AppAssets.logoTile, width: 40, height: 40),
          ),
        ),
        const SizedBox(width: 10),
        const Text.rich(
          TextSpan(
            text: 'Sodalis',
            children: [
              TextSpan(text: '.', style: TextStyle(color: AppColors.brightBlue)),
            ],
          ),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.brand,
          ),
        ),
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.45,
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: w * 0.12,
                child: Image.asset(AppAssets.splashEllipse, fit: BoxFit.contain),
              ),
              Positioned(
                right: w * 0.04,
                top: w * 0.12,
                width: w * 0.62,
                child: Image.asset(AppAssets.splashBrowser),
              ),
              Positioned(
                left: w * 0.04,
                bottom: 0,
                width: w * 0.40,
                child: Image.asset(AppAssets.splashPhone),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: const Color(0xFFDBEAFE)),
                    boxShadow: kCardShadow,
                  ),
                  child: const LiveDot(
                    'AI Scoring: 94/100',
                    color: AppColors.brightBlue,
                    textColor: AppColors.brand,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label);

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      border: Border.all(color: const Color(0xFFDBEAFE)),
      child: Column(
        children: [
          IconBadge(icon, background: AppColors.navy, foreground: Colors.white, size: 34),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.brand,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppText.caption),
        ],
      ),
    );
  }
}
