import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/routes/app_router.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.request});

  final AuthOtpRequest request;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _resendDelay = 60;

  Timer? _timer;
  String _code = '';
  int _secondsLeft = _resendDelay;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _startResendCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startResendCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = _resendDelay);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await AuthService.instance.requestEmailOtp(widget.request);
      if (!mounted) return;
      showInfo(context, 'A new verification code has been sent.');
      _startResendCountdown();
    } on AuthException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verify() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_code)) {
      showInfo(context, 'Enter the 6-digit code from your email.');
      return;
    }

    setState(() => _busy = true);
    try {
      final profile = await AuthService.instance.verifyEmailOtp(
        widget.request,
        _code,
      );
      if (!mounted) return;
      if (profile.role == AuthRole.borrower.value) {
        context.go(
          profile.isVerified
              ? AppRoutes.borrowerDashboard
              : AppRoutes.waitingBorrower,
        );
      } else if (profile.role == AuthRole.investor.value) {
        context.go(
          profile.isVerified
              ? AppRoutes.investorDashboard
              : AppRoutes.waitingInvestor,
        );
      } else {
        await AuthService.instance.signOut();
        if (mounted) {
          showInfo(context, 'This account cannot sign in to the Sodalis app.');
        }
      }
    } on AuthException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on PostgrestException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StorageException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInvestor = widget.request.registration?.role == AuthRole.investor;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AuthTopBar(),
            const StepProgress(
              label: 'EMAIL VERIFICATION',
              trailing: 'Code sent',
              value: 0.9,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  children: [
                    Image.asset(
                      AppAssets.verifyEmailHero,
                      width: 96,
                      height: 96,
                    ),
                    const SizedBox(height: 14),
                    const Text('Verify Your Email', style: AppText.h2),
                    const SizedBox(height: 8),
                    Text(
                      'Enter the 6-digit code sent to ${widget.request.email}.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    if (widget.request.registration != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Keep this screen open while you check your email.',
                        textAlign: TextAlign.center,
                        style: AppText.bodySm,
                      ),
                    ],
                    const SizedBox(height: 20),
                    AppCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isInvestor
                                    ? Icons.account_balance_outlined
                                    : Icons.school_outlined,
                                size: 18,
                                color: AppColors.navy,
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Enter 6-digit code',
                                  style: AppText.h3,
                                ),
                              ),
                              LiveDot(_code.length == 6 ? 'Ready' : 'Waiting'),
                            ],
                          ),
                          const SizedBox(height: 14),
                          OtpInput(
                            onChanged: (value) => setState(() => _code = value),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _secondsLeft > 0
                                      ? 'Resend available in ${_secondsLeft}s'
                                      : 'Didn’t receive the code?',
                                  style: AppText.bodySm,
                                ),
                              ),
                              AppLink(
                                'Resend',
                                onTap: _secondsLeft == 0 && !_busy
                                    ? _resend
                                    : null,
                              ),
                            ],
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
                label: _busy ? 'Verifying...' : 'Verify Code',
                variant: AppButtonVariant.dark,
                trailingIcon: Icons.arrow_forward,
                onPressed: _busy ? null : _verify,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
