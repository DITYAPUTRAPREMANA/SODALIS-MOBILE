class BorrowerLoanApplication {
  const BorrowerLoanApplication({
    required this.amount,
    required this.tenorMonths,
    required this.purpose,
    required this.major,
    required this.homeOwnership,
    required this.parentJob,
    required this.residenceType,
    required this.previousLoan,
    required this.workingStudent,
    required this.paymentHistoryMonths,
    required this.parentalIncome,
    required this.sks,
    required this.attendance,
    required this.gpa,
    required this.dependents,
  });

  final int amount;
  final int tenorMonths;
  final String purpose;
  final String major;
  final String homeOwnership;
  final String parentJob;
  final String residenceType;
  final bool previousLoan;
  final bool workingStudent;
  final int paymentHistoryMonths;
  final int parentalIncome;
  final int sks;
  final double attendance;
  final double gpa;
  final int dependents;

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'tenor_months': tenorMonths,
    'purpose': purpose,
    'major': major,
    'home_ownership': homeOwnership,
    'parent_job': parentJob,
    'residence_type': residenceType,
    'previous_loan': previousLoan,
    'working_student': workingStudent,
    'payment_history_months': paymentHistoryMonths,
    'parental_income': parentalIncome,
    'sks': sks,
    'attendance': attendance,
    'gpa': gpa,
    'dependents': dependents,
  };
}

/// Borrower-facing loan data. Deliberately excludes AI score fields.
class BorrowerLoanModel {
  const BorrowerLoanModel({
    required this.id,
    required this.loanCode,
    required this.amount,
    required this.tenorMonths,
    required this.purpose,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String loanCode;
  final int amount;
  final int tenorMonths;
  final String purpose;
  final String status;
  final DateTime? createdAt;

  factory BorrowerLoanModel.fromJson(Map<String, dynamic> json) {
    return BorrowerLoanModel(
      id: _requiredString(json, 'id'),
      loanCode: _requiredString(json, 'loan_code'),
      amount: _requiredInt(json, 'amount'),
      tenorMonths: _requiredInt(json, 'tenor_months'),
      purpose: _requiredString(json, 'purpose'),
      status: _requiredString(json, 'status'),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('API response is missing a valid "$key" field.');
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('API response is missing a valid "$key" field.');
}
