import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/network/supabase_config.dart';
import 'package:myapp/features/borrower/models/ai_scoring.dart';
import 'package:myapp/features/borrower/models/borrower_profile.dart';
import 'package:myapp/features/borrower/models/installment.dart';
import 'package:myapp/features/borrower/models/loan.dart';

class BorrowerService extends ChangeNotifier {
  BorrowerService._();
  static final BorrowerService instance = BorrowerService._();

  SupabaseClient? get _supabase => SupabaseConfig.client;

  BorrowerProfile _profile = BorrowerProfile.defaultProfile;
  List<Loan> _loans = [];
  List<Installment> _installments = [];
  bool _isInitialized = false;

  AiScoringInput? draftInput;
  AiScoringResult? draftScoreResult;

  BorrowerProfile get currentProfile => _profile;
  List<Loan> get currentLoans => List.unmodifiable(_loans);
  List<Installment> get currentInstallments => List.unmodifiable(_installments);

  Future<void> init() async {
    if (_isInitialized && _profile.userId == _authUserId) return;
    await refreshAll();
    if (_authUserId != null) {
      _isInitialized = true;
    }
  }

  Future<void> refreshAll() async {
    await getProfile();
    await Future.wait([getLoans(), getInstallments()]);
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    await getProfile();
    notifyListeners();
  }

  void reset() {
    _profile = BorrowerProfile.defaultProfile;
    _loans = [];
    _installments = [];
    _isInitialized = false;
    draftInput = null;
    draftScoreResult = null;
    notifyListeners();
  }

