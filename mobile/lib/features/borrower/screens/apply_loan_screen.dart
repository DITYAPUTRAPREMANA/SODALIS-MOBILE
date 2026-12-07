import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:myapp/core/widgets/widgets.dart';
import 'package:myapp/features/ai_scoring/models/ai_scoring_model.dart';
import 'package:myapp/features/ai_scoring/services/ai_scoring_service.dart';
import 'package:myapp/features/borrower/models/borrower_loan_model.dart';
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

  static const _modelPurposes = {
    'Tuition Fee / UKT Semester': 'education',
    'Thesis & Research': 'education',
    'Laptop / Study Hardware': 'education',
    'Living Cost': 'personal',
    'Medical Expense': 'medical',
    'Business / Venture': 'venture',
  };

  final _amountController = TextEditingController();
  final _majorController = TextEditingController();
  final _paymentHistoryController = TextEditingController();
  final _modelPaymentHistoryController = TextEditingController();
  final _parentalIncomeController = TextEditingController();
  final _sksController = TextEditingController();
  final _attendanceController = TextEditingController();
  final _gpaController = TextEditingController();
  final _dependentsController = TextEditingController();

  int _amount = 0;
  int _tenor = 6;
  String? _purpose;
  String? _home;
  String? _parentJob;
  String? _residence;
  String? _previousLoan;
  String? _workingStudent;
  bool _submitting = false;

  @override
  void dispose() {
    for (final controller in [
      _amountController,
      _majorController,
      _paymentHistoryController,
      _modelPaymentHistoryController,
      _parentalIncomeController,
      _sksController,
      _attendanceController,
      _gpaController,
      _dependentsController,
    ]) {
      controller.dispose();
    }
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

  int _readInt(TextEditingController controller, String label) {
    final value = int.tryParse(controller.text.replaceAll('.', '').trim());
    if (value == null || value < 0) {
      throw FormatException('$label harus berupa angka yang valid.');
    }
    return value;
  }

  double _readDouble(
    TextEditingController controller,
    String label, {
    double? max,
  }) {
    final value = double.tryParse(controller.text.trim().replaceAll(',', '.'));
    if (value == null ||
        !value.isFinite ||
        value < 0 ||
        (max != null && value > max)) {
      throw FormatException('$label harus berupa angka yang valid.');
    }
    return value;
  }

  String _readRequiredText(TextEditingController controller, String label) {
    final value = controller.text.trim();
    if (value.isEmpty) throw FormatException('$label wajib diisi.');
    return value;
  }

  Future<void> _submit() async {
    if (_amount < _minAmount || _amount > _maxAmount) {
      showInfo(
        context,
        'Nominal pinjaman harus antara Rp 1 juta dan Rp 25 juta.',
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final purpose = _purpose;
      final home = _home;
      final parentJob = _parentJob;
      final residence = _residence;
      final previousLoan = _previousLoan;
      final workingStudent = _workingStudent;
      if (purpose == null ||
          home == null ||
          parentJob == null ||
          residence == null ||
          previousLoan == null ||
          workingStudent == null ||
          !{'yes', 'no'}.contains(previousLoan)) {
        throw const FormatException(
          'Lengkapi semua pilihan kategori sebelum mengirim.',
        );
      }

      final modelPurpose = _modelPurposes[purpose];
      if (modelPurpose == null) {
        throw StateError('Kategori tujuan pinjaman tidak valid.');
      }
      final scoringRequest = AiScoringRequest(
        homeOwnership: home,
        loanPurpose: modelPurpose,
        paymentHistory: _readInt(
          _modelPaymentHistoryController,
          'Jumlah pembayaran per bulan',
        ),
        previousLoan: previousLoan,
        parentalIncomeIdrMonthly: _readInt(
          _parentalIncomeController,
          'Penghasilan orang tua',
        ),
        loanAmountIdr: _amount,
        workingStudent: workingStudent,
        courseCredits: _readInt(_sksController, 'SKS'),
        liability: _readInt(_dependentsController, 'Jumlah tanggungan'),
        attendance: _readDouble(_attendanceController, 'Kehadiran', max: 100),
        gradeAverage: _readDouble(_gpaController, 'IPK', max: 4),
        parentJob: parentJob,
        residenceType: residence,
      );
      final paymentHistoryMonths = _readInt(
        _paymentHistoryController,
        'Lama riwayat pembayaran (bulan)',
      );
      final major = _readRequiredText(_majorController, 'Jurusan');
      final courseCredits = _readInt(_sksController, 'SKS');
      if (courseCredits < 18 || courseCredits > 24) {
        throw const FormatException('SKS harus antara 18 dan 24.');
      }

      late final AiScoringResponse prediction;
      try {
        prediction = await AiScoringService.instance.predict(scoringRequest);
      } on DioException catch (error) {
        if (mounted) showInfo(context, AiScoringService.userMessage(error));
        return;
      } on FormatException catch (error) {
        if (mounted) showInfo(context, error.message);
        return;
      } on StateError catch (error) {
        if (mounted) showInfo(context, error.message);
        return;
      }

      final application = BorrowerLoanApplication(
        amount: _amount,
        tenorMonths: _tenor,
        purpose: purpose,
        major: major,
        homeOwnership: home,
        parentJob: parentJob,
        residenceType: residence,
        previousLoan: previousLoan == 'yes',
        workingStudent: true,
        paymentHistoryMonths: paymentHistoryMonths,
        parentalIncome: _readInt(
          _parentalIncomeController,
          'Penghasilan orang tua',
        ),
        sks: courseCredits,
        attendance: _readDouble(_attendanceController, 'Kehadiran', max: 100),
        gpa: _readDouble(_gpaController, 'IPK', max: 4),
        dependents: _readInt(_dependentsController, 'Jumlah tanggungan'),
      );
      final loan = await BorrowerService.instance.submitLoanApplication(
        application,
        aiScore: prediction.creditScore,
      );
      if (mounted) {
        context.push(AppRoutes.applicationStatusPath(loan.id));
      }
    } on PostgrestException catch (error) {
      if (mounted) showInfo(context, BorrowerService.userMessage(error));
    } on FormatException catch (error) {
      if (mounted) showInfo(context, error.message);
    } on StateError catch (error) {
      if (mounted) showInfo(context, error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
                    'Fill in your details to submit a loan application. You can track its general review status here.',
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
                          subtitle:
                              'Specify principal amount and financing period',
                        ),
                        const Divider(height: 28, color: AppColors.divider),
                        AppTextField(
                          label: 'Loan Amount (Rp)',
                          required: true,
                          labelTrailing: const Text(
                            'Min. 1 Juta - Max. 25 Juta',
                            style: AppText.caption,
                          ),
                          prefixText: 'Rp   ',
                          controller: _amountController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [ThousandsSeparatorFormatter()],
                          onChanged: (v) =>
                              setState(() => _amount = parseRupiah(v)),
                        ),
                        const SizedBox(height: 10),
                        AppChoiceChips(
                          scrollable: true,
                          options: [
                            for (final a in _amountPresets)
                              formatRupiah(a, withSymbol: false),
                          ],
                          selected: formatRupiah(_amount, withSymbol: false),
                          onSelected: (v) => _setAmount(parseRupiah(v)),
                        ),
                        const SizedBox(height: 18),
                        const FieldLabel(
                          'Tenor (Financing Period)',
                          required: true,
                        ),
                        AppChoiceChips(
                          options: [for (final t in _tenors) '$t bln'],
                          selected: '$_tenor bln',
                          onSelected: (v) => setState(
                            () => _tenor = int.parse(v.split(' ').first),
                          ),
                        ),
                        const SizedBox(height: 18),
                        AppDropdown(
                          label: 'Loan Purpose',
                          required: true,
                          value: _purpose,
                          hint: 'Select a loan purpose',
                          items: const [
                            'Tuition Fee / UKT Semester',
                            'Thesis & Research',
                            'Laptop / Study Hardware',
                            'Living Cost',
                            'Medical Expense',
                            'Business / Venture',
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
                          title: 'Financial & Academic Information',
                          titleChip: StatusChip(
                            'Scoring Engine',
                            background: Color(0xFFEDE9FE),
                            foreground: Color(0xFF6D28D9),
                            fontSize: 10,
                          ),
                          subtitle:
                              'Information used to review your loan application',
                        ),
                        const Divider(height: 28, color: AppColors.divider),
                        AppDropdown(
                          label: 'Home Ownership',
                          required: true,
                          value: _home,
                          hint: 'Select home ownership',
                          items: const ['own', 'rent', 'mortgage'],
                          onChanged: (v) => setState(() => _home = v),
                        ),
                        const SizedBox(height: 16),
                        AppDropdown(
                          label: 'Parent Job',
                          required: true,
                          value: _parentJob,
                          hint: 'Select parent job',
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
                          required: true,
                          value: _residence,
                          hint: 'Select residence type',
                          items: const ['urban', 'rural'],
                          onChanged: (v) => setState(() => _residence = v),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppDropdown(
                                    label: 'Previous Loan',
                                    required: true,
                                    value: _previousLoan,
                                    hint: 'Select',
                                    items: const ['no', 'yes'],
                                    onChanged: (v) =>
                                        setState(() => _previousLoan = v),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppDropdown(
                                    label: 'Working Student',
                                    required: true,
                                    value: _workingStudent,
                                    hint: 'Select work category',
                                    items: const [
                                      'bekerja_karena_butuh',
                                      'bekerja_optional',
                                    ],
                                    onChanged: (v) =>
                                        setState(() => _workingStudent = v),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Payment History (months)',
                          required: true,
                          controller: _paymentHistoryController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Payments per Month (AI model)',
                          required: true,
                          helper:
                              'Masukkan jumlah pembayaran tiap bulan sesuai definisi model.',
                          controller: _modelPaymentHistoryController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                        const SizedBox(height: 16),
                        AppTextField(
                          label: 'Parental Income / Month',
                          required: true,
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
                                required: true,
                                controller: _sksController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Attendance (%)',
                                required: true,
                                controller: _attendanceController,
                                suffixText: '%',
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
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
                                required: true,
                                labelTrailing: Text(
                                  '★ High Honor',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.successText,
                                  ),
                                ),
                                controller: _gpaController,
                                keyboardType: TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Dependents',
                                required: true,
                                controller: _dependentsController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    label: _submitting
                        ? 'Submitting...'
                        : 'Submit Loan Application',
                    variant: AppButtonVariant.gradient,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E56A0), AppColors.primary],
                    ),
                    trailingIcon: Icons.arrow_forward,
                    height: 54,
                    onPressed: _submitting ? null : _submit,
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
    const valueStyle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: Colors.white,
    );
    Widget cell(
      String label,
      String value, {
      bool end = false,
      TextStyle style = valueStyle,
    }) => Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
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
                  style: valueStyle.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              cell(
                'Total Payment',
                formatRupiah(total),
                end: true,
                style: valueStyle.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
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
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: numberColor,
            ),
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
