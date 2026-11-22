import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/features/investor/models/investor_loan_model.dart';

void main() {
  test('parses the direct Supabase loan and AI score columns', () {
    final loan = InvestorLoanModel.fromJson({
      'id': 'loan-1',
      'loan_code': 'SDL-123',
      'major': 'Computer Science',
      'amount': 5000000,
      'tenor_months': 6,
      'monthly_installment': 933333,
      'purpose': 'Tuition Fee / UKT Semester',
      'status': 'pending',
      'ai_score': 710,
    });

    expect(loan.borrowerAlias, 'Applicant 123');
    expect(loan.major, 'Computer Science');
    expect(loan.aiScore, 710);
  });
}