  String? get _authUserId {
    try {
      return _supabase?.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  Future<BorrowerProfile> getProfile() async {
    final client = _supabase;
    final uid = _authUserId;
    if (client != null && SupabaseConfig.isConfigured && uid != null) {
      try {
        final res = await client
            .from('borrower_profiles')
            .select()
            .eq('user_id', uid)
            .maybeSingle();

        if (res != null) {
          _profile = BorrowerProfile.fromJson(res);
        }
      } catch (e) {
        debugPrint('[BorrowerService] Error getProfile dari Supabase: $e');
      }
    }

    return _profile;
  }

  Future<void> updateProfileFields({
    required String phone,
    required String university,
    required String major,
    String? bankName,
    String? bankAccount,
  }) async {
    final client = _supabase;
    final uid = _authUserId;
    if (client == null || !SupabaseConfig.isConfigured || uid == null) {
      throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
    }

    final data = <String, dynamic>{
      'phone': phone,
      'university': university,
      'major': major,
      'bank_name': bankName,
      'bank_account': bankAccount,
      'updated_at': DateTime.now().toIso8601String(),
    };

    final res = await client
        .from('borrower_profiles')
        .update(data)
        .eq('user_id', uid)
        .select()
        .maybeSingle();

    if (res == null) {
      throw Exception('Profil tidak ditemukan atau tidak bisa diubah.');
    }
    _profile = BorrowerProfile.fromJson(res);
    notifyListeners();
  }

  Future<List<Loan>> getLoans({String? statusFilter}) async {
    final client = _supabase;
    if (client != null && SupabaseConfig.isConfigured) {
      try {
        if (_authUserId == null) {
          _loans = [];
          return _loans;
        }
        var query = client
            .from('loans')
            .select()
            .eq('borrower_id', _profile.id);
        if (statusFilter != null && statusFilter.isNotEmpty) {
          query = query.eq('status', statusFilter);
        }
        final List<dynamic> rows = await query.order(
          'created_at',
          ascending: false,
        );
        _loans = rows
            .map((e) => Loan.fromJson(e as Map<String, dynamic>))
            .toList();
        return _loans;
      } catch (e) {
        debugPrint('[BorrowerService] Error getLoans dari Supabase: $e');
      }
    }

    if (statusFilter == null) return _loans;
    return _loans
        .where((l) => l.status.toLowerCase() == statusFilter.toLowerCase())
        .toList();
  }

  Future<Loan?> getLoanById(String id) async {
    final client = _supabase;
    if (client != null && SupabaseConfig.isConfigured) {
      try {
        final res = await client
            .from('loans')
            .select()
            .eq('id', id)
            .maybeSingle();
        if (res != null) return Loan.fromJson(res);
      } catch (e) {
        debugPrint('[BorrowerService] Error getLoanById: $e');
      }
    }
    return _loans.where((l) => l.id == id).firstOrNull;
  }

  Future<List<Installment>> getInstallments({String? loanId}) async {
    final client = _supabase;
    if (client != null && SupabaseConfig.isConfigured) {
      try {
        final loanIds = _loans
            .where((l) => l.status == 'active' || l.status == 'paid')
            .map((l) => l.id)
            .toList();
        if (_authUserId == null || loanIds.isEmpty) {
          _installments = [];
          return loanId == null ? _installments : [];
        }
        var query = client
            .from('loan_installments')
            .select()
            .inFilter('loan_id', loanIds);
        if (loanId != null) {
          query = query.eq('loan_id', loanId);
        }
        final List<dynamic> rows = await query.order(
          'due_date',
          ascending: true,
        );
        _installments = rows
            .map((e) => Installment.fromJson(e as Map<String, dynamic>))
            .toList();
        return _installments;
      } catch (e) {
        debugPrint('[BorrowerService] Error getInstallments dari Supabase: $e');
      }
    }

    if (loanId == null) return _installments;
    return _installments.where((i) => i.loanId == loanId).toList();
  }

  Installment? getNextUnpaidInstallment() {
    final unpaid = _installments.where((i) => !i.isPaid).toList();
    if (unpaid.isEmpty) return null;
    unpaid.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return unpaid.first;
  }

  Future<Loan> applyLoan({
    required AiScoringInput input,
    required AiScoringResult scoreResult,
  }) async {
    final client = _supabase;
    final uid = _authUserId;
    if (client != null && SupabaseConfig.isConfigured) {
      if (uid == null) {
        throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
      }
      if (_profile.userId != uid) {
        await getProfile();
      }
      if (_profile.userId != uid) {
        throw Exception(
          'Profil borrower untuk akun ini belum ditemukan di database.',
        );
      }
    }

    final now = DateTime.now();
    final loanCode =
        'LN-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
    const monthlyRate = 0.02;
    final interest = (input.amount * monthlyRate * input.tenor).round();
    final total = input.amount + interest;
    final installmentMonthly = input.tenor == 0
        ? 0
        : (total / input.tenor).round();

    final newLoan = Loan(
      id: 'loan_${now.millisecondsSinceEpoch}',
      borrowerId: _profile.id,
      loanCode: loanCode,
      borrowerName: _profile.fullName,
      major: input.major,
      amount: input.amount,
      tenorMonths: input.tenor,
      monthlyInterestRate: monthlyRate,
      interestAmount: interest,
      totalAmount: total,
      monthlyInstallment: installmentMonthly,
      purpose: input.purpose,
      homeOwnership: input.homeOwnership,
      parentJob: input.parentJob,
      residenceType: input.residenceType,
      previousLoan: input.previousLoan,
      workingStudent: input.workingStudent,
      paymentHistoryMonths: input.paymentHistoryMonths,
      parentalIncome: input.parentalIncome,
      sks: input.sks,
      attendance: input.attendance,
      gpa: input.gpa,
      dependents: input.dependents,
      aiScore: scoreResult.score,
      riskTier: scoreResult.tier,
      status: 'pending',
      fundedAmount: 0,
      repaidAmount: 0,
      repaidInstallments: 0,
      createdAt: now,
      updatedAt: now,
    );

    final generatedInstallments = <Installment>[];
    for (int i = 1; i <= input.tenor; i++) {
      final dueDate = now.add(Duration(days: 30 * i));
      final principal = (input.amount / input.tenor).round();
      final fee = installmentMonthly - principal;
      generatedInstallments.add(
        Installment(
          id: 'inst_${now.millisecondsSinceEpoch}_$i',
          loanId: newLoan.id,
          installmentNumber: i,
          totalInstallments: input.tenor,
          amount: installmentMonthly,
          principalAmount: principal,
          serviceFee: fee,
          dueDate: dueDate,
          status: i == 1 ? 'due_soon' : 'pending',
          tag: i == 1 ? 'Due Soon' : 'Scheduled',
          vaNumber: '8808 0812 9942 819',
          transactionId:
              'TRX-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$i',
          createdAt: now,
          updatedAt: now,
        ),
      );
    }

    if (client != null && SupabaseConfig.isConfigured && uid != null) {
      try {
        final loanJson = newLoan.toJson();
        loanJson.remove('id');
        loanJson.remove('created_at');
        loanJson.remove('updated_at');
        final insertedLoan = await client
            .from('loans')
            .insert(loanJson)
            .select()
            .single();
        final actualLoan = Loan.fromJson(insertedLoan);

        final installmentsJson = generatedInstallments.map((inst) {
          final j = inst.toJson();
          j.remove('id');
          j['loan_id'] = actualLoan.id;
          return j;
        }).toList();

        await client.from('loan_installments').insert(installmentsJson);

        final newUsed = _profile.usedLimit + input.amount;
        await client
            .from('borrower_profiles')
            .update({'used_limit': newUsed})
            .eq('user_id', uid);

        _profile = _profile.copyWith(usedLimit: newUsed);
        await refreshAll();
        return actualLoan;
      } catch (e) {
        debugPrint('[BorrowerService] Error applyLoan di Supabase: $e');

        throw Exception('Supabase menolak penyimpanan: $e');
      }
    }

    _loans.insert(0, newLoan);
    _installments.addAll(generatedInstallments);
    _profile = _profile.copyWith(usedLimit: _profile.usedLimit + input.amount);
    notifyListeners();
    return newLoan;
  }

  Future<Installment> payInstallment({
    required String installmentId,
    String paymentMethod = 'BCA Virtual Account',
  }) async {
    final now = DateTime.now();
    final client = _supabase;

    if (client != null && SupabaseConfig.isConfigured) {
      try {
        final updatedInstMap = await client
            .from('loan_installments')
            .update({
              'status': 'paid',
              'paid_date': now.toIso8601String(),
              'payment_method': paymentMethod,
              'note': 'Paid via $paymentMethod',
              'tag': 'On Time',
              'updated_at': now.toIso8601String(),
            })
            .eq('id', installmentId)
            .select()
            .single();

        final updatedInst = Installment.fromJson(updatedInstMap);

        final loanRes = await client
            .from('loans')
            .select()
            .eq('id', updatedInst.loanId)
            .maybeSingle();

        if (loanRes != null) {
          final l = Loan.fromJson(loanRes);
          final newRepaidAmount = l.repaidAmount + updatedInst.amount;
          final newRepaidCount = l.repaidInstallments + 1;
          final newStatus = newRepaidCount >= l.tenorMonths ? 'paid' : l.status;

          await client
              .from('loans')
              .update({
                'repaid_amount': newRepaidAmount,
                'repaid_installments': newRepaidCount,
                'status': newStatus,
                'updated_at': now.toIso8601String(),
              })
              .eq('id', l.id);
        }

        await refreshAll();
        return updatedInst;
      } catch (e) {
        debugPrint('[BorrowerService] Error payInstallment di Supabase: $e');
        throw Exception('Supabase menolak pembaruan pembayaran: $e');
      }
    }

    final idx = _installments.indexWhere((i) => i.id == installmentId);
    if (idx != -1) {
      final old = _installments[idx];
      final updated = old.copyWith(
        status: 'paid',
        paidDate: now,
        paymentMethod: paymentMethod,
        note: 'Paid via $paymentMethod',
        tag: 'On Time',
        updatedAt: now,
      );
      _installments[idx] = updated;

      final loanIdx = _loans.indexWhere((l) => l.id == old.loanId);
      if (loanIdx != -1) {
        final l = _loans[loanIdx];
        final newRepaid = l.repaidInstallments + 1;
        _loans[loanIdx] = l.copyWith(
          repaidAmount: l.repaidAmount + old.amount,
          repaidInstallments: newRepaid,
          status: newRepaid >= l.tenorMonths ? 'paid' : l.status,
        );
      }

      notifyListeners();
      return updated;
    }

    throw Exception('Installment tidak ditemukan: $installmentId');
  }

  AiScoringResult calculateScore(AiScoringInput input) {
    int score = 560;

    if (input.gpa >= 3.80) {
      score += 100;
    } else if (input.gpa >= 3.50) {
      score += 80;
    } else if (input.gpa >= 3.00) {
      score += 55;
    } else {
      score += 25;
    }

    if (input.attendance >= 95.0) {
      score += 40;
    } else if (input.attendance >= 85.0) {
      score += 25;
    } else {
      score += 10;
    }

    if (input.sks >= 20) {
      score += 30;
    } else if (input.sks >= 18) {
      score += 20;
    } else {
      score += 10;
    }

    if (input.workingStudent) {
      score += 30;
    }

    if (input.previousLoan && input.paymentHistoryMonths >= 12) {
      score += 25;
    } else if (!input.previousLoan) {
      score += 15;
    }

    final perCapita =
        input.parentalIncome / (input.dependents <= 0 ? 1 : input.dependents);
    if (perCapita >= 3000000) {
      score += 40;
    } else if (perCapita >= 1500000) {
      score += 25;
    } else {
      score += 10;
    }

    if (input.homeOwnership.toLowerCase().contains('family') ||
        input.residenceType.toLowerCase().contains('sendiri')) {
      score += 20;
    } else {
      score += 10;
    }

    score = score.clamp(300, 850);

    String tier;
    String riskLevel;
    double apr;
    int maxLimit;
    double probability;

    if (score >= 740) {
      tier = 'TIER 1 • LOW RISK';
      riskLevel = 'Low Risk (Prime Student)';
      apr = 6.5;
      maxLimit = 25000000;
      probability = 0.94;
    } else if (score >= 670) {
      tier = 'TIER 2 • MODERATE RISK';
      riskLevel = 'Moderate Risk (Good Standing)';
      apr = 8.5;
      maxLimit = 15000000;
      probability = 0.82;
    } else if (score >= 580) {
      tier = 'TIER 3 • CONSIDERED';
      riskLevel = 'High Review Needed';
      apr = 12.0;
      maxLimit = 8000000;
      probability = 0.65;
    } else {
      tier = 'TIER 4 • HIGH RISK';
      riskLevel = 'Subprime / Conditional';
      apr = 15.0;
      maxLimit = 3000000;
      probability = 0.40;
    }

    final keyFactors = <String>[
      'Academic Standing: IPK ${input.gpa.toStringAsFixed(2)} (${input.sks} SKS, ${input.attendance.toStringAsFixed(0)}% kehadiran)',
      if (input.workingStudent)
        'Status Bekerja: Mahasiswa aktif bekerja (nilai tambah solvabilitas)',
      'Underwriting Keluarga: Pendapatan Rp ${(input.parentalIncome / 1000000).toStringAsFixed(1)} jt untuk ${input.dependents} tanggungan',
      'Riwayat Pembayaran: ${input.paymentHistoryMonths} bulan riwayat bersih',
    ];

    return AiScoringResult(
      score: score,
      maxScore: 850,
      tier: tier,
      riskLevel: riskLevel,
      apr: apr,
      recommendedMaxAmount: maxLimit,
      approvalProbability: probability,
      summary:
          'Berdasarkan prestasi akademik (IPK ${input.gpa.toStringAsFixed(2)}, ${input.sks} SKS) dan analisis keuangan rumah tangga, pengajuan pinjaman Anda memenuhi kualifikasi $tier.',
      keyFactors: keyFactors,
    );
  }
}
