import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/routes/app_router.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.isInvestor = false});

  final bool isInvestor;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmationController = TextEditingController();
  Timer? _timer;
  String _code = '';
  int _secondsLeft = 0;
  bool _sending = false;
  bool _codeSent = false;

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  void _startResendCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 60);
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

  Future<void> _sendCode() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showInfo(context, 'Enter a valid email address.');
      return;
    }

    setState(() => _sending = true);
    try {
      await AuthService.instance.requestPasswordResetOtp(email);
      if (!mounted) return;
      setState(() => _codeSent = true);
      showInfo(context, 'A password reset code has been sent to your email.');
      _startResendCountdown();
    } on AuthException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _resetPassword() async {
    if (!RegExp(r'^\d{6}$').hasMatch(_code)) {
      showInfo(context, 'Enter the 6-digit code from your email.');
      return;
    }
    if (_passwordController.text.length < 8) {
      showInfo(context, 'Password must be at least 8 characters.');
      return;
    }
    if (_passwordController.text != _confirmationController.text) {
      showInfo(context, 'The passwords do not match.');
      return;
    }

    setState(() => _sending = true);
    try {
      await AuthService.instance.verifyRecoveryOtpAndUpdatePassword(
        email: _emailController.text.trim(),
        token: _code,
        password: _passwordController.text,
      );
      if (!mounted) return;
      showInfo(context, 'Password updated. You can now sign in.');
      context.go(AppRoutes.login);
    } on AuthException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AuthTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Column(
                  children: [
                    Image.asset(
                      AppAssets.forgotPasswordHero,
                      width: 76,
                      height: 88,
                    ),
                    const SizedBox(height: 16),
                    const Text('Reset Your Password', style: AppText.h2),
                    const SizedBox(height: 8),
                    Text(
                      _codeSent
                          ? 'Enter the 6-digit recovery code sent to your email and choose a new password.'
                          : 'Enter your registered email address. We’ll send you a 6-digit recovery code.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 22),
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            label: 'Registered Email',
                            required: true,
                            hint: widget.isInvestor
                                ? 'example@gmail.com'
                                : 'student@campus.ac.id',
                            prefixIcon: Icons.mail_outline,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                          ),
                          if (_codeSent) ...[
                            const SizedBox(height: 20),
                            const FieldLabel(
                              '6-Digit Recovery Code',
                              required: true,
                            ),
                            OtpInput(
                              onChanged: (value) =>
                                  setState(() => _code = value),
                            ),
                            const SizedBox(height: 12),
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
                                  onTap: _secondsLeft == 0 && !_sending
                                      ? _sendCode
                                      : null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            AppTextField(
                              label: 'New Password',
                              required: true,
                              controller: _passwordController,
                              obscureText: true,
                            ),
                            const SizedBox(height: 16),
                            AppTextField(
                              label: 'Confirm New Password',
                              required: true,
                              controller: _confirmationController,
                              obscureText: true,
                            ),
                          ],
                          const SizedBox(height: 20),
                          AppButton(
                            label: _sending
                                ? 'Please wait...'
                                : _codeSent
                                ? 'Reset Password'
                                : 'Send Recovery Code',
                            variant: AppButtonVariant.dark,
                            trailingIcon: Icons.send_outlined,
                            onPressed: _sending
                                ? null
                                : _codeSent
                                ? _resetPassword
                                : _sendCode,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    AppLinkRow(
                      text: 'Remember your password? ',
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
