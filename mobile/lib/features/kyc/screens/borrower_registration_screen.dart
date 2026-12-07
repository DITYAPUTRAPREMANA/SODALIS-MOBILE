import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/features/kyc/widgets/registration_widgets.dart';
import 'package:myapp/routes/app_router.dart';

class BorrowerRegistrationScreen extends StatefulWidget {
  const BorrowerRegistrationScreen({super.key});

  @override
  State<BorrowerRegistrationScreen> createState() =>
      _BorrowerRegistrationScreenState();
}

class _BorrowerRegistrationScreenState
    extends State<BorrowerRegistrationScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _nim = TextEditingController();
  final _bank = TextEditingController();
  final _gpa = TextEditingController();
  String? _bankName;
  PlatformFile? _transcriptFile;
  bool _sendingCode = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _nim, _bank, _gpa]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickTranscript() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (!mounted || result.isEmpty) return;
    final file = result.single;
    final size = await file.length();
    if (!mounted) return;
    if (size == null) {
      showInfo(context, 'Dokumen tidak dapat dibaca. Silakan pilih ulang.');
      return;
    }
    if (size > 5 * 1024 * 1024) {
      showInfo(context, 'Ukuran dokumen harus 5 MB atau kurang.');
      return;
    }
    if (size == 0) {
      showInfo(context, 'Dokumen tidak dapat dibaca. Silakan pilih ulang.');
      return;
    }
    setState(() => _transcriptFile = file);
  }

  Future<void> _submit() async {
    final fields = [_name, _email, _nim, _bank, _gpa];
    if (fields.any((c) => c.text.trim().isEmpty)) {
      showInfo(context, 'Lengkapi semua data terlebih dahulu.');
      return;
    }
    if (_bankName == null) {
      showInfo(context, 'Pilih bank terlebih dahulu.');
      return;
    }
    if (!_email.text.trim().endsWith('.ac.id')) {
      showInfo(context, 'Gunakan email kampus (.ac.id).');
      return;
    }
    final document = _transcriptFile;
    if (document == null) {
      showInfo(context, 'Pilih dokumen akademik terlebih dahulu.');
      return;
    }

    final request = AuthOtpRequest(
      email: _email.text.trim(),
      registration: RegistrationDraft(
        role: AuthRole.borrower,
        email: _email.text.trim(),
        fullName: _name.text.trim(),
        nim: _nim.text.trim(),
        bankAccount: _bank.text.trim(),
        bankName: _bankName,
        gpa: _gpa.text.trim(),
        document: document,
      ),
    );
    setState(() => _sendingCode = true);
    try {
      await AuthService.instance.requestEmailOtp(request);
      if (mounted) context.push(AppRoutes.verifyEmail, extra: request);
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
        child: Column(
          children: [
            const AuthTopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  children: [
                    const RegistrationStepper(stepTwoLabel: 'Personal Data'),
                    const SizedBox(height: 18),
                    AppCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const RegistrationTitle(
                            icon: Icons.school,
                            title: 'Borrower Registration',
                            subtitle:
                                'Fill your verified academic data for instant AI Trust Score assessment.',
                          ),
                          const SizedBox(height: 22),
                          AppTextField(
                            label: 'Full Name',
                            labelTrailing: const FieldHint('Verified ID'),
                            hint: 'Aditya Pratama Putra',
                            prefixIcon: Icons.badge_outlined,
                            controller: _name,
                            helper:
                                'Must match official university identity document',
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'University Email',
                            labelTrailing: const StatusChip.info(
                              '.ac.id required',
                              icon: Icons.verified_outlined,
                            ),
                            hint: 'aditya.pratama@unud.ac.id',
                            prefixIcon: Icons.alternate_email,
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Student ID Number (NIM)',
                            hint: '13521045',
                            prefixIcon: Icons.tag,
                            controller: _nim,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                          ),
                          const SizedBox(height: 16),
                          BankDropdown(
                            value: _bankName,
                            onChanged: (v) => setState(() => _bankName = v),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 3,
                                child: AppTextField(
                                  label: 'Account Number',
                                  hint: '8410291823',
                                  prefixIcon: Icons.credit_card_outlined,
                                  controller: _bank,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: AppTextField(
                                  label: 'Current GPA (IPK)',
                                  hint: '3.78',
                                  prefixIcon: Icons.star_rounded,
                                  prefixIconColor: AppColors.primary,
                                  suffixText: '/ 4.0',
                                  controller: _gpa,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  textInputAction: TextInputAction.done,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const FieldLabel(
                            'Academic Transcript (KHS)',
                            trailing: FieldHint('Max 5MB'),
                          ),
                          UploadBox(
                            title: 'Tap to Upload Academic Transcript',
                            subtitle:
                                'Drag files or click to browse (PDF, JPG)',
                            fileName: _transcriptFile?.name,
                            onTap: _pickTranscript,
                          ),
                          const SizedBox(height: 22),
                          AppButton(
                            label: _sendingCode
                                ? 'Sending Code...'
                                : 'Send Verification Code',
                            variant: AppButtonVariant.dark,
                            trailingIcon: Icons.arrow_forward,
                            onPressed: _sendingCode ? null : _submit,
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
