import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  SupabaseConfig._();

  static const String projectId = 'ceflaoetcsnmhplmsfva';
  static const String region = 'ap-northeast-1';
  static const String supabaseUrl = 'https://ceflaoetcsnmhplmsfva.supabase.co';

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_2HcVXgDfKYU-Got2IjB0jw_O6PU3XhW',
  );

  static const String url = supabaseUrl;
  static const String publishableKey = supabaseAnonKey;
  static const String kycBucket = String.fromEnvironment(
    'SUPABASE_KYC_BUCKET',
    defaultValue: 'kyc-documents',
  );

  static bool get isConfigured =>
      supabaseAnonKey.isNotEmpty && !supabaseAnonKey.contains('placeholder');

  static Future<void> initialize() async {
    try {
      // ignore: deprecated_member_use
      await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
      debugPrint('[Supabase] Berhasil terhubung ke: $supabaseUrl');
    } catch (e) {
      debugPrint('[Supabase] Peringatan: Inisialisasi Supabase: $e');
    }
  }

  static SupabaseClient? get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }
}
