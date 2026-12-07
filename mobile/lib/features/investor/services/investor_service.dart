import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/features/investor/models/investor_loan_model.dart';

class InvestorService {
  InvestorService._();

  static final instance = InvestorService._();

  static const _loanColumns =
      'id,loan_code,major,amount,tenor_months,monthly_installment,'
      'purpose,status,ai_score';

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Supabase is not configured. Pass SUPABASE_URL and '
        'SUPABASE_ANON_KEY with --dart-define.',
      );
    }
    return Supabase.instance.client;
  }

  Future<List<InvestorLoanModel>> getMarketplaceLoans() async {
    await _requireInvestor();
    final rows = await _client
        .from('loans')
        .select(_loanColumns)
        .eq('status', 'pending')
        .not('ai_score', 'is', null)
        .order('created_at', ascending: false);

    return rows
        .map(
          (row) => InvestorLoanModel.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList(growable: false);
  }

  Future<InvestorLoanModel> getLoanDetails(String loanId) async {
    await _requireInvestor();
    final row = await _client
        .from('loans')
        .select(_loanColumns)
        .eq('id', loanId)
        .not('ai_score', 'is', null)
        .maybeSingle();

    if (row == null) {
      throw StateError('Scored loan application was not found.');
    }
    return InvestorLoanModel.fromJson(row);
  }

  Future<void> _requireInvestor() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Sign in as an investor to view the marketplace.');
    }

    final account = await _client
        .from('users')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();
    if (account?['role'] != 'investor') {
      throw StateError('Only investor accounts can view the marketplace.');
    }
  }
}
