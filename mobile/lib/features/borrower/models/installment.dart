class Installment {
  const Installment({
    required this.id,
    required this.loanId,
    required this.installmentNumber,
    required this.totalInstallments,
    required this.amount,
    required this.principalAmount,
    required this.serviceFee,
    this.lateFeeAmount = 0,
    required this.dueDate,
    this.paidDate,
    this.status = 'pending',
    this.note,
    this.tag = 'Scheduled',
    this.paymentMethod,
    this.vaNumber = '',
    this.transactionId,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String loanId;
  final int installmentNumber;
  final int totalInstallments;
  final int amount;
  final int principalAmount;
  final int serviceFee;
  final int lateFeeAmount;
  final DateTime dueDate;
  final DateTime? paidDate;
  final String status;
  final String? note;
  final String tag;
  final String? paymentMethod;
  final String vaNumber;
  final String? transactionId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPaid => status == 'paid';
  bool get isDueSoon => status == 'due_soon';
  bool get isPending => status == 'pending';
  bool get isOverdue => status == 'overdue';
  bool get hasLateFee => lateFeeAmount > 0;
  int get baseAmount => (amount - lateFeeAmount).clamp(0, amount);

  factory Installment.fromJson(Map<String, dynamic> json) {
    return Installment(
      id: json['id']?.toString() ?? '',
      loanId: json['loan_id']?.toString() ?? '',
      installmentNumber: (json['installment_number'] as num?)?.toInt() ?? 1,
      totalInstallments: (json['total_installments'] as num?)?.toInt() ?? 6,
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      principalAmount: (json['principal_amount'] as num?)?.toInt() ?? 0,
      serviceFee: (json['service_fee'] as num?)?.toInt() ?? 0,
      lateFeeAmount: (json['late_fee_amount'] as num?)?.toInt() ?? 0,
      dueDate: json['due_date'] != null
          ? DateTime.tryParse(json['due_date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      paidDate: json['paid_date'] != null ? DateTime.tryParse(json['paid_date'].toString()) : null,
      status: json['status'] as String? ?? 'pending',
      note: json['note'] as String?,
      tag: json['tag'] as String? ?? 'Scheduled',
      paymentMethod: json['payment_method'] as String?,
      vaNumber: json['va_number'] as String? ?? '',
      transactionId: json['transaction_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'loan_id': loanId,
      'installment_number': installmentNumber,
      'total_installments': totalInstallments,
      'amount': amount,
      'principal_amount': principalAmount,
      'service_fee': serviceFee,
      'due_date': "${dueDate.year.toString().padLeft(4, '0')}-${dueDate.month.toString().padLeft(2, '0')}-${dueDate.day.toString().padLeft(2, '0')}",
      if (paidDate != null) 'paid_date': paidDate!.toIso8601String(),
      'status': status,
      if (note != null) 'note': note,
      'tag': tag,
      if (paymentMethod != null) 'payment_method': paymentMethod,
      'va_number': vaNumber,
      if (transactionId != null) 'transaction_id': transactionId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
    };
  }

  Installment copyWith({
    String? id,
    String? loanId,
    int? installmentNumber,
    int? totalInstallments,
    int? amount,
    int? principalAmount,
    int? serviceFee,
    DateTime? dueDate,
    DateTime? paidDate,
    String? status,
    String? note,
    String? tag,
    String? paymentMethod,
    String? vaNumber,
    String? transactionId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Installment(
      id: id ?? this.id,
      loanId: loanId ?? this.loanId,
      installmentNumber: installmentNumber ?? this.installmentNumber,
      totalInstallments: totalInstallments ?? this.totalInstallments,
      amount: amount ?? this.amount,
      principalAmount: principalAmount ?? this.principalAmount,
      serviceFee: serviceFee ?? this.serviceFee,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      status: status ?? this.status,
      note: note ?? this.note,
      tag: tag ?? this.tag,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      vaNumber: vaNumber ?? this.vaNumber,
      transactionId: transactionId ?? this.transactionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
