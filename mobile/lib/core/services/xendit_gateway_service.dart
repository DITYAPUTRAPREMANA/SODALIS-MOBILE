import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';

DateTime? _parseDate(dynamic v) =>
    v == null ? null : DateTime.tryParse(v.toString())?.toLocal();

int _toInt(dynamic v) => (v as num?)?.toInt() ?? 0;

class XenditPayment {
  const XenditPayment({
    required this.id,
    required this.installmentId,
    required this.loanId,
    required this.externalId,
    required this.channel,
    this.paymentMethod,
    this.vaNumber,
    this.qrString,
    this.invoiceUrl,
    required this.principalAndInterestAmount,
    required this.lateFeeAmount,
    required this.amount,
    required this.status,
    this.expiresAt,
    this.paidAt,
    this.createdAt,
  });

  final String id;
  final String installmentId;
  final String loanId;
  final String externalId;
  final String channel;
  final String? paymentMethod;
  final String? vaNumber;
  final String? qrString;
  final String? invoiceUrl;
  final int principalAndInterestAmount;
  final int lateFeeAmount;
  final int amount;
  final String status;
  final DateTime? expiresAt;
  final DateTime? paidAt;
  final DateTime? createdAt;

  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isPaid => status.toUpperCase() == 'PAID';
  bool get isExpired =>
      status.toUpperCase() == 'EXPIRED' ||
      (expiresAt != null && expiresAt!.isBefore(DateTime.now()));

