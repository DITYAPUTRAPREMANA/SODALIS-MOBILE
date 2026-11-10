import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/theme/app_colors.dart';
import 'package:myapp/core/theme/app_text_styles.dart';
import 'package:myapp/core/utils/app_assets.dart';
import 'package:myapp/core/widgets/app_feedback.dart';
import 'package:myapp/core/widgets/app_status.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/routes/app_router.dart';

/// Header di halaman dashboard: logo, badge BORROWER/INVESTOR, lonceng, foto.
class PortalHeader extends StatelessWidget {
  const PortalHeader({super.key, this.isInvestor = false});

  final bool isInvestor;

  Future<void> _signOut(BuildContext context) async {
    try {
      await AuthService.instance.signOut();
      if (context.mounted) context.go(AppRoutes.login);
    } on AuthException catch (error) {
      if (context.mounted) showInfo(context, error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 14, 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(AppAssets.logoTile, width: 36, height: 36),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const Text(
                    'Sodalis.',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.brand,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isInvestor ? 'INVESTOR' : 'BORROWER',
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                isInvestor ? 'Investor Portal' : 'Borrower Portal',
                style: AppText.caption,
              ),
            ],
          ),
          const Spacer(),
          PopupMenuButton<String>(
            tooltip: 'Account options',
            onSelected: (_) => _signOut(context),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'signOut', child: Text('Sign out')),
            ],
            child: Image.asset(AppAssets.headerActions, width: 78, height: 36),
          ),
        ],
      ),
    );
  }
}

/// Header di halaman registrasi/verifikasi: tombol kembali + logo.
class AuthTopBar extends StatelessWidget {
  const AuthTopBar({super.key, this.onBack, this.showBack = true});

  final VoidCallback? onBack;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(showBack ? 4 : 20, 6, 16, 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.navy),
              onPressed: onBack ?? () => safeBack(context),
            ),
          Image.asset(AppAssets.logo, width: 30, height: 30),
          const SizedBox(width: 8),
          const Text(
            'Sodalis',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.brand,
            ),
          ),
        ],
      ),
    );
  }
}

/// Header sederhana dengan judul ("Payment Details").
class TitleTopBar extends StatelessWidget {
  const TitleTopBar(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 6, 16, 6),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.navy),
            onPressed: () => safeBack(context),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar langkah di atas halaman ("STEP 3 OF 3 .... 90% Complete").
class StepProgress extends StatelessWidget {
  const StepProgress({
    super.key,
    required this.label,
    required this.trailing,
    required this.value,
    this.trailingDone = false,
  });

  final String label;
  final String trailing;
  final double value;
  final bool trailingDone;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              if (trailingDone) ...[
                const Icon(
                  Icons.check_circle,
                  size: 15,
                  color: AppColors.successText,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                trailing,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: trailingDone
                      ? AppColors.successText
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: value, color: AppColors.primary, height: 6),
        ],
      ),
    );
  }
}
