import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  bool _investorSelected = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AuthTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    const _RoleStepper(),
                    const SizedBox(height: 22),
                    const Text(
                      'What Do You Want To Register As?',
                      textAlign: TextAlign.center,
                      style: AppText.h2,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Select your role to personalize your Sodalis financial experience',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 22),
                    _RoleCard(
                      selected: !_investorSelected,
                      icon: Icons.school_outlined,
                      iconBackground: AppColors.primaryContainer,
                      iconColor: AppColors.primary,
                      title: 'Borrower (Student)',
                      chip: const StatusChip.success('Popular'),
                      description:
                          'Unlock your academic potential. Get access to fair, AI-calculated '
                          'loans based on your achievements and dedication.',
                      button: AppButton(
                        label: 'Continue as Borrower',
                        trailingIcon: Icons.arrow_forward,
                        height: 48,
                        variant: _investorSelected ? AppButtonVariant.soft : AppButtonVariant.primary,
                        onPressed: () => context.push(AppRoutes.registerBorrower),
                      ),
                      onTap: () => setState(() => _investorSelected = false),
                    ),
                    const SizedBox(height: 16),
                    _RoleCard(
                      selected: _investorSelected,
                      icon: Icons.shield_outlined,
                      iconBackground: const Color(0xFFE5E9F0),
                      iconColor: AppColors.navy,
                      title: 'Investor / Issuer',
                      chip: const StatusChip.info('Yield'),
                      description: 'Invest for the future of students.',
                      button: AppButton(
                        label: 'Continue as Investor',
                        trailingIcon: Icons.arrow_forward,
                        height: 48,
                        variant: _investorSelected ? AppButtonVariant.primary : AppButtonVariant.soft,
                        onPressed: () => context.push(AppRoutes.registerInvestor),
                      ),
                      onTap: () => setState(() => _investorSelected = true),
                    ),
                    const SizedBox(height: 24),
                    AppLinkRow(
                      text: 'Already have an account? ',
                      linkText: 'Sign In',
                      onTap: () => context.go(AppRoutes.login),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleStepper extends StatelessWidget {
  const _RoleStepper();

  @override
  Widget build(BuildContext context) {
    Widget step(String n, String label, bool active) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: active ? AppColors.navy : AppColors.surfaceHigh,
                shape: BoxShape.circle,
              ),
              child: Text(
                n,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : AppColors.textSubtle,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppColors.navy : AppColors.textSubtle,
              ),
            ),
          ],
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceMid,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          step('1', 'Choose Role', true),
          Container(
            width: 28,
            height: 1.5,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            color: AppColors.outline,
          ),
          step('2', 'Personal Data', false),
        ],
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.selected,
    required this.icon,
    required this.iconBackground,
    required this.iconColor,
    required this.title,
    required this.chip,
    required this.description,
    required this.button,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final Color iconBackground;
  final Color iconColor;
  final String title;
  final Widget chip;
  final String description;
  final Widget button;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: selected ? 1 : 0.85,
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        color: selected ? Colors.white : const Color(0xFFFBFBFF),
        border: Border.all(color: selected ? Colors.transparent : AppColors.divider),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(icon, background: iconBackground, foreground: iconColor, size: 56, radius: 14),
                const Spacer(),
                selected
                    ? const Icon(Icons.check_circle, color: AppColors.primary, size: 24)
                    : Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceHigh,
                          shape: BoxShape.circle,
                        ),
                      ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title, style: AppText.h3.copyWith(fontSize: 18)),
                chip,
              ],
            ),
            const SizedBox(height: 6),
            Text(description, style: AppText.body),
            const SizedBox(height: 16),
            button,
          ],
        ),
      ),
    );
  }
}
