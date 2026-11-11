import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/network/supabase_config.dart';
import 'package:myapp/features/investor/models/investor_models.dart';

class InvestorService extends ChangeNotifier {
  InvestorService._();
  static final InvestorService instance = InvestorService._();

  SupabaseClient? get _client => SupabaseConfig.client;

  String? get _uid {
    try {
      return _client?.auth.currentUser?.id;
    } catch (_) {
      return null;
    }
  }

  InvestorProfile? _profile;
  List<MarketplaceLoan> _marketplace = [];
  List<Investment> _investments = [];
  List<InvestorReturn> _returns = [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;

  InvestorProfile? get profile => _profile;
  List<MarketplaceLoan> get marketplace => List.unmodifiable(_marketplace);
  List<Investment> get investments => List.unmodifiable(_investments);
  List<InvestorReturn> get returns => List.unmodifiable(_returns);
  bool get isLoading => _loading;
  bool get hasLoaded => _loaded;
  String? get error => _error;

  List<MarketplaceLoan> get openLoans =>
      _marketplace.where((m) => m.isOpen).toList();

  int get totalActiveCapital =>
      _investments.where((i) => i.isActive).fold(0, (sum, i) => sum + i.amount);

  int get totalInvested => _investments.fold(0, (sum, i) => sum + i.amount);

  int get totalReturnReceived => _returns.fold(0, (sum, r) => sum + r.amount);

  int get totalYieldReceived =>
      _returns.fold(0, (sum, r) => sum + r.yieldAmount);

  double? get weightedApr {
    final total = _investments.fold<int>(0, (s, i) => s + i.amount);
    if (total == 0) return null;
    final weighted = _investments.fold<double>(
      0,
      (s, i) => s + i.annualYieldRate * 100 * i.amount,
    );
    return weighted / total;
  }

  int get repayingCount => _investments
      .where((i) => i.isActive && (i.loan?.loan.isActive ?? false))
      .length;

  int get fundingCount => _investments
      .where((i) => i.isActive && (i.loan?.loan.isPending ?? false))
      .length;

  Future<void> refreshAll() async {
    final client = _client;
    if (client == null || _uid == null) {
      reset();
      return;
    }
    _loading = true;
    notifyListeners();
    try {
      await _loadProfile(client);
      await Future.wait([
        _loadMarketplace(client),
        _loadInvestments(client),
        _loadReturns(client),
      ]);
      _error = null;
    } on PostgrestException catch (e) {
      _error = e.message;
      debugPrint('[InvestorService] ${e.message}');
    } catch (e) {
      _error = '$e';
      debugPrint('[InvestorService] $e');
    } finally {
      _loading = false;
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> _loadProfile(SupabaseClient client) async {
    final res = await client.rpc('ensure_investor_profile');
    _profile = InvestorProfile.fromJson(Map<String, dynamic>.from(res as Map));
  }

  Future<void> _loadMarketplace(SupabaseClient client) async {
    final List<dynamic> rows = await client
        .from('loans')
        .select('*, borrower_profiles(university, semester)')
        .order('created_at', ascending: false);
    _marketplace = rows
        .map(
          (e) => MarketplaceLoan.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<void> _loadInvestments(SupabaseClient client) async {
    final profile = _profile;
    if (profile == null) return;
    final List<dynamic> rows = await client
        .from('investments')
        .select('*, loans(*, borrower_profiles(university, semester))')
        .eq('investor_id', profile.id)
        .order('created_at', ascending: false);
    _investments = rows
        .map((e) => Investment.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _loadReturns(SupabaseClient client) async {
    final profile = _profile;
    if (profile == null) return;
    final List<dynamic> rows = await client
        .from('investor_returns')
        .select()
        .eq('investor_id', profile.id)
        .order('received_at', ascending: false);
    _returns = rows
        .map(
          (e) => InvestorReturn.fromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }

  Future<void> fundLoan({required String loanId, required int amount}) async {
    final client = _client;
    if (client == null || _uid == null) {
      throw Exception('Sesi login tidak ditemukan. Silakan login ulang.');
    }
    try {
      await client.rpc(
        'fund_loan',
        params: {'p_loan_id': loanId, 'p_amount': amount},
      );
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
    await refreshAll();
  }

  Future<void> refreshProfile() async {
    final client = _client;
    if (client == null || _uid == null) return;
    await _loadProfile(client);
    notifyListeners();
  }

  Future<void> updateProfileFields({
    required String phone,
    required String investorType,
    String? bankName,
    String? bankAccount,
  }) async {
    final client = _client;
    final profile = _profile;
    if (client == null || _uid == null || profile == null) {
      throw Exception('Profil investor tidak ditemukan.');
    }
    try {
      final res = await client
          .from('investor_profiles')
          .update({
            'phone': phone,
            'investor_type': investorType,
            'bank_name': bankName,
            'bank_account': bankAccount,
          })
          .eq('id', profile.id)
          .select()
          .maybeSingle();
      if (res == null) {
        throw Exception('Profil tidak ditemukan atau tidak bisa diubah.');
      }
      _profile = InvestorProfile.fromJson(Map<String, dynamic>.from(res));
      notifyListeners();
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }

  void reset() {
    _profile = null;
    _marketplace = [];
    _investments = [];
    _returns = [];
    _loading = false;
    _loaded = false;
    _error = null;
    notifyListeners();
  }
}
