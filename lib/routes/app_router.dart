import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/features/auth/screens/forgot_password_screen.dart';
import 'package:myapp/features/auth/screens/login_screen.dart';
import 'package:myapp/features/auth/screens/preparing_account_screen.dart';
import 'package:myapp/features/auth/screens/role_selection_screen.dart';
import 'package:myapp/features/auth/screens/splash_screen.dart';
import 'package:myapp/features/auth/screens/verification_completed_screen.dart';
import 'package:myapp/features/auth/screens/verify_email_screen.dart';
import 'package:myapp/features/auth/screens/waiting_verification_screen.dart';
import 'package:myapp/features/borrower/screens/apply_loan_screen.dart';
import 'package:myapp/features/borrower/screens/borrower_dashboard_screen.dart';
import 'package:myapp/features/borrower/screens/my_loans_screen.dart';
import 'package:myapp/features/borrower/screens/payment_detail_screen.dart';
import 'package:myapp/features/borrower/screens/payment_gateway_screen.dart';
import 'package:myapp/features/borrower/screens/payments_screen.dart';
import 'package:myapp/features/borrower/screens/score_detail_screen.dart';
import 'package:myapp/features/investor/screens/investor_dashboard_screen.dart';
import 'package:myapp/features/investor/screens/investor_portfolio_screen.dart';
import 'package:myapp/features/investor/screens/loan_marketplace_screen.dart';
import 'package:myapp/features/kyc/screens/borrower_registration_screen.dart';
import 'package:myapp/features/kyc/screens/investor_registration_screen.dart';

/// Semua path halaman. Gunakan konstanta ini, jangan menulis string path langsung.
class AppRoutes {
  AppRoutes._();

  // Auth
  static const splash = '/';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const forgotPasswordInvestor = '/forgot-password/investor';
  static const register = '/register';
  static const verifyEmailBorrower = '/verify-email/borrower';
  static const verifyEmailInvestor = '/verify-email/investor';
  static const waitingBorrower = '/waiting-verification/borrower';
  static const waitingInvestor = '/waiting-verification/investor';
  static const verifiedBorrower = '/verified/borrower';
  static const verifiedInvestor = '/verified/investor';
  static const preparingBorrower = '/preparing/borrower';
  static const preparingInvestor = '/preparing/investor';

  // KYC
  static const registerBorrower = '/register/borrower';
  static const registerInvestor = '/register/investor';

  // Borrower
  static const borrowerDashboard = '/borrower';
  static const applyLoan = '/borrower/apply';
  static const scoreDetail = '/borrower/score';
  static const myLoans = '/borrower/loans';
  static const payments = '/borrower/payments';
  static const paymentDetail = '/borrower/payments/detail';
  static const paymentGateway = '/borrower/payments/gateway';

  // Investor
  static const investorDashboard = '/investor';
  static const marketplace = '/investor/marketplace';
  static const portfolio = '/investor/portfolio';
}

GoRoute _page(String path, Widget screen) =>
    GoRoute(path: path, builder: (context, state) => screen);

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  // TODO(tim): tambahkan `redirect` di sini untuk proteksi halaman
  // berdasarkan token JWT dari core/security setelah API auth siap.
  routes: [
    _page(AppRoutes.splash, const SplashScreen()),
    _page(AppRoutes.login, const LoginScreen()),
    _page(AppRoutes.forgotPassword, const ForgotPasswordScreen()),
    _page(AppRoutes.forgotPasswordInvestor, const ForgotPasswordScreen(isInvestor: true)),
    _page(AppRoutes.register, const RoleSelectionScreen()),
    _page(AppRoutes.registerBorrower, const BorrowerRegistrationScreen()),
    _page(AppRoutes.registerInvestor, const InvestorRegistrationScreen()),
    _page(AppRoutes.verifyEmailBorrower, const VerifyEmailScreen(isInvestor: false)),
    _page(AppRoutes.verifyEmailInvestor, const VerifyEmailScreen(isInvestor: true)),
    _page(AppRoutes.waitingBorrower, const WaitingVerificationScreen(isInvestor: false)),
    _page(AppRoutes.waitingInvestor, const WaitingVerificationScreen(isInvestor: true)),
    _page(AppRoutes.verifiedBorrower, const VerificationCompletedScreen(isInvestor: false)),
    _page(AppRoutes.verifiedInvestor, const VerificationCompletedScreen(isInvestor: true)),
    _page(AppRoutes.preparingBorrower, const PreparingAccountScreen(isInvestor: false)),
    _page(AppRoutes.preparingInvestor, const PreparingAccountScreen(isInvestor: true)),
    _page(AppRoutes.borrowerDashboard, const BorrowerDashboardScreen()),
    _page(AppRoutes.applyLoan, const ApplyLoanScreen()),
    _page(AppRoutes.scoreDetail, const ScoreDetailScreen()),
    _page(AppRoutes.myLoans, const MyLoansScreen()),
    _page(AppRoutes.payments, const PaymentsScreen()),
    _page(AppRoutes.paymentDetail, const PaymentDetailScreen()),
    _page(AppRoutes.paymentGateway, const PaymentGatewayScreen()),
    _page(AppRoutes.investorDashboard, const InvestorDashboardScreen()),
    _page(AppRoutes.marketplace, const LoanMarketplaceScreen()),
    _page(AppRoutes.portfolio, const InvestorPortfolioScreen()),
  ],
);

/// Kembali ke halaman sebelumnya; kalau tidak ada riwayat, ke halaman login.
void safeBack(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(AppRoutes.login);
  }
}
