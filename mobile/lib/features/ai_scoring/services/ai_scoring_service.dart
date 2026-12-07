import 'package:dio/dio.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/features/ai_scoring/models/ai_scoring_model.dart';

class AiScoringService {
  AiScoringService._();

  static final instance = AiScoringService._();

  Dio? _client;

  Dio get _dio {
    if (_client case final client?) return client;

    final configuredUrl = SupabaseConfig.aiScoringBaseUrl.trim();
    final uri = Uri.tryParse(configuredUrl);
    if (uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw StateError(
        'AI_SCORING_BASE_URL must be an HTTP(S) origin without a path.',
      );
    }

    return _client = Dio(
      BaseOptions(
        baseUrl: uri.replace(path: '').toString(),
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: const {
          'Accept': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );
  }

  Future<AiScoringResponse> predict(AiScoringRequest request) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/predict',
      data: request.toJson(),
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('AI model returned an empty response.');
    }
    return AiScoringResponse.fromJson(data);
  }

  static String userMessage(DioException error) {
    final data = error.response?.data;
    if (data is Map) {
      final detail = data['detail'] ?? data['message'];
      if (detail is String && detail.trim().isNotEmpty) return detail.trim();
    }
    return 'Tidak dapat menghubungi model AI. Periksa server model dan URL ngrok.';
  }
}
