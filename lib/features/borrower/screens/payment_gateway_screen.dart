import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';

/// Placeholder: di Figma halaman ini baru berisi judul "Midtrans Payment Gateway UI".
class PaymentGatewayScreen extends StatelessWidget {
  const PaymentGatewayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TitleTopBar('Payment Gateway'),
            Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Midtrans Payment Gateway UI\n(belum didesain)',
                    textAlign: TextAlign.center,
                    style: AppText.body,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
