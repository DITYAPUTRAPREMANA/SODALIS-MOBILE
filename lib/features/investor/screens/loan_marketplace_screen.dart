import 'package:flutter/material.dart';

import 'package:myapp/core/widgets/widgets.dart';

class _Listing {
  const _Listing({
    required this.initials,
    required this.name,
    required this.meta,
    required this.amount,
    required this.tenor,
    required this.installment,
    required this.purpose,
    required this.scoreLabel,
    required this.score,
    required this.scoreChip,
    required this.apr,
  });

  final String initials;
  final String name;
  final String meta;
  final String amount;
  final String tenor;
  final String installment;
  final String purpose;
  final String scoreLabel;
  final int score;
  final String scoreChip;
  final String apr;
}

class LoanMarketplaceScreen extends StatefulWidget {
  const LoanMarketplaceScreen({super.key});

  @override
  State<LoanMarketplaceScreen> createState() => _LoanMarketplaceScreenState();
}

class _LoanMarketplaceScreenState extends State<LoanMarketplaceScreen> {
  static const _filters = ['All (24)', 'Pending Funding (4)', 'Active (18)', 'Funded / Paid (2)'];
  static const _listings = [
    _Listing(
      initials: 'B1',
      name: 'Borrower 1',
      meta: 'Udayana • CS • Sem 6',
      amount: 'Rp 5.000.000',
      tenor: '12 Months',
      installment: 'Rp 458.333',
      purpose: 'Thesis & Laptop',
      scoreLabel: 'FICO / AI Score',
      score: 745,
      scoreChip: 'APPROVED',
      apr: '9.5% Est. APR',
    ),
    _Listing(
      initials: 'B5',
      name: 'Borrower 5',
      meta: 'ITB • Electrical Eng • Sem 5',
      amount: 'Rp 4.000.000',
      tenor: '6 Months',
      installment: 'Rp 706.666',
      purpose: 'Tuition Fee (UKT)',
      scoreLabel: 'AI Score',
      score: 780,
      scoreChip: 'TOP TIER',
      apr: '8.9% Est. APR',
    ),
  ];

  int _filter = 1;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final listings = _listings
        .where((l) => q.isEmpty || '${l.name} ${l.meta} ${l.purpose}'.toLowerCase().contains(q))
        .toList();

    return Scaffold(
      bottomNavigationBar: const AppBottomNav.investor(current: 1),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const PortalHeader(isInvestor: true),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  const Row(
                    children: [
                      Expanded(child: Text('Browse Borrowers', style: AppText.h1)),
                      StatusChip(
                        '24 Active',
                        background: AppColors.surfaceHigh,
                        foreground: AppColors.navy,
                        dot: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          onChanged: (v) => setState(() => _query = v),
                          textInputAction: TextInputAction.search,
                          decoration: appInputDecoration(
                            hint: 'Search borrower, campus, major...',
                            prefixIcon: Icons.search,
                            fillColor: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      AppCard(
                        padding: const EdgeInsets.all(13),
                        radius: 12,
                        onTap: () => showComingSoon(context),
                        child: const Icon(Icons.tune, color: AppColors.navy),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilterPills(
                    options: _filters,
                    selected: _filter,
                    onChanged: (i) => setState(() => _filter = i),
                  ),
                  const SizedBox(height: 16),
                  const _ImpactPoolCard(),
                  const SizedBox(height: 16),
                  if (listings.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text('Tidak ada borrower yang cocok.', textAlign: TextAlign.center, style: AppText.body),
                    ),
                  for (final l in listings) ...[
                    _ListingCard(listing: l, onFund: () => showComingSoon(context)),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImpactPoolCard extends StatelessWidget {
  const _ImpactPoolCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      gradient: AppColors.darkCardGradient,
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COMMUNITY IMPACT POOL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF93C5FD),
                    letterSpacing: 0.6,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Empower Next-Gen Engineers & Scholars',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white, height: 1.25),
                ),
                SizedBox(height: 6),
                Text(
                  'Average loan repayment performance on Sodalis reaches 98.2% on-time.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: AppColors.textOnDark),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(AppAssets.photoCommunity, width: 84, height: 84, fit: BoxFit.cover),
          ),
        ],
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing, required this.onFund});

  final _Listing listing;
  final VoidCallback onFund;

  @override
  Widget build(BuildContext context) {
    final l = listing;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(l.initials, size: 50),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(l.name, style: AppText.h3.copyWith(fontSize: 19, fontWeight: FontWeight.w600)),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified, size: 18, color: AppColors.primary),
                      ],
                    ),
                    Text(l.meta, style: AppText.bodySm),
                  ],
                ),
              ),
              const StatusChip.pending('PENDING', fontSize: 10),
            ],
          ),
          const SizedBox(height: 12),
          InfoGrid(
            items: [
              InfoItem('Amount Needed', l.amount, valueSize: 20),
              InfoItem('Tenor', l.tenor, valueSize: 15),
              InfoItem('Installment / mo', l.installment, valueSize: 15),
              InfoItem('Purpose', l.purpose, valueSize: 15),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: '${l.scoreLabel}: ',
                    children: [
                      TextSpan(
                        text: '${l.score}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.text),
                      ),
                    ],
                  ),
                  style: AppText.bodySm.copyWith(color: AppColors.text),
                ),
              ),
              StatusChip.success(l.scoreChip, fontSize: 10),
            ],
          ),
          const SizedBox(height: 8),
          ProgressLine(value: l.score / 850),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.percent, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                l.apr,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppButton(
            label: 'Fund Loan / View Details',
            trailingIcon: Icons.arrow_forward,
            height: 48,
            onPressed: onFund,
          ),
        ],
      ),
    );
  }
}
