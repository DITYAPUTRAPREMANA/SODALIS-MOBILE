import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/services/xendit_gateway_service.dart';
import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/core/utils/banks.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';
import 'package:myapp/features/investor/widgets/investor_state.dart';

class InvestorLedgerScreen extends StatefulWidget {
  const InvestorLedgerScreen({super.key});

  @override
  State<InvestorLedgerScreen> createState() => _InvestorLedgerScreenState();
}

class _InvestorLedgerScreenState extends State<InvestorLedgerScreen> {
  final _gateway = XenditGatewayService.instance;
  InvestorProfile? _profile;
  List<InvestorReturn> _returns = [];
  List<LedgerEntry> _ledgerEntries = [];
  List<InvestorPayout> _payouts = [];
  int _availableBalance = 0;
  int _tab = 0;
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _refreshReturns();
  }

  Future<void> _refreshReturns() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      if (!SupabaseConfig.isConfigured) {
        throw StateError(
          'Supabase is not configured. Pass SUPABASE_URL and '
          'SUPABASE_ANON_KEY with --dart-define.',
        );
      }

      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw StateError('Sign in as an investor to view return history.');
      }

      final profileRow = await client
          .from('investor_profiles')
          .select(
            'id,user_id,full_name,email,phone,investor_type,bank_name,'
            'bank_account,total_invested,total_return,is_verified',
          )
          .eq('user_id', user.id)
          .maybeSingle();
      if (profileRow == null) {
        throw StateError('Investor profile was not found.');
      }

      final rows = await client
          .from('investor_returns')
          .select(
            'id,investment_id,loan_id,installment_number,amount,'
            'principal_amount,yield_amount,received_at',
          )
          .eq('investor_id', profileRow['id'])
          .eq('status', 'settled')
          .order('received_at', ascending: false);

      final balance = await _gateway.getInvestorAvailableBalance();
      final ledgerEntries = await _gateway.getInvestorLedgerEntries();
      final payouts = await _gateway.getInvestorPayouts();

      if (!mounted) return;
      setState(() {
        _profile = InvestorProfile.fromJson(
          Map<String, dynamic>.from(profileRow),
        );
        _returns = rows
            .map(
              (row) => InvestorReturn.fromJson(Map<String, dynamic>.from(row)),
            )
            .toList(growable: false);
        _availableBalance = balance;
        _ledgerEntries = ledgerEntries;
        _payouts = payouts;
        _hasLoaded = true;
      });
    } on PostgrestException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _hasLoaded = true;
      });
    } on StateError catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _hasLoaded = true;
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openWithdrawSheet() async {
    final profile = _profile;
    if (profile == null) return;
    if ((profile.bankName ?? '').isEmpty ||
        (profile.bankAccount ?? '').isEmpty) {
      showInfo(
        context,
        'Lengkapi nama bank dan nomor rekening di halaman Investor Profile sebelum menarik dana.',
      );
      return;
    }
    if (_availableBalance <= 0) {
      showInfo(context, 'Saldo tersedia masih Rp 0.');
      return;
    }

    final requested = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _WithdrawSheet(
        profile: profile,
        availableBalance: _availableBalance,
      ),
    );

    if (requested == true && mounted) {
      await _refreshReturns();
    }
  }

  static String _formatDate(DateTime? dt) {
    if (dt == null) return '-';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final returns = _returns;
    final totalPrincipal = returns.fold<int>(
      0,
      (s, r) => s + r.principalAmount,
    );
    final totalYield = returns.fold<int>(0, (s, r) => s + r.yieldAmount);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TitleTopBar('Wallet, Yield & Ledger'),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _refreshReturns,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    if (_error != null)
                      InvestorErrorBanner(
                        message: _error!,
                        onRetry: _refreshReturns,
                      ),
                    AppCard(
                      gradient: AppColors.darkCardGradient,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'AVAILABLE WITHDRAWABLE BALANCE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textOnDark,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            formatRupiah(_availableBalance),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 14),
                          AppTile(
                            color: const Color(0x14FFFFFF),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Principal Returned',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textOnDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        formatRupiah(totalPrincipal),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Net Yield Earned',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: AppColors.textOnDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '+${formatRupiah(totalYield)}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.mint,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          AppButton(
                            label: 'Tarik Dana ke Rekening',
                            icon: Icons.account_balance_wallet_outlined,
                            variant: AppButtonVariant.light,
                            onPressed: _profile == null
                                ? null
                                : _openWithdrawSheet,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AppSegmented(
                      options: [
                        'Returns (${returns.length})',
                        'Ledger (${_ledgerEntries.length})',
                        'Payouts (${_payouts.length})',
                      ],
                      selectedIndex: _tab,
                      onChanged: (i) => setState(() => _tab = i),
                    ),
                    const SizedBox(height: 12),
                    if (_isLoading && !_hasLoaded)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (_tab == 0) ...[
                      if (returns.isEmpty)
                        const InvestorEmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Belum ada dana masuk',
                          message:
                              'Pengembalian pokok dan yield akan otomatis tercatat di sini saat borrower membayar cicilan.',
                        )
                      else
                        for (final r in returns) ...[
                          _ReturnTile(
                            item: r,
                            dateLabel: _formatDate(r.receivedAt),
                          ),
                          const SizedBox(height: 10),
                        ],
                    ] else if (_tab == 1) ...[
                      if (_ledgerEntries.isEmpty)
                        const InvestorEmptyState(
                          icon: Icons.menu_book_outlined,
                          title: 'Ledger masih kosong',
                          message:
                              'Mutasi kredit cicilan dan debit penarikan dana akan muncul di sini.',
                        )
                      else
                        for (final e in _ledgerEntries) ...[
                          _LedgerEntryTile(
                            entry: e,
                            dateLabel: _formatDate(e.createdAt),
                          ),
                          const SizedBox(height: 10),
                        ],
                    ] else ...[
                      if (_payouts.isEmpty)
                        const InvestorEmptyState(
                          icon: Icons.outbox_outlined,
                          title: 'Belum ada penarikan dana',
                          message:
                              'Anda dapat menarik saldo kapan saja tanpa minimum penarikan.',
                        )
                      else
                        for (final p in _payouts) ...[
                          _PayoutTile(
                            payout: p,
                            dateLabel: _formatDate(p.createdAt),
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WithdrawSheet extends StatefulWidget {
  const _WithdrawSheet({
    required this.profile,
    required this.availableBalance,
  });

  final InvestorProfile profile;
  final int availableBalance;

  @override
  State<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<_WithdrawSheet> {
  final _controller = TextEditingController();
  bool _submitting = false;
  String? _error;

  int get _amount => int.tryParse(_controller.text.trim()) ?? 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = _amount;
    if (amount <= 0) {
      setState(() => _error = 'Masukkan nominal penarikan yang valid.');
      return;
    }
    if (amount > widget.availableBalance) {
      setState(
        () => _error =
            'Nominal melebihi saldo tersedia (${formatRupiah(widget.availableBalance)}).',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final key = 'WD-${DateTime.now().toUtc().microsecondsSinceEpoch}';
      await XenditGatewayService.instance.requestInvestorPayout(
        amount: amount,
        idempotencyKey: key,
      );
      if (!mounted) return;
      showInfo(context, 'Permintaan penarikan ${formatRupiah(amount)} dikirim.');
      Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bank = bankByCode(widget.profile.bankName)?.name ??
        widget.profile.bankName ??
        '-';
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Tarik Dana Investor', style: AppText.h2),
            const SizedBox(height: 6),
            Text(
              'Tujuan: $bank • ${widget.profile.bankAccount ?? '-'} (${widget.profile.fullName})',
              style: AppText.bodySm,
            ),
            const SizedBox(height: 12),
            AppTile(
              color: AppColors.surfaceMid,
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Saldo Tersedia', style: AppText.bodySm),
                  ),
                  Text(
                    formatRupiah(widget.availableBalance),
                    style: AppText.h3,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Nominal Penarikan (Tanpa Minimum)',
              hint: 'Masukkan nominal Rp',
              prefixText: 'Rp ',
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 8),
            AppButton(
              label: 'Tarik Semua (${formatRupiah(widget.availableBalance)})',
              variant: AppButtonVariant.soft,
              height: 38,
              fontSize: 12.5,
              onPressed: () {
                setState(() {
                  _controller.text = '${widget.availableBalance}';
                  _controller.selection = TextSelection.collapsed(
                    offset: _controller.text.length,
                  );
                  _error = null;
                });
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              ),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: _submitting ? 'Memproses Penarikan...' : 'Konfirmasi Tarik Dana',
              variant: AppButtonVariant.dark,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _ReturnTile extends StatelessWidget {
  const _ReturnTile({required this.item, required this.dateLabel});

  final InvestorReturn item;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          InitialsAvatar(
            '#${item.installmentNumber}',
            size: 42,
            background: AppColors.successBg,
            foreground: AppColors.success,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '+${formatRupiah(item.amount)}',
                  style: AppText.h3.copyWith(
                    fontSize: 15.5,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pokok ${formatRupiah(item.principalAmount)} • Yield +${formatRupiah(item.yieldAmount)}',
                  style: AppText.bodySm,
                ),
                Text(dateLabel, style: AppText.caption),
              ],
            ),
          ),
          const StatusChip.success('Settled', fontSize: 10),
        ],
      ),
    );
  }
}

class _LedgerEntryTile extends StatelessWidget {
  const _LedgerEntryTile({required this.entry, required this.dateLabel});

  final LedgerEntry entry;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final sign = entry.isCredit ? '+' : '-';
    final color = entry.isCredit ? AppColors.success : AppColors.error;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconBadge(
            entry.isCredit ? Icons.arrow_downward : Icons.arrow_upward,
            background: entry.isCredit ? AppColors.successBg : AppColors.errorBg,
            foreground: color,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$sign${formatRupiah(entry.amount.abs())}',
                  style: AppText.h3.copyWith(fontSize: 15, color: color),
                ),
                const SizedBox(height: 2),
                Text(
                  entry.description ?? entry.entryType,
                  style: AppText.bodySm,
                ),
                Text(dateLabel, style: AppText.caption),
              ],
            ),
          ),
          StatusChip.neutral(entry.entryType, fontSize: 9.5),
        ],
      ),
    );
  }
}

class _PayoutTile extends StatelessWidget {
  const _PayoutTile({required this.payout, required this.dateLabel});

  final InvestorPayout payout;
  final String dateLabel;

  @override
  Widget build(BuildContext context) {
    final chip = payout.isSucceeded
        ? StatusChip.success(payout.status, fontSize: 10)
        : payout.isFailed
        ? StatusChip.danger(payout.status, fontSize: 10)
        : StatusChip.info(payout.status, fontSize: 10);

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          const IconBadge(Icons.account_balance_outlined, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formatRupiah(payout.amount),
                  style: AppText.h3.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  '${payout.bankCode} • ${payout.accountNumber}',
                  style: AppText.bodySm,
                ),
                if (payout.failureCode != null &&
                    payout.failureCode!.isNotEmpty)
                  Text(
                    payout.failureCode!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.error,
                    ),
                  )
                else
                  Text(dateLabel, style: AppText.caption),
              ],
            ),
          ),
          chip,
        ],
      ),
    );
  }
}
