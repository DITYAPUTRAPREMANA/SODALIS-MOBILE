import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  SupabaseConfig._();

  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ceflaoetcsnmhplmsfva.supabase.co',
  );
  static const publishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_2HcVXgDfKYU-Got2IjB0jw_O6PU3XhW',
  );
  static const aiScoringBaseUrl = String.fromEnvironment('AI_SCORING_BASE_URL');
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
