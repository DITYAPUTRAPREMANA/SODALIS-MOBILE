import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/borrower/models/ai_scoring.dart';
import 'package:myapp/features/borrower/services/borrower_service.dart';
import 'package:myapp/routes/app_router.dart';

class ApplyLoanScreen extends StatefulWidget {
  const ApplyLoanScreen({super.key});

  @override
  State<ApplyLoanScreen> createState() => _ApplyLoanScreenState();
}

class _ApplyLoanScreenState extends State<ApplyLoanScreen> {
  static const _monthlyInterest = 0.02;
  static const _minAmount = 1000000;
  static const _maxAmount = 25000000;
  static const _amountPresets = [2000000, 5000000, 10000000, 20000000];
  static const _tenors = [3, 6, 12, 24];

  final _amountController = TextEditingController(text: formatRupiah(5000000, withSymbol: false));
  final _majorController = TextEditingController(text: 'Computer Science');
  final _paymentHistoryController = TextEditingController(text: '12');
  final _parentalIncomeController = TextEditingController(text: '7.500.000');
  final _sksController = TextEditingController(text: '21');
  final _attendanceController = TextEditingController(text: '96');
  final _gpaController = TextEditingController(text: '3.78');
  final _dependentsController = TextEditingController(text: '2');

  int _amount = 5000000;
  int _tenor = 6;
  String _purpose = 'Tuition Fee / UKT Semester';
  String _home = 'Family Owned';
  String _parentJob = 'Private Corporate Employee';
  String _residence = 'Permanent Residence (Rumah Sendiri)';
  bool _previousLoan = false;
  bool _workingStudent = true;

  @override
  void dispose() {
    _amountController.dispose();
    _majorController.dispose();
    _paymentHistoryController.dispose();
    _parentalIncomeController.dispose();
    _sksController.dispose();
    _attendanceController.dispose();
    _gpaController.dispose();
    _dependentsController.dispose();
    super.dispose();
  }

  int get _interest => (_amount * _monthlyInterest * _tenor).round();
  int get _total => _amount + _interest;
  int get _installment => _tenor == 0 ? 0 : (_total / _tenor).round();

  void _setAmount(int value) {
    setState(() {
      _amount = value;
      _amountController.text = formatRupiah(value, withSymbol: false);
    });
  }

