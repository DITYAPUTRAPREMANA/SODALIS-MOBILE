import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/features/investor/models/investor_loan_model.dart';
import 'package:myapp/features/investor/models/investor_models.dart';

class InvestorService {
  InvestorService._();

  static final instance = InvestorService._();

  static const _loanColumns =
      'id,loan_code,borrower_name,major,amount,funded_amount,tenor_months,'
      'monthly_installment,purpose,status,ai_score';

  static const _fundingLoanColumns =
      'id,borrower_id,loan_code,borrower_name,major,amount,tenor_months,'
      'monthly_interest_rate,interest_amount,total_amount,'
      'monthly_installment,purpose,home_ownership,parent_job,'
      'residence_type,previous_loan,working_student,'
      'payment_history_months,parental_income,sks,attendance,gpa,'
      'dependents,ai_score,risk_tier,status,funded_amount,repaid_amount,'
      'repaid_installments,created_at,updated_at';

  static const openMarketplaceStatuses = [
    'pending',
    'under_review',
    'approved',
    'approved_disburse',
  ];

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
        .inFilter('status', openMarketplaceStatuses)
        .not('ai_score', 'is', null)
        .order('created_at', ascending: false);

    return rows
        .where((row) {
          final amount = (row['amount'] as num?)?.toInt() ?? 0;
          final funded = (row['funded_amount'] as num?)?.toInt() ?? 0;
          return amount > 0 && funded < amount;
        })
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
    return InvestorLoanModel.fromJson(Map<String, dynamic>.from(row));
  }

  Future<MarketplaceLoan> getFundingLoan(String loanId) async {
    await _requireInvestor();
    final row = await _client
        .from('loans')
        .select(_fundingLoanColumns)
        .eq('id', loanId)
        .not('ai_score', 'is', null)
        .maybeSingle();

    if (row == null) {
      throw StateError('Scored loan application was not found.');
    }
    return MarketplaceLoan.fromJson(Map<String, dynamic>.from(row));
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
