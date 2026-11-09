import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/theme/app_colors.dart';
import 'package:myapp/routes/app_router.dart';

class NavItem {
  const NavItem(this.icon, this.activeIcon, this.label, this.route);

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;
}

/// Navigasi bawah untuk portal borrower dan investor.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav.borrower({super.key, required this.current}) : items = borrowerItems;
  const AppBottomNav.investor({super.key, required this.current}) : items = investorItems;

  static const borrowerItems = [
    NavItem(Icons.grid_view_rounded, Icons.grid_view_rounded, 'Dashboard', AppRoutes.borrowerDashboard),
    NavItem(Icons.note_add_outlined, Icons.note_add, 'Apply', AppRoutes.applyLoan),
    NavItem(Icons.credit_card_outlined, Icons.credit_card, 'Payments', AppRoutes.payments),
  ];

  static const investorItems = [
    NavItem(Icons.space_dashboard_outlined, Icons.space_dashboard, 'Dashboard', AppRoutes.investorDashboard),
    NavItem(Icons.explore_outlined, Icons.explore, 'Browse', AppRoutes.marketplace),
    NavItem(Icons.pie_chart_outline, Icons.pie_chart, 'Portfolio', AppRoutes.portfolio),
  ];

  final List<NavItem> items;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: i == current ? null : () => context.go(items[i].route),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          i == current ? items[i].activeIcon : items[i].icon,
                          size: 24,
                          color: i == current ? AppColors.primary : AppColors.navInactive,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[i].label,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                            color: i == current ? AppColors.primary : AppColors.navInactive,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
