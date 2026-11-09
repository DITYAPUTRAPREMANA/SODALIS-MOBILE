import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/kyc/widgets/registration_widgets.dart';
import 'package:myapp/routes/app_router.dart';

class InvestorRegistrationScreen extends StatefulWidget {
  const InvestorRegistrationScreen({super.key});

  @override
  State<InvestorRegistrationScreen> createState() => _InvestorRegistrationScreenState();
}

class _InvestorRegistrationScreenState extends State<InvestorRegistrationScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  String? _idFile;

  @override
  void dispose() {
    for (final c in [_name, _email, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  void _pickIdentity() {
    // TODO(tim kyc): ganti dengan file_picker + kompresi + upload ke Supabase.
    setState(() => _idFile = 'KTP.jpg (contoh)');
    showInfo(context, 'Pemilihan file belum disambungkan, ini hanya simulasi.');
  }

  void _submit() {
    if ([_name, _email, _phone].any((c) => c.text.trim().isEmpty)) {
      showInfo(context, 'Lengkapi semua data terlebih dahulu.');
      return;
    }
    context.push(AppRoutes.verifyEmailInvestor);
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
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  children: [
                    const RegistrationStepper(stepTwoLabel: 'Investor Profile'),
                    const SizedBox(height: 18),
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const RegistrationTitle(
                            icon: Icons.account_balance,
                            title: 'Investor Registration',
                            subtitle: 'Fill your verified credentials for decentralized funding access.',
                          ),
                          const SizedBox(height: 22),
                          AppTextField(
                            label: 'Full Name',
                            labelTrailing: const FieldHint('Verified ID'),
                            hint: 'Aditya Putra Pratama',
                            prefixIcon: Icons.badge_outlined,
                            controller: _name,
                            helper: 'Must match official identity document',
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Investor Email',
                            labelTrailing: const StatusChip.info(
                              'Verified ID',
                              icon: Icons.verified_outlined,
                            ),
                            hint: 'arya.pratama@angelinvest.id',
                            prefixIcon: Icons.alternate_email,
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          const FieldLabel('Mobile Number'),
                          Row(
                            children: [
                              Container(
                                height: 50,
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceHigh,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  children: [
                                    Text('🇮🇩', style: TextStyle(fontSize: 16)),
                                    SizedBox(width: 6),
                                    Text(
                                      '+62',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    Icon(Icons.expand_more, size: 18, color: AppColors.textMuted),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: AppTextField(
                                  hint: '812 9988 2341',
                                  prefixIcon: Icons.call_outlined,
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                                  textInputAction: TextInputAction.done,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const FieldLabel(
                            'Identity Document',
                            trailing: FieldHint('Max 5MB'),
                          ),
                          UploadBox(
                            title: 'Tap to Upload Identity Card',
                            subtitle: 'Drag files or click to browse (PDF, JPG, PNG)',
                            fileName: _idFile,
                            onTap: _pickIdentity,
                          ),
                          const SizedBox(height: 22),
                          AppButton(
                            label: 'Complete Registration',
                            variant: AppButtonVariant.dark,
                            trailingIcon: Icons.arrow_forward,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 12),
                          AppButton(
                            label: 'Back to Role Selection',
                            variant: AppButtonVariant.soft,
                            icon: Icons.arrow_back,
                            height: 48,
                            onPressed: () => safeBack(context),
                          ),
                          const SizedBox(height: 14),
                          AppLinkRow(
                            text: 'Already registered? ',
                            linkText: 'Sign In',
                            onTap: () => context.go(AppRoutes.login),
                          ),
                        ],
                      ),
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
