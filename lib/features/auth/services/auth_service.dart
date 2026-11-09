import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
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

class AuthMagicLinkRequest {
  const AuthMagicLinkRequest({required this.email, this.registration});

  final String email;
  final RegistrationDraft? registration;
}

class AuthProfile {
  const AuthProfile({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    required this.isApproved,
    this.nim,
    this.kycDocumentUrl,
  });

  final String id;
  final String email;
  final String role;
  final String fullName;
  final bool isApproved;
  final String? nim;
  final String? kycDocumentUrl;

  factory AuthProfile.fromJson(Map<String, dynamic> json) {
    return AuthProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      fullName: json['full_name'] as String,
      isApproved: json['is_approved'] as bool,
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

  Future<void> requestMagicLink(AuthMagicLinkRequest request) async {
    final registration = request.registration;
    if (registration != null) {
      await _savePendingDocument(registration);
    }

    await _client.auth.signInWithOtp(
      email: request.email,
      shouldCreateUser: registration != null,
      emailRedirectTo: SupabaseConfig.authRedirectUrl,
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
              'kyc_document_name': registration.document.name,
              'kyc_document_extension':
                  registration.document.extension ?? 'document',
            },
    );
  }

  Future<AuthProfile> completeMagicLink() async {
    var user = _client.auth.currentUser;
    if (user == null) {
      final event = await _client.auth.onAuthStateChange
          .firstWhere((event) => event.session != null)
          .timeout(const Duration(seconds: 90));
      user = event.session?.user;
    }
    if (user == null) {
      throw StateError('The magic link did not create a session.');
    }

    final existingProfile = await currentProfile();
    if (existingProfile != null) {
      return existingProfile;
    }
    return _createProfileFromMetadata(user);
  }

  Future<AuthProfile?> currentProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final data = await _client
        .from('users')
        .select('id,email,role,full_name,nim,kyc_document_url,is_approved')
        .eq('id', user.id)
        .maybeSingle();
    if (data == null) return null;
    return AuthProfile.fromJson(data);
  }

  Future<AuthProfile?> refreshApprovalStatus() => currentProfile();

  Future<void> sendPasswordReset(String email) async {
    await _client.auth.resetPasswordForEmail(
      email,
      redirectTo: SupabaseConfig.passwordRecoveryRedirectUrl,
    );
  }

  Future<void> updatePassword(String password) async {
    await _client.auth.updateUser(UserAttributes(password: password));
  }

  Future<void> signOut() async {
    if (!SupabaseConfig.isConfigured) return;
    await Supabase.instance.client.auth.signOut();
  }

  Future<AuthProfile> _createProfileFromMetadata(User user) async {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final role = metadata['role'];
    final fullName = metadata['full_name'];
    final documentName = metadata['kyc_document_name'];
    final extension = metadata['kyc_document_extension'];
    final email = user.email;
    if ((role != AuthRole.borrower.value && role != AuthRole.investor.value) ||
        fullName is! String ||
        documentName is! String ||
        extension is! String ||
        !const {
          'pdf',
          'jpg',
          'jpeg',
          'png',
        }.contains(extension.toLowerCase()) ||
        email == null) {
      await signOut();
      throw StateError(
        'No Sodalis profile was found for this account. Register before signing in.',
      );
    }

    final emailKey = base64Url.encode(utf8.encode(email.toLowerCase()));
    final directory = await getApplicationSupportDirectory();
    final document = File('${directory.path}/pending_kyc_$emailKey.$extension');
    if (!await document.exists()) {
      throw StateError(
        'The registration link was opened on a device without the selected KYC '
        'document. Return to the device where you registered and open the link there.',
      );
    }
    final bytes = await document.readAsBytes();
    if (bytes.isEmpty) {
      throw StateError(
        'The saved KYC document is empty. Please register again.',
      );
    }

    final safeName = documentName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final objectPath =
        '${user.id}/${DateTime.now().toUtc().microsecondsSinceEpoch}_$safeName';
    await _client.storage
        .from(SupabaseConfig.kycBucket)
        .uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(
            contentType: switch ((documentName.split('.').last).toLowerCase()) {
              'jpg' || 'jpeg' => 'image/jpeg',
              'png' => 'image/png',
              'pdf' => 'application/pdf',
              _ => 'application/octet-stream',
            },
          ),
        );

    Map<String, dynamic> data;
    try {
      data = await _client
          .from('users')
          .insert({
            'id': user.id,
            'email': email,
            'role': role,
            'full_name': fullName,
            'nim': metadata['nim'],
            'kyc_document_url': objectPath,
            'is_approved': false,
          })
          .select('id,email,role,full_name,nim,kyc_document_url,is_approved')
          .single();
    } on PostgrestException {
      await _client.storage.from(SupabaseConfig.kycBucket).remove([objectPath]);
      rethrow;
    }
    await document.delete();
    return AuthProfile.fromJson(data);
  }

  Future<void> _savePendingDocument(RegistrationDraft registration) async {
    final bytes = await registration.document.readAsBytes();
    if (bytes.isEmpty) {
      throw StateError(
        'The selected KYC document could not be read. Select it again.',
      );
    }

    final directory = await getApplicationSupportDirectory();
    final emailKey = base64Url.encode(
      utf8.encode(registration.email.toLowerCase()),
    );
    final extension = registration.document.extension ?? 'document';
    final pendingFile = File(
      '${directory.path}/pending_kyc_$emailKey.$extension',
    );
    await pendingFile.writeAsBytes(bytes, flush: true);
  }
}
