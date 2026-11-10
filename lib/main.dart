import 'package:flutter/material.dart';

import 'package:myapp/core/network/supabase_config.dart';
import 'package:myapp/core/theme/app_theme.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  await BorrowerService.instance.init();
  runApp(const SodalisApp());
}

class SodalisApp extends StatelessWidget {
  const SodalisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Sodalis',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
