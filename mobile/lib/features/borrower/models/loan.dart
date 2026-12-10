class Loan {
  const Loan({
    required this.id,
    required this.borrowerId,
    required this.loanCode,
    required this.borrowerName,
    required this.major,
    required this.amount,
    required this.tenorMonths,
    this.monthlyInterestRate = 0.02,
    required this.interestAmount,
    required this.totalAmount,
    required this.monthlyInstallment,
    required this.purpose,
    this.homeOwnership = 'Family Owned',
    this.parentJob = 'Private Corporate Employee',
    this.residenceType = 'Permanent Residence (Rumah Sendiri)',
    this.previousLoan = false,
    this.workingStudent = true,
    this.paymentHistoryMonths = 12,
    this.parentalIncome = 7500000,
    this.sks = 21,
    this.attendance = 96.0,
    this.gpa = 3.78,
    this.dependents = 2,
    this.aiScore = 745,
    this.riskTier = 'TIER 1 • LOW RISK',
    this.status = 'pending',
    this.fundedAmount = 0,
    this.repaidAmount = 0,
    this.repaidInstallments = 0,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String borrowerId;
  final String loanCode;
  final String borrowerName;
  final String major;
  final int amount;
  final int tenorMonths;
  final double monthlyInterestRate;
  final int interestAmount;
  final int totalAmount;
  final int monthlyInstallment;
  final String purpose;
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
  final int aiScore;
  final String riskTier;
  final String status;
  final int fundedAmount;
  final int repaidAmount;
  final int repaidInstallments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPending =>
      status == 'pending' ||
      status == 'under_review' ||
      status == 'approved' ||
      status == 'approved_disburse';
  bool get isFunded => status == 'funded';
  bool get isActive => status == 'active';
  bool get isPaid => status == 'paid';

  double get progress {
    if (totalAmount <= 0) return 0.0;
    if (isActive) {
      return (repaidAmount / totalAmount).clamp(0.0, 1.0);
    }
    if (isPaid) return 1.0;
    return (fundedAmount / amount).clamp(0.0, 1.0);
  }

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id']?.toString() ?? '',
      borrowerId: json['borrower_id']?.toString() ?? '',
      loanCode:
          json['loan_code'] as String? ??
          'LN-${DateTime.now().millisecondsSinceEpoch}',
      borrowerName: json['borrower_name'] as String? ?? 'Aditya Pratama Putra',
      major: json['major'] as String? ?? 'Computer Science',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      tenorMonths: (json['tenor_months'] as num?)?.toInt() ?? 6,
      monthlyInterestRate:
          (json['monthly_interest_rate'] as num?)?.toDouble() ?? 0.02,
      interestAmount: (json['interest_amount'] as num?)?.toInt() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toInt() ?? 0,
      monthlyInstallment: (json['monthly_installment'] as num?)?.toInt() ?? 0,
      purpose: json['purpose'] as String? ?? 'Tuition Fee / UKT Semester',
      homeOwnership: json['home_ownership'] as String? ?? 'Family Owned',
      parentJob: json['parent_job'] as String? ?? 'Private Corporate Employee',
      residenceType:
          json['residence_type'] as String? ??
          'Permanent Residence (Rumah Sendiri)',
      previousLoan: json['previous_loan'] as bool? ?? false,
      workingStudent: json['working_student'] as bool? ?? true,
      paymentHistoryMonths:
          (json['payment_history_months'] as num?)?.toInt() ?? 12,
      parentalIncome: (json['parental_income'] as num?)?.toInt() ?? 7500000,
      sks: (json['sks'] as num?)?.toInt() ?? 21,
      attendance: (json['attendance'] as num?)?.toDouble() ?? 96.0,
      gpa: (json['gpa'] as num?)?.toDouble() ?? 3.78,
      dependents: (json['dependents'] as num?)?.toInt() ?? 2,
      aiScore: (json['ai_score'] as num?)?.toInt() ?? 745,
      riskTier: json['risk_tier'] as String? ?? 'TIER 1 • LOW RISK',
      status: json['status'] as String? ?? 'pending',
      fundedAmount: (json['funded_amount'] as num?)?.toInt() ?? 0,
      repaidAmount: (json['repaid_amount'] as num?)?.toInt() ?? 0,
      repaidInstallments: (json['repaid_installments'] as num?)?.toInt() ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'borrower_id': borrowerId,
      'loan_code': loanCode,
      'borrower_name': borrowerName,
      'major': major,
      'amount': amount,
      'tenor_months': tenorMonths,
      'monthly_interest_rate': monthlyInterestRate,
      'interest_amount': interestAmount,
      'total_amount': totalAmount,
      'monthly_installment': monthlyInstallment,
      'purpose': purpose,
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
      'ai_score': aiScore,
      'risk_tier': riskTier,
      'status': status,
      'funded_amount': fundedAmount,
      'repaid_amount': repaidAmount,
      'repaid_installments': repaidInstallments,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Loan copyWith({
    String? id,
    String? borrowerId,
    String? loanCode,
    String? borrowerName,
    String? major,
    int? amount,
    int? tenorMonths,
    double? monthlyInterestRate,
    int? interestAmount,
    int? totalAmount,
    int? monthlyInstallment,
    String? purpose,
    String? homeOwnership,
    String? parentJob,
    String? residenceType,
    bool? previousLoan,
    bool? workingStudent,
    int? paymentHistoryMonths,
    int? parentalIncome,
    int? sks,
    double? attendance,
    double? gpa,
    int? dependents,
    int? aiScore,
    String? riskTier,
    String? status,
    int? fundedAmount,
    int? repaidAmount,
    int? repaidInstallments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Loan(
      id: id ?? this.id,
      borrowerId: borrowerId ?? this.borrowerId,
      loanCode: loanCode ?? this.loanCode,
      borrowerName: borrowerName ?? this.borrowerName,
      major: major ?? this.major,
      amount: amount ?? this.amount,
      tenorMonths: tenorMonths ?? this.tenorMonths,
      monthlyInterestRate: monthlyInterestRate ?? this.monthlyInterestRate,
      interestAmount: interestAmount ?? this.interestAmount,
      totalAmount: totalAmount ?? this.totalAmount,
      monthlyInstallment: monthlyInstallment ?? this.monthlyInstallment,
      purpose: purpose ?? this.purpose,
      homeOwnership: homeOwnership ?? this.homeOwnership,
      parentJob: parentJob ?? this.parentJob,
      residenceType: residenceType ?? this.residenceType,
      previousLoan: previousLoan ?? this.previousLoan,
      workingStudent: workingStudent ?? this.workingStudent,
      paymentHistoryMonths: paymentHistoryMonths ?? this.paymentHistoryMonths,
      parentalIncome: parentalIncome ?? this.parentalIncome,
      sks: sks ?? this.sks,
      attendance: attendance ?? this.attendance,
      gpa: gpa ?? this.gpa,
      dependents: dependents ?? this.dependents,
      aiScore: aiScore ?? this.aiScore,
      riskTier: riskTier ?? this.riskTier,
      status: status ?? this.status,
      fundedAmount: fundedAmount ?? this.fundedAmount,
      repaidAmount: repaidAmount ?? this.repaidAmount,
      repaidInstallments: repaidInstallments ?? this.repaidInstallments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
