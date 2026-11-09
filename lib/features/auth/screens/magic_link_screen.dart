import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/routes/app_router.dart';

class MagicLinkSentScreen extends StatefulWidget {
  const MagicLinkSentScreen({super.key, required this.request});

  final AuthMagicLinkRequest request;

  @override
  State<MagicLinkSentScreen> createState() => _MagicLinkSentScreenState();
}

class _MagicLinkSentScreenState extends State<MagicLinkSentScreen> {
  bool _sending = false;

  Future<void> _resend() async {
    setState(() => _sending = true);
    try {
      await AuthService.instance.requestMagicLink(widget.request);
      if (mounted) showInfo(context, 'A new sign-in link has been sent.');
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
    final isRegistration = widget.request.registration != null;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AuthTopBar(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: AppCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.mark_email_read_outlined,
                          size: 64,
                          color: AppColors.primary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isRegistration
                              ? 'Verify Your Email'
                              : 'Sign-In Link Sent',
                          style: AppText.h2,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Open the sign-in link sent to ${widget.request.email}. '
                          'It will return you to Sodalis to finish '
                          '${isRegistration ? 'registration' : 'signing in'}.',
                          style: AppText.body,
                          textAlign: TextAlign.center,
                        ),
                        if (isRegistration) ...[
                          const SizedBox(height: 12),
                          const Text(
                            'For registration, open the email link on this same device '
                            'so your selected identity document can be uploaded.',
                            style: AppText.bodySm,
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 20),
                        AppButton(
                          label: _sending ? 'Sending...' : 'Resend Link',
                          variant: AppButtonVariant.dark,
                          onPressed: _sending ? null : _resend,
                        ),
                        const SizedBox(height: 8),
                        AppLink(
                          'Use a different email',
                          onTap: () => context.go(AppRoutes.login),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MagicLinkCallbackScreen extends StatefulWidget {
  const MagicLinkCallbackScreen({super.key});

  @override
  State<MagicLinkCallbackScreen> createState() =>
      _MagicLinkCallbackScreenState();
}

class _MagicLinkCallbackScreenState extends State<MagicLinkCallbackScreen> {
  String? _error;
  bool _completing = false;

  @override
  void initState() {
    super.initState();
    _completeSignIn();
  }

  Future<void> _completeSignIn() async {
    setState(() {
      _error = null;
      _completing = true;
    });
    try {
      final profile = await AuthService.instance.completeMagicLink();
      if (!mounted) return;
      if (profile.role == AuthRole.borrower.value) {
        context.go(
          profile.isApproved
              ? AppRoutes.borrowerDashboard
              : AppRoutes.waitingBorrower,
        );
      } else if (profile.role == AuthRole.investor.value) {
        context.go(
          profile.isApproved
              ? AppRoutes.investorDashboard
              : AppRoutes.waitingInvestor,
        );
      } else {
        await AuthService.instance.signOut();
        if (mounted) {
          setState(() {
            _error = 'This account cannot sign in to the Sodalis mobile app.';
          });
        }
      }
    } on AuthException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on PostgrestException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on StorageException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _completing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_completing) ...[
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text(
                      'Completing secure sign-in...',
                      style: AppText.body,
                    ),
                  ] else ...[
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AppColors.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _error ?? 'Unable to complete sign-in.',
                      textAlign: TextAlign.center,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 16),
                    AppButton(label: 'Try Again', onPressed: _completeSignIn),
                    const SizedBox(height: 8),
                    AppLink(
                      'Back to Sign In',
                      onTap: () => context.go(AppRoutes.login),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({super.key});

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _busy = false;
  bool _updated = false;

  @override
  void dispose() {
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (_password.text.length < 8) {
      showInfo(context, 'Password must be at least 8 characters.');
      return;
    }
    if (_password.text != _confirmation.text) {
      showInfo(context, 'The passwords do not match.');
      return;
    }
    setState(() => _busy = true);
    try {
      await AuthService.instance.updatePassword(_password.text);
      await AuthService.instance.signOut();
      if (mounted) setState(() => _updated = true);
    } on AuthException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _updated ? 'Password Updated' : 'Set a New Password',
                    style: AppText.h2,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (_updated)
                    const Text(
                      'Your password has been changed. Sign in with your new password or request a new magic link.',
                      style: AppText.body,
                      textAlign: TextAlign.center,
                    )
                  else ...[
                    const Text(
                      'Choose a password with at least 8 characters.',
                      style: AppText.body,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      label: 'New Password',
                      controller: _password,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Confirm New Password',
                      controller: _confirmation,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                    ),
                  ],
                  const SizedBox(height: 20),
                  AppButton(
                    label: _updated
                        ? 'Return to Sign In'
                        : _busy
                        ? 'Updating...'
                        : 'Update Password',
                    onPressed: _busy
                        ? null
                        : _updated
                        ? () => context.go(AppRoutes.login)
                        : _updatePassword,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
