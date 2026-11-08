import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/routes/app_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;
  bool _rememberMe = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    final email = _emailController.text.trim();
    if (email.isEmpty || _passwordController.text.isEmpty) {
      showInfo(context, 'Email dan password wajib diisi.');
      return;
    }
    // TODO(tim auth): ganti dengan request ke API Auth + simpan JWT.
    // Sementara: email yang mengandung "invest" masuk ke portal investor.
    final isInvestor = email.toLowerCase().contains('invest');
    context.go(isInvestor ? AppRoutes.investorDashboard : AppRoutes.borrowerDashboard);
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
                  child: Image.asset(AppAssets.logoLarge, width: 76, height: 76),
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
              const Text('Student Loan Mobile Application', style: AppText.bodySm),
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
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Password',
                      hint: '••••••••',
                      prefixIcon: Icons.lock_outline,
                      controller: _passwordController,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      labelTrailing: AppLink(
                        'Forgot Password?',
                        onTap: () => context.push(AppRoutes.forgotPassword),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          size: 20,
                          color: AppColors.textSubtle,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => setState(() => _rememberMe = !_rememberMe),
                      borderRadius: BorderRadius.circular(8),
                      child: Row(
                        children: [
                          Checkbox(
                            value: _rememberMe,
                            activeColor: AppColors.primary,
                            visualDensity: VisualDensity.compact,
                            onChanged: (v) => setState(() => _rememberMe = v ?? false),
                          ),
                          const Text('Remember me', style: AppText.bodySm),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    AppButton(
                      label: 'Sign In',
                      variant: AppButtonVariant.dark,
                      trailingIcon: Icons.login,
                      onPressed: _signIn,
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