  void _submit() {
    if (_amount < _minAmount || _amount > _maxAmount) {
      showInfo(context, 'Nominal pinjaman harus antara Rp 1 juta dan Rp 25 juta.');
      return;
    }

    final input = AiScoringInput(
      amount: _amount,
      tenor: _tenor,
      purpose: _purpose,
      major: _majorController.text.trim().isEmpty ? 'Computer Science' : _majorController.text.trim(),
      homeOwnership: _home,
      parentJob: _parentJob,
      residenceType: _residence,
      previousLoan: _previousLoan,
      workingStudent: _workingStudent,
      paymentHistoryMonths: int.tryParse(_paymentHistoryController.text.trim()) ?? 12,
      parentalIncome: parseRupiah(_parentalIncomeController.text),
      sks: int.tryParse(_sksController.text.trim()) ?? 21,
      attendance: double.tryParse(_attendanceController.text.trim()) ?? 96.0,
      gpa: double.tryParse(_gpaController.text.trim()) ?? 3.78,
      dependents: int.tryParse(_dependentsController.text.trim()) ?? 2,
    );

    final scoreResult = BorrowerService.instance.calculateScore(input);
    BorrowerService.instance.draftInput = input;
    BorrowerService.instance.draftScoreResult = scoreResult;

    context.push(AppRoutes.scoreDetail);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav.borrower(current: 1),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: StatusChip(
                      'AI FAST-TRACK UNDERWRITING',
                      background: AppColors.surfaceMid,
                      foreground: AppColors.primary,
                      icon: Icons.bolt,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text('Apply for Loan', style: AppText.h1),
                  const SizedBox(height: 4),
                  const Text(
                    'Fill all fields — the AI scoring engine will instantly assess your '
                    'eligibility & student limit.',
                    style: AppText.bodySm,
                  ),
                  const SizedBox(height: 16),
                  _EstimationCard(
                    amount: _amount,
                    tenor: _tenor,
                    interest: _interest,
                    total: _total,
                    installment: _installment,
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionTitle(
                          number: '1',
                          title: 'Loan Application Details',
                          subtitle: 'Specify principal amount and financing period',
                        ),
                        const Divider(height: 28, color: AppColors.divider),
                        AppTextField(
                          label: 'Loan Amount (Rp)',
                          required: true,
                          labelTrailing: const Text('Min. 1 Juta - Max. 25 Juta', style: AppText.caption),
                          prefixText: 'Rp   ',
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorFormatter()],
                          onChanged: (v) => setState(() => _amount = parseRupiah(v)),
                        ),
                        const SizedBox(height: 10),
                        AppChoiceChips(
                          scrollable: true,
                          options: [for (final a in _amountPresets) formatRupiah(a, withSymbol: false)],
                          selected: formatRupiah(_amount, withSymbol: false),
                          onSelected: (v) => _setAmount(parseRupiah(v)),
                        ),
                        const SizedBox(height: 18),
                        const FieldLabel('Tenor (Financing Period)', required: true),
                        AppChoiceChips(
                          options: [for (final t in _tenors) '$t bln'],
                          selected: '$_tenor bln',
                          onSelected: (v) => setState(() => _tenor = int.parse(v.split(' ').first)),
                        ),
                        const SizedBox(height: 18),
                        AppDropdown(
                          label: 'Loan Purpose',
                          required: true,
                          value: _purpose,
                          items: const [
                            'Tuition Fee / UKT Semester',
                            'Thesis & Research',
                            'Laptop / Study Hardware',
                            'Living Cost',
                          ],
                          onChanged: (v) => setState(() => _purpose = v),
                        ),
                        const SizedBox(height: 18),
                        AppTextField(
                          label: 'Major / Faculty',
                          required: true,
                          controller: _majorController,
                          hint: 'Computer Science',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionTitle(
                          number: '2',
                          numberColor: Color(0xFF6D28D9),
                          numberBackground: Color(0xFFEDE9FE),
                          title: 'AI ASSESSMENT DATA',
                          titleChip: StatusChip(
                            'Scoring Engine',
                            background: Color(0xFFEDE9FE),
                            foreground: Color(0xFF6D28D9),
                            fontSize: 10,
                          ),
                          subtitle: 'Used by decentralized AI node to verify credit trust',
                        ),
                        const Divider(height: 28, color: AppColors.divider),
                        AppDropdown(
                          label: 'Home Ownership',
                          value: _home,
                          items: const ['Family Owned', 'Rented', 'Boarding House (Kos)'],
                          onChanged: (v) => setState(() => _home = v),
                        ),
                        const SizedBox(height: 16),
                        AppDropdown(
                          label: 'Parent Job',
                          value: _parentJob,
                          items: const [
                            'Private Corporate Employee',
                            'Civil Servant (PNS)',
                            'Entrepreneur',
                            'Farmer / Fisherman',
                            'Other',
                          ],
                          onChanged: (v) => setState(() => _parentJob = v),
                        ),
                        const SizedBox(height: 16),
                        AppDropdown(
                          label: 'Residence Type',
                          value: _residence,
                          items: const [
                            'Permanent Residence (Rumah Sendiri)',
                            'Rented House',
                            'Boarding House (Kos)',
                          ],
                          onChanged: (v) => setState(() => _residence = v),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const FieldLabel('Previous Loan'),
                                  AppSegmented(
                                    options: const ['NO', 'YES'],
                                    selectedIndex: _previousLoan ? 1 : 0,
                                    onChanged: (i) => setState(() => _previousLoan = i == 1),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const FieldLabel('Working Student'),
                                  AppSegmented(
                                    options: const ['NO', 'YES'],
                                    selectedIndex: _workingStudent ? 1 : 0,
                                    onChanged: (i) => setState(() => _workingStudent = i == 1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Payment History (months)',
                          controller: _paymentHistoryController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Parental Income / Month',
                          controller: _parentalIncomeController,
                          prefixText: 'Rp   ',
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorFormatter()],
                        ),
                        const SizedBox(height: 20),
                        const SectionLabel('Academic & Household Variables'),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'SKS (18–24)',
                                controller: _sksController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Attendance (%)',
                                controller: _attendanceController,
                                suffixText: '%',
                                keyboardType: TextInputType.number,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'Grade Average (IPK)',
                                labelTrailing: const Text(
                                  '★ High Honor',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.successText,
                                  ),
                                ),
                                controller: _gpaController,
                                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Dependents',
                                controller: _dependentsController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: 'Calculate Eligibility Score',
                    variant: AppButtonVariant.gradient,
                    gradient: const LinearGradient(colors: [Color(0xFF1E56A0), AppColors.primary]),
                    trailingIcon: Icons.arrow_forward,
                    height: 54,
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EstimationCard extends StatelessWidget {
  const _EstimationCard({
    required this.amount,
    required this.tenor,
    required this.interest,
    required this.total,
    required this.installment,
  });

  final int amount;
  final int tenor;
  final int interest;
  final int total;
  final int installment;

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 11.5, color: AppColors.textOnDark);
    const valueStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white);
    Widget cell(String label, String value, {bool end = false, TextStyle style = valueStyle}) => Column(
          crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(label, style: labelStyle),
            const SizedBox(height: 3),
            Text(value, style: style),
          ],
        );
    final percent = (0.02 * tenor * 100).round();

    return AppCard(
      gradient: AppColors.darkCardGradient,
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          const Row(
            children: [
              IconBadge(
                Icons.receipt_long_outlined,
                background: Color(0x26FFFFFF),
                foreground: Colors.white,
                size: 32,
                radius: 8,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'LIVE REPAYMENT ESTIMATION',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              StatusChip(
                'Real-time',
                background: Color(0x2610B981),
                foreground: AppColors.mint,
                dot: true,
              ),
            ],
          ),
          const Divider(height: 26, color: Color(0x26FFFFFF)),
          Row(
            children: [
              Expanded(child: cell('Loan Amount', formatRupiah(amount))),
              cell('Tenor / Duration', '$tenor Months', end: true),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: cell(
                  'Interest (2%/mo × tenor)',
                  '${formatRupiah(interest)} ($percent%)',
                  style: valueStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              cell(
                'Total Payment',
                formatRupiah(total),
                end: true,
                style: valueStyle.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppTile(
            color: const Color(0x1AFFFFFF),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ESTIMATED INSTALLMENT',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textOnDark,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          text: formatRupiah(installment),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.mint,
                          ),
                          children: const [
                            TextSpan(
                              text: ' / month',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textOnDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const IconBadge(
                  Icons.attach_money,
                  background: Color(0x3310B981),
                  foreground: AppColors.mint,
                  size: 38,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.number,
    required this.title,
    required this.subtitle,
    this.numberColor = AppColors.primary,
    this.numberBackground = AppColors.surfaceHigh,
    this.titleChip,
  });

  final String number;
  final String title;
  final String subtitle;
  final Color numberColor;
  final Color numberBackground;
  final Widget? titleChip;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: numberBackground,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            number,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: numberColor),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(title, style: AppText.h3),
                  if (titleChip != null) titleChip!,
                ],
              ),
              const SizedBox(height: 2),
              Text(subtitle, style: AppText.caption),
            ],
          ),
        ),
      ],
    );
  }
}
