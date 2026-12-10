import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/features/borrower/models/borrower_profile.dart';
import 'package:myapp/features/borrower/models/borrower_loan_model.dart';
import 'package:myapp/features/borrower/models/installment.dart';

class BorrowerService extends ChangeNotifier {
  BorrowerService._();

  static final instance = BorrowerService._();

  static const _loanColumns =
      'id,loan_code,amount,tenor_months,purpose,status,created_at';
  static const _installmentColumns =
      'id,loan_id,installment_number,total_installments,amount,'
      'principal_amount,service_fee,late_fee_amount,due_date,paid_date,status,'
      'note,tag,payment_method,va_number,transaction_id,created_at,updated_at';

  BorrowerProfile _currentProfile = const BorrowerProfile(
    id: '',
    fullName: '',
    email: '',
    phone: '',
    university: '',
    major: '',
    nim: '',
    semester: 0,
    gpa: 0,
    sks: 0,
    attendanceRate: 0,
    aiTrustScore: 0,
    scoreTier: '',
    creditLimit: 0,
    usedLimit: 0,
    isVerified: false,
  );
  List<Installment> _currentInstallments = [];
  bool _isLoadingInstallments = false;
  String? _installmentsError;

  BorrowerProfile get currentProfile => _currentProfile;
  List<Installment> get currentInstallments =>
      List.unmodifiable(_currentInstallments);
  bool get isLoadingInstallments => _isLoadingInstallments;
  String? get installmentsError => _installmentsError;

  SupabaseClient get _client {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
        'Supabase is not configured. Pass SUPABASE_URL and '
        'SUPABASE_ANON_KEY with --dart-define.',
      );
    }
    return Supabase.instance.client;
  }

  Future<BorrowerLoanModel> submitLoanApplication(
    BorrowerLoanApplication application, {
    required double aiScore,
  }) async {
    if (!aiScore.isFinite || aiScore < 300 || aiScore > 850) {
      throw ArgumentError.value(
        aiScore,
        'aiScore',
        'Must be between 300 and 850.',
      );
    }

    final profile = await _borrowerProfile();
    final amount = application.amount;
    final interestAmount = (amount * 0.02 * application.tenorMonths).round();
    final totalAmount = amount + interestAmount;
    final monthlyInstallment = (totalAmount / application.tenorMonths).round();
    final loanCode = 'SDL-${DateTime.now().toUtc().microsecondsSinceEpoch}';

    final roundedScore = aiScore.round();
    final riskTier = roundedScore >= 740
        ? 'TIER 1 • LOW RISK'
        : roundedScore >= 670
        ? 'TIER 2 • MODERATE RISK'
        : 'TIER 3 • HIGH RISK';

    final row = await _client
        .from('loans')
        .insert({
          'id': _newUuidV4(),
          ...application.toJson(),
          'borrower_id': profile['id'],
          'borrower_name': profile['full_name'],
          'loan_code': loanCode,
          'monthly_interest_rate': 0.02,
          'interest_amount': interestAmount,
          'total_amount': totalAmount,
          'monthly_installment': monthlyInstallment,
          'ai_score': roundedScore,
          'risk_tier': riskTier,
          'status': 'pending',
          'funded_amount': 0,
          'repaid_amount': 0,
          'repaid_installments': 0,
        })
        .select(_loanColumns)
        .single();

    return BorrowerLoanModel.fromJson(row);
  }

  String _newUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  Future<List<BorrowerLoanModel>> getMyLoans() async {
    final profile = await _borrowerProfile();
    final rows = await _client
        .from('loans')
        .select(_loanColumns)
        .eq('borrower_id', profile['id'])
        .order('created_at', ascending: false);

    return rows
        .map(
          (row) => BorrowerLoanModel.fromJson(Map<String, dynamic>.from(row)),
        )
        .toList(growable: false);
  }

  Future<BorrowerLoanModel> getLoanStatus(String loanId) async {
    final profile = await _borrowerProfile();
    final row = await _client
        .from('loans')
        .select(_loanColumns)
        .eq('id', loanId)
        .eq('borrower_id', profile['id'])
        .maybeSingle();

    if (row == null) {
      throw StateError('Loan application was not found for this borrower.');
    }
    return BorrowerLoanModel.fromJson(row);
  }

  Future<void> getInstallments() async {
    _isLoadingInstallments = true;
    _installmentsError = null;
    notifyListeners();

    try {
      final profile = await _borrowerProfile();
      final loanRows = await _client
          .from('loans')
          .select('id')
          .eq('borrower_id', profile['id'])
          .inFilter('status', ['active', 'paid']);
      final loanIds = loanRows
          .map((row) => row['id'] as String)
          .toList(growable: false);

      if (loanIds.isEmpty) {
        _currentInstallments = [];
        return;
      }

      final rows = await _client
          .from('loan_installments')
          .select(_installmentColumns)
          .inFilter('loan_id', loanIds)
          .order('due_date', ascending: true);
      _currentInstallments = rows
          .map((row) => Installment.fromJson(Map<String, dynamic>.from(row)))
          .toList(growable: false);
    } on PostgrestException catch (error) {
      _installmentsError = error.message;
      _currentInstallments = [];
    } on StateError catch (error) {
      _installmentsError = error.message;
      _currentInstallments = [];
    } finally {
      _isLoadingInstallments = false;
      notifyListeners();
    }
  }

  Installment? getNextUnpaidInstallment() {
    final unpaid = _currentInstallments.where((item) => !item.isPaid).toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return unpaid.isEmpty ? null : unpaid.first;
  }

  Installment? getInstallmentById(String? installmentId) {
    if (installmentId == null || installmentId.isEmpty) {
      return getNextUnpaidInstallment();
    }
    for (final item in _currentInstallments) {
      if (item.id == installmentId) return item;
    }
    return getNextUnpaidInstallment();
  }

  Future<Map<String, dynamic>> _borrowerProfile() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw StateError('Sign in is required to manage loan applications.');
    }

    final profile = await _client
        .from('borrower_profiles')
        .select('id,full_name')
        .eq('user_id', user.id)
        .maybeSingle();
    if (profile == null) {
      throw StateError('No borrower profile is linked to this account.');
    }
    final borrowerProfile = BorrowerProfile(
      id: profile['id'] as String,
      userId: user.id,
      fullName: profile['full_name'] as String? ?? '',
      email: '',
      phone: '',
      university: '',
      major: '',
      nim: '',
      semester: 0,
      gpa: 0,
      sks: 0,
      attendanceRate: 0,
      aiTrustScore: 0,
      scoreTier: '',
      creditLimit: 0,
      usedLimit: 0,
      isVerified: false,
    );
    if (_currentProfile.id != borrowerProfile.id ||
        _currentProfile.fullName != borrowerProfile.fullName) {
      _currentProfile = borrowerProfile;
      notifyListeners();
    }
    return profile;
  }

  static String userMessage(PostgrestException error) {
    final message = error.message.trim();
    return message.isEmpty
        ? 'Supabase tidak dapat menyimpan atau memuat pengajuan.'
        : message;
  }
}
