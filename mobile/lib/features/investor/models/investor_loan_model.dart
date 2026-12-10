class InvestorLoanModel {
  const InvestorLoanModel({
    required this.id,
    required this.loanCode,
    required this.borrowerAlias,
    this.borrowerName = '',
    required this.major,
    required this.amount,
    required this.tenorMonths,
    required this.monthlyInstallment,
    required this.purpose,
    required this.status,
    required this.aiScore,
  });

  final String id;
  final String loanCode;
  final String borrowerAlias;
  final String borrowerName;
  final String major;
  final int amount;
  final int tenorMonths;
  final int monthlyInstallment;
  final String purpose;
  final String status;
  final int aiScore;

  factory InvestorLoanModel.fromJson(Map<String, dynamic> json) {
    final loanCode = _requiredString(json, 'loan_code');
    return InvestorLoanModel(
      id: _requiredString(json, 'id'),
      loanCode: loanCode,
      borrowerAlias: 'Applicant ${loanCode.split('-').last}',
      borrowerName: (json['borrower_name'] as String?)?.trim() ?? '',
      major: _requiredString(json, 'major'),
      amount: _requiredInt(json, 'amount'),
      tenorMonths: _requiredInt(json, 'tenor_months'),
      monthlyInstallment: _requiredInt(json, 'monthly_installment'),
      purpose: _requiredString(json, 'purpose'),
      status: _requiredString(json, 'status'),
      aiScore: _requiredInt(json, 'ai_score'),
    );
  }
}

String _requiredString(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Supabase row is missing a valid "$key" field.');
}

int _requiredInt(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value is int) return value;
  if (value is num) return value.toInt();
  throw FormatException('Supabase row is missing a valid "$key" field.');
}
