import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/routes/app_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  bool _sendingCode = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showInfo(context, 'Masukkan alamat email yang valid.');
      return;
    }

    setState(() => _sendingCode = true);
    final request = AuthMagicLinkRequest(email: email);
    try {
      await AuthService.instance.requestMagicLink(request);
      if (mounted) {
        context.push(AppRoutes.magicLinkSent, extra: request);
      }
    } on AuthException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _sendingCode = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: kCardShadow,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset(
                    AppAssets.logoLarge,
                    width: 76,
                    height: 76,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Sodalis',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brand,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Student Loan Mobile Application',
                style: AppText.bodySm,
              ),
              const SizedBox(height: 28),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Welcome Back', style: AppText.h2),
                    const SizedBox(height: 6),
                    const Text(
                      'Sign in to access your student loan or investor portfolio',
                      style: AppText.body,
                    ),
                    const SizedBox(height: 22),
                    AppTextField(
                      label: 'Email Address',
                      hint: 'student@campus.ac.id',
                      prefixIcon: Icons.alternate_email,
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      labelTrailing: AppLink(
                        'Forgot Password?',
                        onTap: () => context.push(AppRoutes.forgotPassword),
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: _sendingCode
                          ? 'Sending Code...'
                          : 'Send Sign-In Code',
                      variant: AppButtonVariant.dark,
                      trailingIcon: Icons.mark_email_unread_outlined,
                      onPressed: _sendingCode ? null : _signIn,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              AppLinkRow(
                text: "Don't have an account yet? ",
                linkText: 'Register for free',
                onTap: () => context.push(AppRoutes.register),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
