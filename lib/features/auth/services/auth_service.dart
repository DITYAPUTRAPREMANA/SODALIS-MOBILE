import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';

enum AuthRole {
  borrower('borrower'),
  investor('investor');

  const AuthRole(this.value);

  final String value;
}

class RegistrationDraft {
  const RegistrationDraft({
    required this.role,
    required this.email,
    required this.fullName,
    required this.document,
    this.nim,
    this.phone,
    this.bankAccount,
    this.bankName,
    this.gpa,
  });

  final AuthRole role;
  final String email;
  final String fullName;
  final PlatformFile document;
  final String? nim;
  final String? phone;
  final String? bankAccount;
  final String? bankName;
  final String? gpa;
}

class AuthOtpRequest {
  const AuthOtpRequest({required this.email, this.registration});

  final String email;
  final RegistrationDraft? registration;
}

class AuthProfile {
  const AuthProfile({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    required this.isVerified,
    this.nim,
    this.kycDocumentUrl,
  });

  final String id;
  final String email;
  final String role;
  final String fullName;
  final bool isVerified;
  final String? nim;
  final String? kycDocumentUrl;

  factory AuthProfile.fromUserJson(Map<String, dynamic> json, {String? nim}) {
    return AuthProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      fullName: json['full_name'] as String,
      isVerified: json['is_verified'] as bool,
      nim: nim,
      kycDocumentUrl: json['kyc_document_path'] as String?,
    );
  }
}

class AuthService {
  AuthService._();

  static final instance = AuthService._();

