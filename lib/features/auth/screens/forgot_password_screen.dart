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
  late bool _isInvestor = widget.isInvestor;
  final _emailController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 0;
  bool _sending = false;

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendLink() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showInfo(context, 'Masukkan alamat email yang valid.');
      return;
    }
    setState(() => _sending = true);
    try {
      await AuthService.instance.sendPasswordReset(email);
      if (!mounted) return;
      showInfo(context, 'Password reset email sent. Check your inbox.');
      _timer?.cancel();
      setState(() => _secondsLeft = 59);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_secondsLeft <= 1) t.cancel();
        if (mounted) setState(() => _secondsLeft--);
      });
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
                    const Text(
                      "Enter your registered email address or student ID. We'll send "
                      'you a secure verification link to reset your account password.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 22),
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppSegmented(
                            options: const [
                              'Student / Borrower',
                              'Investor / Issuer',
                            ],
                            icons: const [
                              Icons.school_outlined,
                              Icons.account_balance_outlined,
                            ],
                            selectedIndex: _isInvestor ? 1 : 0,
                            onChanged: (i) =>
                                setState(() => _isInvestor = i == 1),
                            height: 48,
                          ),
                          const SizedBox(height: 20),
                          AppTextField(
                            label: _isInvestor
                                ? 'Registered Email'
                                : 'Registered Campus Email',
                            required: true,
                            labelTrailing: const StatusChip.info(
                              'Identity Bound',
                              icon: Icons.lock_outline,
                            ),
                            hint: _isInvestor
                                ? 'example@gmail.com'
                                : 'e.g., student@campus.ac.id',
                            prefixIcon: Icons.mail_outline,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.done,
                            helper:
                                'Must match the email address submitted during '
                                'Sodalis campus matriculation.',
                          ),
                          const SizedBox(height: 20),
                          AppButton(
                            label: _sending ? 'Sending...' : 'Send Reset Link',
                            variant: AppButtonVariant.dark,
                            trailingIcon: Icons.send_outlined,
                            onPressed: _secondsLeft > 0 || _sending
                                ? null
                                : _sendLink,
                          ),
                          if (_secondsLeft > 0) ...[
                            const SizedBox(height: 14),
                            Center(
                              child: Text.rich(
                                TextSpan(
                                  text: "Didn't receive email? Resend in ",
                                  children: [
                                    TextSpan(
                                      text: '${_secondsLeft}s',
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
                          ],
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