  factory XenditPayment.fromJson(Map<String, dynamic> json) {
    return XenditPayment(
      id: json['id']?.toString() ?? '',
      installmentId: json['installment_id']?.toString() ?? '',
      loanId: json['loan_id']?.toString() ?? '',
      externalId: json['external_id']?.toString() ?? '',
      channel: json['channel']?.toString() ?? 'BNI',
      paymentMethod: json['payment_method']?.toString(),
      vaNumber: json['va_number']?.toString(),
      qrString: json['qr_string']?.toString(),
      invoiceUrl: json['invoice_url']?.toString(),
      principalAndInterestAmount: _toInt(
        json['principal_and_interest_amount'],
      ),
      lateFeeAmount: _toInt(json['late_fee_amount']),
      amount: _toInt(json['amount']),
      status: json['status']?.toString() ?? 'PENDING',
      expiresAt: _parseDate(json['expires_at']),
      paidAt: _parseDate(json['paid_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class LoanDisbursement {
  const LoanDisbursement({
    required this.id,
    required this.loanId,
    required this.amount,
    required this.bankCode,
    required this.accountNumber,
    required this.accountName,
    required this.status,
    this.failureCode,
    this.disbursedAt,
    this.createdAt,
  });

  final String id;
  final String loanId;
  final int amount;
  final String bankCode;
  final String accountNumber;
  final String accountName;
  final String status;
  final String? failureCode;
  final DateTime? disbursedAt;
  final DateTime? createdAt;

  bool get isSucceeded => status.toUpperCase() == 'SUCCEEDED';
  bool get isFailed => status.toUpperCase() == 'FAILED';

  factory LoanDisbursement.fromJson(Map<String, dynamic> json) {
    return LoanDisbursement(
      id: json['id']?.toString() ?? '',
      loanId: json['loan_id']?.toString() ?? '',
      amount: _toInt(json['amount']),
      bankCode: json['bank_code']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
      accountName: json['account_name']?.toString() ?? '',
      status: json['status']?.toString() ?? 'REQUESTED',
      failureCode: json['failure_code']?.toString(),
      disbursedAt: _parseDate(json['disbursed_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.investorId,
    required this.entryType,
    required this.amount,
    this.loanId,
    this.paymentId,
    this.payoutId,
    this.description,
    this.createdAt,
  });

  final String id;
  final String investorId;
  final String entryType;
  final int amount;
  final String? loanId;
  final String? paymentId;
  final String? payoutId;
  final String? description;
  final DateTime? createdAt;

  bool get isCredit => amount >= 0;

  factory LedgerEntry.fromJson(Map<String, dynamic> json) {
    return LedgerEntry(
      id: json['id']?.toString() ?? '',
      investorId: json['investor_id']?.toString() ?? '',
      entryType: json['entry_type']?.toString() ?? '',
      amount: _toInt(json['amount']),
      loanId: json['loan_id']?.toString(),
      paymentId: json['payment_id']?.toString(),
      payoutId: json['payout_id']?.toString(),
      description: json['description']?.toString(),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class InvestorPayout {
  const InvestorPayout({
    required this.id,
    required this.investorId,
    required this.idempotencyKey,
    required this.amount,
    required this.bankCode,
    required this.accountNumber,
    required this.accountName,
    required this.status,
    this.xenditId,
    this.failureCode,
    this.completedAt,
    this.createdAt,
  });

  final String id;
  final String investorId;
  final String idempotencyKey;
  final int amount;
  final String bankCode;
  final String accountNumber;
  final String accountName;
  final String status;
  final String? xenditId;
  final String? failureCode;
  final DateTime? completedAt;
  final DateTime? createdAt;

  bool get isSucceeded => status.toUpperCase() == 'SUCCEEDED';
  bool get isFailed => status.toUpperCase() == 'FAILED';

  factory InvestorPayout.fromJson(Map<String, dynamic> json) {
    return InvestorPayout(
      id: json['id']?.toString() ?? '',
      investorId: json['investor_id']?.toString() ?? '',
      idempotencyKey: json['idempotency_key']?.toString() ?? '',
      amount: _toInt(json['amount']),
      bankCode: json['bank_code']?.toString() ?? '',
      accountNumber: json['account_number']?.toString() ?? '',
      accountName: json['account_name']?.toString() ?? '',
      status: json['status']?.toString() ?? 'REQUESTED',
      xenditId: json['xendit_id']?.toString(),
      failureCode: json['failure_code']?.toString(),
      completedAt: _parseDate(json['completed_at']),
      createdAt: _parseDate(json['created_at']),
    );
  }
}

class XenditGatewayService {
  XenditGatewayService._();

  static final instance = XenditGatewayService._();

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Supabase belum dikonfigurasi. Pastikan SUPABASE_URL dan SUPABASE_ANON_KEY diset.',
      );
    }
    return Supabase.instance.client;
  }

  String _extractFunctionError(FunctionException error) {
    final details = error.details;
    if (details is Map && details['error'] != null) {
      return details['error'].toString();
    }
    if (details is String && details.trim().isNotEmpty) {
      return details;
    }
    return error.reasonPhrase ?? 'Gagal memanggil Edge Function (${error.status}).';
  }

  Future<XenditPayment> createInstallmentPayment({
    required String installmentId,
    required String channel,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'create-payment',
        body: {'installment_id': installmentId, 'channel': channel},
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      if (data['error'] != null) {
        throw StateError(data['error'].toString());
      }
      final paymentMap = Map<String, dynamic>.from(data['payment'] as Map);
      return XenditPayment.fromJson(paymentMap);
    } on FunctionException catch (error) {
      throw StateError(_extractFunctionError(error));
    }
  }

  Future<XenditPayment?> getLatestPaymentForInstallment(
    String installmentId,
  ) async {
    final row = await _client
        .from('payments')
        .select(
          'id,installment_id,loan_id,external_id,channel,payment_method,'
          'va_number,qr_string,invoice_url,principal_and_interest_amount,'
          'late_fee_amount,amount,status,expires_at,paid_at,created_at',
        )
        .eq('installment_id', installmentId)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (row == null) return null;
    return XenditPayment.fromJson(Map<String, dynamic>.from(row));
  }

  Future<LoanDisbursement> triggerDisbursement(String loanId) async {
    try {
      final response = await _client.functions.invoke(
        'create-disbursement',
        body: {'loan_id': loanId},
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      if (data['error'] != null) {
        throw StateError(data['error'].toString());
      }
      final disbMap = Map<String, dynamic>.from(data['disbursement'] as Map);
      return LoanDisbursement.fromJson(disbMap);
    } on FunctionException catch (error) {
      throw StateError(_extractFunctionError(error));
    }
  }

  Future<LoanDisbursement?> getLoanDisbursement(String loanId) async {
    final row = await _client
        .from('disbursements')
        .select(
          'id,loan_id,amount,bank_code,account_number,account_name,status,'
          'failure_code,disbursed_at,created_at',
        )
        .eq('loan_id', loanId)
        .maybeSingle();

    if (row == null) return null;
    return LoanDisbursement.fromJson(Map<String, dynamic>.from(row));
  }

  Future<int> getInvestorAvailableBalance() async {
    final user = _client.auth.currentUser;
    if (user == null) return 0;

    final profile = await _client
        .from('investor_profiles')
        .select('id')
        .eq('user_id', user.id)
        .maybeSingle();
    if (profile == null) return 0;

    final balanceRow = await _client
        .from('investor_balances')
        .select('available_balance')
        .eq('investor_id', profile['id'])
        .maybeSingle();

    return _toInt(balanceRow?['available_balance']);
  }

  Future<List<LedgerEntry>> getInvestorLedgerEntries() async {
    final user = _client.auth.currentUser;
    if (user == null) return const [];

    final profile = await _client
        .from('investor_profiles')
        .select('id')
        .eq('user_id', user.id)
        .maybeSingle();
    if (profile == null) return const [];

    final rows = await _client
        .from('ledger_entries')
        .select(
          'id,investor_id,loan_id,payment_id,payout_id,entry_type,'
          'amount,description,created_at',
        )
        .eq('investor_id', profile['id'])
        .order('created_at', ascending: false);

    return rows
        .map((row) => LedgerEntry.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<List<InvestorPayout>> getInvestorPayouts() async {
    final user = _client.auth.currentUser;
    if (user == null) return const [];

    final profile = await _client
        .from('investor_profiles')
        .select('id')
        .eq('user_id', user.id)
        .maybeSingle();
    if (profile == null) return const [];

    final rows = await _client
        .from('payouts')
        .select(
          'id,investor_id,xendit_id,idempotency_key,amount,bank_code,'
          'account_number,account_name,status,failure_code,completed_at,created_at',
        )
        .eq('investor_id', profile['id'])
        .order('created_at', ascending: false);

    return rows
        .map((row) => InvestorPayout.fromJson(Map<String, dynamic>.from(row)))
        .toList(growable: false);
  }

  Future<InvestorPayout> requestInvestorPayout({
    required int amount,
    String? idempotencyKey,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'create-payout',
        body: {
          'amount': amount,
          if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
        },
      );
      final data = Map<String, dynamic>.from(response.data as Map);
      if (data['error'] != null) {
        throw StateError(data['error'].toString());
      }
      final payoutMap = Map<String, dynamic>.from(data['payout'] as Map);
      return InvestorPayout.fromJson(payoutMap);
    } on FunctionException catch (error) {
      throw StateError(_extractFunctionError(error));
    }
  }
}
