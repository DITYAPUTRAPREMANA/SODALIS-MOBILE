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
    this.gpa,
  });

  final AuthRole role;
  final String email;
  final String fullName;
  final PlatformFile document;
  final String? nim;
  final String? phone;
  final String? bankAccount;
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

  factory AuthProfile.fromBorrowerJson(Map<String, dynamic> json) {
    return AuthProfile(
      id: json['user_id'] as String,
      email: json['email'] as String,
      role: AuthRole.borrower.value,
      fullName: json['full_name'] as String,
      isVerified: json['is_verified'] as bool,
      nim: json['nim'] as String?,
    );
  }

  factory AuthProfile.fromInvestorJson(Map<String, dynamic> json) {
    return AuthProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      fullName: json['full_name'] as String,
      isVerified: json['is_approved'] as bool,
      nim: json['nim'] as String?,
      kycDocumentUrl: json['kyc_document_url'] as String?,
    );
  }
}

class AuthService {
  AuthService._();

  static final instance = AuthService._();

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

    final metadataRole = user.userMetadata?['role'];
    if (metadataRole == null || metadataRole == AuthRole.borrower.value) {
      final borrower = await _client
          .from('borrower_profiles')
          .select('user_id,email,full_name,nim,is_verified')
          .eq('user_id', user.id)
          .maybeSingle();
      if (borrower != null) {
        return AuthProfile.fromBorrowerJson(borrower);
      }
      if (metadataRole == AuthRole.borrower.value) return null;
    }

    if (metadataRole == null || metadataRole == AuthRole.investor.value) {
      final investor = await _client
          .from('users')
          .select('id,email,role,full_name,nim,kyc_document_url,is_approved')
          .eq('id', user.id)
          .maybeSingle();
      if (investor != null) {
        return AuthProfile.fromInvestorJson(investor);
      }
    }
    return null;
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
    if (draft.role == AuthRole.borrower && gpa == null) {
      throw StateError('Enter a valid GPA before completing registration.');
    }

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
        '${user.id}/${DateTime.now().toUtc().microsecondsSinceEpoch}_$fileName';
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

    Map<String, dynamic> data;
    try {
      if (draft.role == AuthRole.borrower) {
        data = await _client
            .from('borrower_profiles')
            .insert({
              'user_id': user.id,
              'email': draft.email.trim(),
              'full_name': draft.fullName,
              'nim': draft.nim,
              'gpa': gpa,
              'is_verified': false,
            })
            .select('user_id,email,full_name,nim,is_verified')
            .single();
        return AuthProfile.fromBorrowerJson(data);
      }

      data = await _client
          .from('users')
          .insert({
            'id': user.id,
            'email': draft.email.trim(),
            'role': draft.role.value,
            'full_name': draft.fullName,
            'nim': draft.nim,
            'kyc_document_url': objectPath,
            'is_approved': false,
          })
          .select('id,email,role,full_name,nim,kyc_document_url,is_approved')
          .single();
    } on PostgrestException {
      await _client.storage.from(SupabaseConfig.kycBucket).remove([objectPath]);
      rethrow;
    }
    return AuthProfile.fromInvestorJson(data);
  }
}
