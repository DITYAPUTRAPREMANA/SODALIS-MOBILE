import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:myapp/core/utils/banks.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/features/borrower/models/borrower_profile.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class BorrowerProfileScreen extends StatefulWidget {
  const BorrowerProfileScreen({super.key});

  @override
  State<BorrowerProfileScreen> createState() => _BorrowerProfileScreenState();
}

class _BorrowerProfileScreenState extends State<BorrowerProfileScreen> {
  final _service = BorrowerService.instance;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _service.refreshProfile();
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    final first = list.first[0];
    final second = list.length > 1 ? list[1][0] : '';
    return (first + second).toUpperCase();
  }

  Future<void> _confirmSignOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Anda perlu login kembali untuk mengakses Sodalis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(
              'Keluar',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    setState(() => _signingOut = true);
    try {
      await AuthService.instance.signOut();
      _service.reset();
      if (mounted) context.go(AppRoutes.login);
    } on AuthException catch (e) {
      if (mounted) showInfo(context, e.message);
    } catch (e) {
      if (mounted) showInfo(context, 'Gagal logout: $e');
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  Future<void> _openEdit(BorrowerProfile p) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _EditProfileSheet(profile: p),
    );
    if (saved == true && mounted) {
      showInfo(context, 'Profil berhasil diperbarui.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _service,
      builder: (context, _) {
        final p = _service.currentProfile;
        return Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                const TitleTopBar('My Profile'),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      await _service.refreshProfile();
                    },
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      children: [
                        AppCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              InitialsAvatar(_initials(p.fullName), size: 72),
                              const SizedBox(height: 12),
                              Text(
                                p.fullName,
                                textAlign: TextAlign.center,
                                style: AppText.h2,
                              ),
                              const SizedBox(height: 2),
                              Text(p.email, style: AppText.bodySm),
                              const SizedBox(height: 10),
                              p.isVerified
                                  ? const StatusChip.success(
                                      'Verified Student',
                                      icon: Icons.verified,
                                    )
                                  : const StatusChip.pending('Under Review'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        _LimitCard(profile: p),
                        const SizedBox(height: 16),
                        _Section(
                          title: 'Academic Information',
                          rows: [
                            _Row('University', p.university),
                            _Row('Major', p.major),
                            _Row('NIM', p.nim),
                            _Row('Semester', '${p.semester}'),
                            _Row('GPA', p.gpa.toStringAsFixed(2)),
                            _Row('SKS', '${p.sks}'),
                            _Row(
                              'Attendance',
                              '${p.attendanceRate.toStringAsFixed(0)}%',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _Section(
                          title: 'Contact & Payment',
                          rows: [
                            _Row('Phone', _orDash(p.phone)),
                            _Row(
                              'Bank',
                              bankByCode(p.bankName)?.name ??
                                  _orDash(p.bankName),
                            ),
                            _Row('Account Number', _orDash(p.bankAccount)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'Edit Profile',
                          icon: Icons.edit_outlined,
                          variant: AppButtonVariant.soft,
                          onPressed: () => _openEdit(p),
                        ),
                        const SizedBox(height: 10),
                        AppButton(
                          label: _signingOut ? 'Keluar...' : 'Logout',
                          icon: Icons.logout,
                          variant: AppButtonVariant.outline,
                          onPressed: _signingOut ? null : _confirmSignOut,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static String _orDash(String? v) => (v == null || v.trim().isEmpty) ? '-' : v;
}

class _LimitCard extends StatelessWidget {
  const _LimitCard({required this.profile});

  final BorrowerProfile profile;

  @override
  Widget build(BuildContext context) {
    final ratio = profile.creditLimit > 0
        ? (profile.usedLimit / profile.creditLimit).clamp(0.0, 1.0)
        : 0.0;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: Text('CREDIT LIMIT', style: AppText.label)),
              StatusChip.navy(profile.scoreTier),
            ],
          ),
          const SizedBox(height: 6),
          Text(formatRupiah(profile.availableLimit), style: AppText.h2),
          const Text('Available', style: AppText.bodySm),
          const SizedBox(height: 10),
          ProgressLine(value: ratio, color: AppColors.primary, height: 8),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Used ${formatRupiah(profile.usedLimit)}',
                  style: AppText.bodySm,
                ),
              ),
              Text(
                'of ${formatRupiah(profile.creditLimit)}',
                style: AppText.bodySm,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.psychology_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                'AI Trust Score ${profile.aiTrustScore}/850',
                style: AppText.bodySm,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row {
  const _Row(this.label, this.value);
  final String label;
  final String value;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});

  final String title;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppText.h3),
          const SizedBox(height: 10),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 18, color: AppColors.divider),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(rows[i].label, style: AppText.bodySm),
                ),
                Expanded(
                  child: Text(
                    rows[i].value,
                    textAlign: TextAlign.right,
                    style: AppText.body.copyWith(
                      color: AppColors.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.profile});

  final BorrowerProfile profile;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final _phone = TextEditingController(text: widget.profile.phone);
  late final _university = TextEditingController(
    text: widget.profile.university,
  );
  late final _major = TextEditingController(text: widget.profile.major);
  late String? _bankName = bankByCode(widget.profile.bankName)?.code;
  late final _bank = TextEditingController(
    text: widget.profile.bankAccount ?? '',
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _university.dispose();
    _major.dispose();
    _bank.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_university.text.trim().isEmpty || _major.text.trim().isEmpty) {
      setState(() => _error = 'Universitas dan jurusan wajib diisi.');
      return;
    }
    if (_bankName == null && _bank.text.trim().isNotEmpty) {
      setState(() => _error = 'Pilih bank terlebih dahulu.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await BorrowerService.instance.updateProfileFields(
        phone: _phone.text.trim(),
        university: _university.text.trim(),
        major: _major.text.trim(),
        bankName: _bankName,
        bankAccount: _bank.text.trim().isEmpty ? null : _bank.text.trim(),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Gagal menyimpan: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Edit Profile', style: AppText.h2),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Phone',
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),
            AppTextField(label: 'University', controller: _university),
            const SizedBox(height: 12),
            AppTextField(label: 'Major', controller: _major),
            const SizedBox(height: 12),
            BankDropdown(
              value: _bankName,
              onChanged: (v) => setState(() => _bankName = v),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Account Number',
              controller: _bank,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              ),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: _saving ? 'Menyimpan...' : 'Save Changes',
              variant: AppButtonVariant.dark,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
