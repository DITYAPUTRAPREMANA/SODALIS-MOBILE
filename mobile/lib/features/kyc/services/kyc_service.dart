import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image/image.dart' as img;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';

class KycService {
  KycService._();

  static final instance = KycService._();

  Future<String> uploadDocument({
    required String userId,
    required PlatformFile file,
  }) async {
    final originalBytes = await file.readAsBytes();
    if (originalBytes.isEmpty) {
      throw StateError(
        'The selected KYC document could not be read. Select it again.',
      );
    }

    final extension = (file.extension ?? '').toLowerCase();
    final (bytes, contentType, fileName) = switch (extension) {
      'jpg' || 'jpeg' || 'png' => _compressImage(file.name, originalBytes),
      'pdf' => (
        originalBytes,
        'application/pdf',
        file.name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_'),
      ),
      _ => throw StateError('Select a PDF, JPG, JPEG, or PNG document.'),
    };
    if (bytes.length > 5 * 1024 * 1024) {
      throw StateError(
        'KYC documents must be 5 MB or smaller after processing.',
      );
    }

    final objectPath =
        '$userId/${DateTime.now().toUtc().microsecondsSinceEpoch}_$fileName';

    await Supabase.instance.client.storage
        .from(SupabaseConfig.kycBucket)
        .uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(contentType: contentType),
        );
    return objectPath;
  }

  (Uint8List, String, String) _compressImage(
    String originalName,
    Uint8List bytes,
  ) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw StateError('The selected image could not be decoded.');
    }

    final resized = decoded.width > 2000
        ? img.copyResize(decoded, width: 2000)
        : decoded;
    late Uint8List compressed;
    for (final quality in [85, 75, 65]) {
      compressed = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
      if (compressed.length <= 5 * 1024 * 1024) break;
    }

    final safeBaseName = originalName
        .replaceFirst(RegExp(r'\.[^.]+$'), '')
        .replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return (compressed, 'image/jpeg', '$safeBaseName.jpg');
  }

  Future<void> deleteDocument(String objectPath) async {
    await Supabase.instance.client.storage
        .from(SupabaseConfig.kycBucket)
        .remove([objectPath]);
  }
}