  static const _userSelect =
      'id,email,role,full_name,is_verified,phone,kyc_document_path';

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Supabase is not configured. Start the app with SUPABASE_URL and '
        'SUPABASE_ANON_KEY dart-defines.',
      );
    }
    return Supabase.instance.client;
  }

  User? get currentUser => SupabaseConfig.isConfigured
      ? Supabase.instance.client.auth.currentUser
      : null;

  Future<void> requestEmailOtp(AuthOtpRequest request) async {
    final registration = request.registration;
    await _client.auth.signInWithOtp(
      email: request.email.trim(),
      shouldCreateUser: registration != null,
      data: registration == null
          ? null
          : {
              'role': registration.role.value,
              'full_name': registration.fullName,
              if (registration.nim != null) 'nim': registration.nim,
              if (registration.phone != null) 'phone': registration.phone,
              if (registration.bankAccount != null)
                'bank_account': registration.bankAccount,
              if (registration.bankName != null)
                'bank_name': registration.bankName,
              if (registration.gpa != null) 'gpa': registration.gpa,
            },
    );
  }

  Future<AuthProfile> verifyEmailOtp(
    AuthOtpRequest request,
    String token,
  ) async {
    await _client.auth.verifyOTP(
      email: request.email.trim(),
      token: token.trim(),
      type: OtpType.email,
    );

    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError(
        'Email verification succeeded but no session was created.',
      );
    }
    if (request.registration case final registration?) {
      await _createProfile(registration, user);
    }

    final profile = await currentProfile();
    if (profile == null) {
      await signOut();
      throw StateError(
        'No Sodalis profile was found for this account. Register before signing in.',
      );
    }
    return profile;
  }

  Future<void> requestPasswordResetOtp(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> verifyRecoveryOtpAndUpdatePassword({
    required String email,
    required String token,
    required String password,
  }) async {
    await _client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.recovery,
    );
    await _client.auth.updateUser(UserAttributes(password: password));
    await signOut();
  }

  Future<AuthProfile?> currentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final account = await _client
        .from('users')
        .select(_userSelect)
        .eq('id', user.id)
        .maybeSingle();
    if (account == null) return null;

    String? nim;
    if (account['role'] == AuthRole.borrower.value) {
      final borrower = await _client
          .from('borrower_profiles')
          .select('nim')
          .eq('user_id', user.id)
          .maybeSingle();
      if (borrower == null) return null;
      nim = borrower['nim'] as String?;
    }

    return AuthProfile.fromUserJson(account, nim: nim);
  }

  Future<AuthProfile?> refreshApprovalStatus() => currentProfile();

  Future<void> signOut() async {
    if (!SupabaseConfig.isConfigured) return;
    await Supabase.instance.client.auth.signOut();
  }

  Future<AuthProfile> _createProfile(RegistrationDraft draft, User user) async {
    final gpa = draft.role == AuthRole.borrower
        ? double.tryParse(draft.gpa ?? '')
        : null;
    if (draft.role == AuthRole.borrower &&
        (gpa == null || !gpa.isFinite || gpa < 0 || gpa > 4)) {
      throw StateError(
        'Enter a GPA between 0 and 4 before completing registration.',
      );
    }

    final existing = await _client
        .from('users')
        .select(_userSelect)
        .eq('id', user.id)
        .maybeSingle();

    if (existing != null && existing['role'] != draft.role.value) {
      await signOut();
      throw StateError(
        'Email ini sudah terdaftar sebagai ${existing['role']}. Silakan masuk lewat halaman Sign In.',
      );
    }

    final existingDoc = existing?['kyc_document_path'] as String?;
    Map<String, dynamic> account;

    if (existing != null && existingDoc != null && existingDoc.isNotEmpty) {
      account = existing;
    } else {
      final objectPath = await _uploadKycDocument(draft, user.id);
      try {
        if (existing != null) {
          final updated = await _client
              .from('users')
              .update({
                'role': draft.role.value,
                'full_name': draft.fullName,
                if (draft.phone != null) 'phone': draft.phone!.trim(),
                'kyc_document_path': objectPath,
              })
              .eq('id', user.id)
              .select(_userSelect)
              .maybeSingle();
          account = updated ?? existing;
        } else {
          account = await _client
              .from('users')
              .insert({
                'id': user.id,
                'email': draft.email.trim(),
                'role': draft.role.value,
                'full_name': draft.fullName,
                'is_verified': false,
                if (draft.phone != null) 'phone': draft.phone!.trim(),
                'kyc_document_path': objectPath,
              })
              .select(_userSelect)
              .single();
        }
      } on PostgrestException {
        await _client.storage.from(SupabaseConfig.kycBucket).remove([
          objectPath,
        ]);
        rethrow;
      }
    }

    String? nim;
    if (draft.role == AuthRole.borrower) {
      final existingBorrower = await _client
          .from('borrower_profiles')
          .select('nim')
          .eq('user_id', user.id)
          .maybeSingle();
      if (existingBorrower != null) {
        nim = existingBorrower['nim'] as String?;
      } else {
        final borrower = await _client
            .from('borrower_profiles')
            .insert({
              'user_id': user.id,
              'email': draft.email.trim(),
              'full_name': draft.fullName,
              'nim': draft.nim?.trim(),
              'gpa': gpa,
              'bank_account': draft.bankAccount?.trim(),
              'bank_name': draft.bankName,
              'is_verified': false,
            })
            .select('nim')
            .single();
        nim = borrower['nim'] as String?;
      }
    }

    return AuthProfile.fromUserJson(account, nim: nim);
  }

  Future<String> _uploadKycDocument(
    RegistrationDraft draft,
    String userId,
  ) async {
    final bytes = await draft.document.readAsBytes();
    if (bytes.isEmpty) {
      throw StateError(
        'The selected KYC document could not be read. Select it again.',
      );
    }

    final extension = (draft.document.extension ?? '').toLowerCase();
    final fileName = draft.document.name.replaceAll(
      RegExp(r'[^A-Za-z0-9._-]'),
      '_',
    );
    final objectPath =
        '$userId/${DateTime.now().toUtc().microsecondsSinceEpoch}_$fileName';
    await _client.storage
        .from(SupabaseConfig.kycBucket)
        .uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(
            contentType: switch (extension) {
              'jpg' || 'jpeg' => 'image/jpeg',
              'png' => 'image/png',
              'pdf' => 'application/pdf',
              _ => 'application/octet-stream',
            },
          ),
        );
    return objectPath;
  }
}
