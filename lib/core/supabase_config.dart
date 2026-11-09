import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  SupabaseConfig._();

  static const url = String.fromEnvironment('SUPABASE_URL');
  static const publishableKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const authRedirectUrl = String.fromEnvironment(
    'SUPABASE_AUTH_REDIRECT_URL',
    defaultValue: 'sodalis://auth-callback/auth-callback',
  );
  static const passwordRecoveryRedirectUrl = String.fromEnvironment(
    'SUPABASE_PASSWORD_RECOVERY_REDIRECT_URL',
    defaultValue: 'sodalis://auth-callback/password-recovery',
  );
  static const kycBucket = String.fromEnvironment(
    'SUPABASE_KYC_BUCKET',
    defaultValue: 'kyc-documents',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) return;
    await Supabase.initialize(url: url, publishableKey: publishableKey);
  }
}
