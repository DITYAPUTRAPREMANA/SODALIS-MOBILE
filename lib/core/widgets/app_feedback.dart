import 'package:flutter/material.dart';

void showInfo(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}

void showComingSoon(BuildContext context) =>
    showInfo(context, 'Halaman ini belum tersedia di desain.');
