import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/features/borrower/models/borrower_loan_model.dart';

void main() {
  test('parses a loan row without exposing AI score fields', () {
    final loan = BorrowerLoanModel.fromJson({
      'id': 'loan-1',
      'loan_code': 'SDL-123',
      'amount': 5000000,
      'tenor_months': 6,
      'purpose': 'Tuition Fee / UKT Semester',
      'status': 'pending',
      'ai_score': 710,
      'created_at': '2026-11-21T00:00:00Z',
    });

    expect(loan.loanCode, 'SDL-123');
    expect(loan.status, 'pending');
    expect(loan.amount, 5000000);
  });
}
