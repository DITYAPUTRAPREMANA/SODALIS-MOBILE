import 'package:myapp/features/borrower/models/loan.dart';

const double kInvestorInterestShare = 0.5;

const int kMinFundingAmount = 100000;

DateTime? _parseDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

class InvestorProfile {
  const InvestorProfile({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    this.phone,
    this.investorType = 'Individual',
    this.bankName,
    this.bankAccount,
    this.totalInvested = 0,
    this.totalReturn = 0,
    this.isVerified = false,
  });

  final String id;
  final String? userId;
  final String fullName;
  final String email;
  final String? phone;
  final String investorType;
  final String? bankName;
  final String? bankAccount;
  final int totalInvested;
  final int totalReturn;
  final bool isVerified;

  factory InvestorProfile.fromJson(Map<String, dynamic> json) {
    return InvestorProfile(
      id: json['id']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      investorType: json['investor_type'] as String? ?? 'Individual',
      bankName: json['bank_name'] as String?,
      bankAccount: json['bank_account'] as String?,
      totalInvested: (json['total_invested'] as num?)?.toInt() ?? 0,
      totalReturn: (json['total_return'] as num?)?.toInt() ?? 0,
      isVerified: json['is_verified'] as bool? ?? false,
    );
  }
}

class MarketplaceLoan {
  const MarketplaceLoan({required this.loan, this.university, this.semester});

  final Loan loan;
  final String? university;
  final int? semester;

  int get remaining => (loan.amount - loan.fundedAmount).clamp(0, loan.amount);
  bool get isOpen => loan.isPending && remaining > 0;
  double get fundedRatio =>
      loan.amount > 0 ? (loan.fundedAmount / loan.amount).clamp(0.0, 1.0) : 0;

  double get investorApr =>
      loan.monthlyInterestRate * 12 * 100 * kInvestorInterestShare;

  String get displayName {
    final code = loan.loanCode;
    final tail = code.length > 4 ? code.substring(code.length - 4) : code;
    return 'Borrower #$tail';
  }

  String get initials {
    final parts = loan.borrowerName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts[1][0] : ''))
        .toUpperCase();
  }

  String get campusLine {
    final parts = <String>[
      loan.major,
      if (university != null && university!.isNotEmpty) university!,
      if (semester != null) 'Sem $semester',
    ];
    return parts.join(' • ');
  }

  factory MarketplaceLoan.fromJson(Map<String, dynamic> json) {
    final bp = json['borrower_profiles'];
    return MarketplaceLoan(
      loan: Loan.fromJson(json),
      university: bp is Map ? bp['university'] as String? : null,
      semester: bp is Map ? (bp['semester'] as num?)?.toInt() : null,
    );
  }
}

class Investment {
  const Investment({
    required this.id,
    required this.investorId,
    required this.loanId,
    required this.code,
    required this.amount,
    required this.investorShare,
    required this.annualYieldRate,
    required this.status,
    required this.returnedAmount,
    this.createdAt,
    this.loan,
  });

  final String id;
  final String investorId;
  final String loanId;
  final String code;
  final int amount;
  final double investorShare;
  final double annualYieldRate;
  final String status;
  final int returnedAmount;
  final DateTime? createdAt;
  final MarketplaceLoan? loan;

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';

  double get fraction {
    final l = loan?.loan;
    if (l == null) return 0;
    final base = l.fundedAmount > 0 ? l.fundedAmount : l.amount;
    return base > 0 ? (amount / base).clamp(0.0, 1.0) : 0;
  }

  int get expectedMonthlyReturn {
    final l = loan?.loan;
    if (l == null || l.tenorMonths <= 0) return 0;
    final investorTotal = l.amount + (l.interestAmount * investorShare).round();
    return (investorTotal / l.tenorMonths * fraction).round();
  }

  int get expectedTotalReturn {
    final l = loan?.loan;
    if (l == null) return amount;
    return ((l.amount + l.interestAmount * investorShare) * fraction).round();
  }

  factory Investment.fromJson(Map<String, dynamic> json) {
    final loanJson = json['loans'];
    return Investment(
      id: json['id']?.toString() ?? '',
      investorId: json['investor_id']?.toString() ?? '',
      loanId: json['loan_id']?.toString() ?? '',
      code: json['investment_code'] as String? ?? '',
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      investorShare:
          (json['investor_share'] as num?)?.toDouble() ??
          kInvestorInterestShare,
      annualYieldRate: (json['annual_yield_rate'] as num?)?.toDouble() ?? 0,
      status: json['status'] as String? ?? 'active',
      returnedAmount: (json['returned_amount'] as num?)?.toInt() ?? 0,
      createdAt: _parseDate(json['created_at']),
      loan: loanJson is Map
          ? MarketplaceLoan.fromJson(Map<String, dynamic>.from(loanJson))
          : null,
    );
  }
}

class InvestorReturn {
  const InvestorReturn({
    required this.id,
    required this.investmentId,
    required this.loanId,
    required this.installmentNumber,
    required this.amount,
    required this.principalAmount,
    required this.yieldAmount,
    this.receivedAt,
  });

  final String id;
  final String investmentId;
  final String loanId;
  final int installmentNumber;
  final int amount;
  final int principalAmount;
  final int yieldAmount;
  final DateTime? receivedAt;

  factory InvestorReturn.fromJson(Map<String, dynamic> json) {
    return InvestorReturn(
      id: json['id']?.toString() ?? '',
      investmentId: json['investment_id']?.toString() ?? '',
      loanId: json['loan_id']?.toString() ?? '',
      installmentNumber: (json['installment_number'] as num?)?.toInt() ?? 0,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      principalAmount: (json['principal_amount'] as num?)?.toInt() ?? 0,
      yieldAmount: (json['yield_amount'] as num?)?.toInt() ?? 0,
      receivedAt: _parseDate(json['received_at']),
    );
  }
}
