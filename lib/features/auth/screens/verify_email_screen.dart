import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

/// Verifikasi OTP 6 digit, dipakai borrower dan investor.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.isInvestor});

  final bool isInvestor;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _resendSeconds = 48;
  String _code = '';
  int _secondsLeft = _resendSeconds;
  Timer? _timer;

  String get _email => widget.isInvestor ? 'aditya.pratama@gmail.com' : 'aditya@unud.ac.id';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  void _resend() {
    // TODO(tim auth): panggil API kirim ulang OTP.
    showInfo(context, 'Kode OTP dikirim ulang (simulasi).');
    _startTimer();
  }

  void _confirm() {
    if (_code.length < 6) {
      showInfo(context, 'Masukkan 6 digit kode dari email.');
      return;
    }
    // TODO(tim auth): validasi OTP ke API Auth.
    context.go(widget.isInvestor ? AppRoutes.waitingInvestor : AppRoutes.waitingBorrower);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AuthTopBar(),
            const StepProgress(label: 'STEP 3 OF 3', trailing: '90% Complete', value: 0.9),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    Image.asset(AppAssets.verifyEmailHero, width: 96, height: 96),
                    const SizedBox(height: 14),
                    const Text('Verify Your Email', style: AppText.h2),
                    const SizedBox(height: 6),
                    const Text(
                      "We've sent a 6-digit confirmation code to your institutional inbox:",
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.school_outlined, size: 16, color: AppColors.navy),
                          const SizedBox(width: 6),
                          Text(
                            _email,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(width: 4),
                          AppLink('Change', onTap: () => safeBack(context)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Enter 6-Digit Code',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text,
                                  ),
                                ),
                              ),
                              LiveDot(_code.length == 6 ? 'Code complete' : 'Awaiting input'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OtpInput(onChanged: (v) => setState(() => _code = v)),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              const Icon(Icons.schedule, size: 16, color: AppColors.textMuted),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Resend code in ',
                                    children: [
                                      TextSpan(
                                        text: formatDuration(Duration(seconds: _secondsLeft)),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                  style: AppText.bodySm,
                                ),
                              ),
                              AppLink(
                                'Resend Code',
                                onTap: _secondsLeft > 0 ? null : _resend,
                                style: AppText.link.copyWith(
                                  fontSize: 12,
                                  color: _secondsLeft > 0 ? AppColors.textSubtle : AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          AppTile(
                            color: AppColors.surfaceMid,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.info_outline, size: 18, color: AppColors.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text.rich(
                                    const TextSpan(
                                      text: "Can't find the email? Check your ",
                                      children: [
                                        TextSpan(text: 'Spam', style: TextStyle(fontWeight: FontWeight.w700)),
                                        TextSpan(text: ' or '),
                                        TextSpan(
                                          text: 'Institutional Junk',
                                          style: TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(text: ' folder, or verify your campus email alias.'),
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
                    ),
                  ],
                ),
              ),
            ),
            BottomActionBar(
              child: AppButton(
                label: 'Confirm & Activate Account',
                variant: AppButtonVariant.dark,
                trailingIcon: Icons.arrow_forward,
                onPressed: _confirm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
