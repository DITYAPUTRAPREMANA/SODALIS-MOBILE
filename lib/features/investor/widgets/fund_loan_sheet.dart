import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/services/xendit_gateway_service.dart';
import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/investor/models/investor_models.dart';

Future<void> showFundLoanSheet(
  BuildContext context,
  MarketplaceLoan item,
) async {
  final funded = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _FundLoanSheet(item: item),
  );
  if (funded == true && context.mounted) {
    showInfo(context, 'Pendanaan berhasil dicatat. Lihat di My Portfolio.');
  }
}

class _FundLoanSheet extends StatefulWidget {
  const _FundLoanSheet({required this.item});

  final MarketplaceLoan item;

  @override
  State<_FundLoanSheet> createState() => _FundLoanSheetState();
}

class _FundLoanSheetState extends State<_FundLoanSheet> {
  final _controller = TextEditingController();
  bool _saving = false;
  String? _error;

  MarketplaceLoan get item => widget.item;
  int get _minAmount =>
      item.remaining < kMinFundingAmount ? item.remaining : kMinFundingAmount;
  int get _amount => int.tryParse(_controller.text.trim()) ?? 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setAmount(int v) {
    setState(() {
      _controller.text = '$v';
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
      _error = null;
    });
  }

  Future<void> _submit() async {
    final amount = _amount;
    if (item.remaining <= 0) {
      setState(() => _error = 'Pinjaman ini sudah terpenuhi.');
      return;
    }
    if (amount < _minAmount) {
      setState(() => _error = 'Minimal pendanaan ${formatRupiah(_minAmount)}.');
      return;
    }
    if (amount > item.remaining) {
      setState(
        () => _error =
            'Maksimal ${formatRupiah(item.remaining)} (sisa kebutuhan).',
      );
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (!SupabaseConfig.isConfigured) {
        throw StateError(
          'Supabase is not configured. Pass SUPABASE_URL and '
          'SUPABASE_ANON_KEY with --dart-define.',
        );
      }

      await Supabase.instance.client.rpc(
        'fund_loan',
        params: {'p_loan_id': item.loan.id, 'p_amount': amount},
      );

      String? disbursementNote;
      if (amount >= item.remaining) {
        try {
          await XenditGatewayService.instance.triggerDisbursement(item.loan.id);
        } catch (e) {
          disbursementNote = 'Pendanaan terpenuhi 100%, namun pencairan tertunda: $e';
        }
      }

      if (mounted) {
        if (disbursementNote != null) {
          showInfo(context, disbursementNote);
        }
        Navigator.of(context).pop(true);
      }
    } on PostgrestException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.message;
        });
      }
    } on StateError catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final loan = item.loan;
    final estYield = (_amount * item.investorApr / 100 * loan.tenorMonths / 12)
        .round();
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
            const Text('Fund Loan', style: AppText.h2),
            const SizedBox(height: 4),
            Text(
              '${item.displayName} • ${loan.purpose}',
              style: AppText.bodySm,
            ),
            const SizedBox(height: 14),
            InfoGrid(
              items: [
                InfoItem(
                  'Loan Amount',
                  formatRupiah(loan.amount),
                  valueSize: 15,
                ),
                InfoItem(
                  'Remaining',
                  formatRupiah(item.remaining),
                  valueSize: 15,
                ),
                InfoItem('Tenor', '${loan.tenorMonths} Months', valueSize: 15),
                InfoItem(
                  'Est. APR',
                  '${item.investorApr.toStringAsFixed(1)}%',
                  valueSize: 15,
                  valueColor: AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Funding Amount',
              hint: 'Minimal ${formatRupiah(_minAmount)}',
              prefixText: 'Rp ',
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Minimum',
                    variant: AppButtonVariant.soft,
                    height: 38,
                    fontSize: 12.5,
                    onPressed: () => _setAmount(_minAmount),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: 'Fund Remaining',
                    variant: AppButtonVariant.soft,
                    height: 38,
                    fontSize: 12.5,
                    onPressed: () => _setAmount(item.remaining),
                  ),
                ),
              ],
            ),
            if (_amount > 0 && _amount <= item.remaining) ...[
              const SizedBox(height: 10),
              Text(
                'Estimasi yield selama tenor: ${formatRupiah(estYield)}',
                style: AppText.bodySm.copyWith(color: AppColors.successText),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12.5),
              ),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: _saving ? 'Memproses...' : 'Confirm Funding',
              icon: Icons.handshake_outlined,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

void showLoanDossier(BuildContext context, MarketplaceLoan item) {
  final l = item.loan;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              InitialsAvatar(item.initials, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.displayName, style: AppText.h2),
                    Text(item.campusLine, style: AppText.bodySm),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionLabel('Loan'),
          const SizedBox(height: 8),
          InfoGrid(
            items: [
              InfoItem('Purpose', l.purpose, valueSize: 14),
              InfoItem('Amount', formatRupiah(l.amount), valueSize: 14),
              InfoItem('Tenor', '${l.tenorMonths} Months', valueSize: 14),
              InfoItem(
                'Installment / mo',
                formatRupiah(l.monthlyInstallment),
                valueSize: 14,
              ),
              InfoItem(
                'Funded',
                '${formatRupiah(l.fundedAmount)} (${(item.fundedRatio * 100).toStringAsFixed(0)}%)',
                valueSize: 14,
              ),
              InfoItem(
                'Est. Investor APR',
                '${item.investorApr.toStringAsFixed(1)}%',
                valueSize: 14,
                valueColor: AppColors.success,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const SectionLabel('Academic & Risk Profile'),
          const SizedBox(height: 8),
          InfoGrid(
            items: [
              InfoItem('AI Score', '${l.aiScore} / 850', valueSize: 14),
              InfoItem('Risk Tier', l.riskTier, valueSize: 14),
              InfoItem('GPA', l.gpa.toStringAsFixed(2), valueSize: 14),
              InfoItem('SKS', '${l.sks}', valueSize: 14),
              InfoItem(
                'Attendance',
                '${l.attendance.toStringAsFixed(0)}%',
                valueSize: 14,
              ),
              InfoItem(
                'Working Student',
                l.workingStudent ? 'Yes' : 'No',
                valueSize: 14,
              ),
              InfoItem(
                'Previous Loan',
                l.previousLoan ? 'Yes' : 'No',
                valueSize: 14,
              ),
              InfoItem('Dependents', '${l.dependents}', valueSize: 14),
            ],
          ),
          const SizedBox(height: 16),
          ProgressLine(value: l.aiScore / 850),
          const SizedBox(height: 20),
          if (item.isOpen)
            AppButton(
              label: 'Fund This Loan',
              icon: Icons.handshake_outlined,
              onPressed: () {
                Navigator.of(ctx).pop();
                showFundLoanSheet(context, item);
              },
            ),
        ],
      ),
    ),
  );
}
