import 'package:flutter/material.dart';

/// Pesan singkat di bawah layar (SnackBar).
void showInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}

/// Untuk tombol yang halaman tujuannya belum ada di desain Figma.
void showComingSoon(BuildContext context) =>
    showInfo(context, 'Halaman ini belum tersedia di desain.');
