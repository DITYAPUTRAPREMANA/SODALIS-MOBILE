import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/utils/banks.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/features/borrower/models/borrower_profile.dart';
import 'package:myapp/routes/app_router.dart';

class BorrowerProfileScreen extends StatefulWidget {
  const BorrowerProfileScreen({super.key});

  @override
  State<BorrowerProfileScreen> createState() => _BorrowerProfileScreenState();
}

class _BorrowerProfileScreenState extends State<BorrowerProfileScreen> {
  BorrowerProfile? _profile;
  bool _loadingProfile = true;
  String? _profileError;
  bool _signingOut = false;

  @override
  void initState() {
    super.initState();
    _refreshProfile();
  }

  Future<void> _refreshProfile() async {
    if (mounted) {
      setState(() {
        _loadingProfile = true;
        _profileError = null;
      });
    }

    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw StateError('Silakan login kembali untuk melihat profil.');
      }

      final row = await client
          .from('borrower_profiles')
          .select(
            'id,user_id,full_name,email,phone,university,major,nim,semester,'
            'gpa,sks,attendance_rate,ai_trust_score,score_tier,credit_limit,'
            'used_limit,is_verified,bank_name,bank_account',
          )
          .eq('user_id', user.id)
          .maybeSingle();
      if (row == null) {
        throw StateError('Profil borrower tidak ditemukan.');
      }

      if (!mounted) return;
      setState(() {
        _profile = BorrowerProfile.fromJson(Map<String, dynamic>.from(row));
        _loadingProfile = false;
      });
    } on PostgrestException catch (error) {
      if (!mounted) return;
      setState(() {
        _profileError = error.message;
        _loadingProfile = false;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _profileError = error.message;
        _loadingProfile = false;
      });
    }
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
      builder: (_) => _EditBorrowerProfileSheet(profile: p),
    );
    if (saved == true && mounted) {
      await _refreshProfile();
      if (mounted) {
        showInfo(
          context,
          _profileError == null
              ? 'Profil borrower berhasil diperbarui.'
              : 'Profil tersimpan, tetapi gagal memuat ulang: $_profileError',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _profile;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleTopBar('Borrower Profile'),
            Expanded(
              child: _loadingProfile && p == null
                  ? const Center(child: CircularProgressIndicator())
                  : p == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _profileError ?? 'Profil tidak tersedia.',
                              textAlign: TextAlign.center,
                              style: AppText.bodySm,
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: _refreshProfile,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _refreshProfile,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          if (_profileError != null) ...[
                            AppCard(
                              child: Text(
                                'Gagal memuat ulang profil: $_profileError',
                                style: const TextStyle(color: AppColors.error),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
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
                                        'Verified Borrower',
                                        icon: Icons.verified,
                                      )
                                    : const StatusChip.pending('Under Review'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppCard(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'CREDIT SUMMARY',
                                  style: AppText.label,
                                ),
                                const SizedBox(height: 10),
                                InfoGrid(
                                  items: [
                                    InfoItem(
                                      'Available Limit',
                                      formatRupiah(p.availableLimit),
                                      valueSize: 16,
                                      valueColor: AppColors.success,
                                    ),
                                    InfoItem(
                                      'Used Limit',
                                      formatRupiah(p.usedLimit),
                                      valueSize: 16,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          _Section(
                            title: 'Academic Information',
                            rows: [
                              _Row('University', p.university),
                              _Row('Major', p.major),
                              _Row('NIM', p.nim),
                              _Row('Semester', 'Semester ${p.semester}'),
                              _Row('GPA', p.gpa.toStringAsFixed(2)),
                              _Row('SKS', '${p.sks} SKS'),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _Section(
                            title: 'Account & Disbursement Bank',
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
                            label: 'Edit Profile & Rekening',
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
  }

  static String _orDash(String? v) => (v == null || v.trim().isEmpty) ? '-' : v;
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

class _EditBorrowerProfileSheet extends StatefulWidget {
  const _EditBorrowerProfileSheet({required this.profile});

  final BorrowerProfile profile;

  @override
  State<_EditBorrowerProfileSheet> createState() =>
      _EditBorrowerProfileSheetState();
}

class _EditBorrowerProfileSheetState extends State<_EditBorrowerProfileSheet> {
  late final _phone = TextEditingController(text: widget.profile.phone);
  late String? _bankName = bankByCode(widget.profile.bankName)?.code;
  late final _bank = TextEditingController(
    text: widget.profile.bankAccount ?? '',
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _bank.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_bankName == null && _bank.text.trim().isNotEmpty) {
      setState(() => _error = 'Pilih bank terlebih dahulu.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw StateError('Silakan login kembali untuk mengubah profil.');
      }
      final updated = await client
          .from('borrower_profiles')
          .update({
            'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
            'bank_name': _bankName,
            'bank_account': _bank.text.trim().isEmpty
                ? null
                : _bank.text.trim(),
          })
          .eq('id', widget.profile.id)
          .eq('user_id', user.id)
          .select('id')
          .maybeSingle();
      if (updated == null) {
        throw StateError('Profil tidak ditemukan atau tidak dapat diubah.');
      }
      if (mounted) Navigator.of(context).pop(true);
    } on PostgrestException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Gagal menyimpan: ${e.message}';
        });
      }
    } on StateError catch (e) {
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
            const Text('Edit Borrower Profile', style: AppText.h2),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Phone',
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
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
