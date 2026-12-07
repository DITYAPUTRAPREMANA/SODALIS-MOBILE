import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:myapp/core/supabase_config.dart';
import 'package:myapp/features/auth/services/auth_service.dart';
import 'package:myapp/features/auth/screens/forgot_password_screen.dart';
import 'package:myapp/features/auth/screens/login_screen.dart';
import 'package:myapp/features/auth/screens/role_selection_screen.dart';
import 'package:myapp/features/auth/screens/splash_screen.dart';
import 'package:myapp/features/auth/screens/verify_email_screen.dart';
import 'package:myapp/features/auth/screens/waiting_verification_screen.dart';
import 'package:myapp/features/borrower/screens/apply_loan_screen.dart';
import 'package:myapp/features/borrower/screens/application_status_screen.dart';
import 'package:myapp/features/borrower/screens/borrower_dashboard_screen.dart';
import 'package:myapp/features/borrower/screens/borrower_profile_screen.dart';
import 'package:myapp/features/borrower/screens/my_loans_screen.dart';
import 'package:myapp/features/borrower/screens/payment_detail_screen.dart';
import 'package:myapp/features/borrower/screens/payment_gateway_screen.dart';
import 'package:myapp/features/borrower/screens/payments_screen.dart';
import 'package:myapp/features/investor/screens/investor_dashboard_screen.dart';
import 'package:myapp/features/investor/screens/investor_portfolio_screen.dart';
import 'package:myapp/features/investor/screens/investor_profile_screen.dart';
import 'package:myapp/features/investor/screens/loan_marketplace_screen.dart';
import 'package:myapp/features/investor/screens/score_detail_screen.dart';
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
  static const verifyEmail = '/verify-email';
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
  static const applicationStatus = '/borrower/applications/:loanId/status';
  static const myLoans = '/borrower/loans';
  static const payments = '/borrower/payments';
  static const paymentDetail = '/borrower/payments/detail';
  static const paymentGateway = '/borrower/payments/gateway';
  static const borrowerProfile = '/borrower/profile';

  // Investor
  static const investorDashboard = '/investor';
  static const marketplace = '/investor/marketplace';
  static const portfolio = '/investor/portfolio';
  static const investorProfile = '/investor/profile';
  static const investorScoreDetail = '/investor/loans/:loanId/score';

  static String applicationStatusPath(String loanId) =>
      '/borrower/applications/${Uri.encodeComponent(loanId)}/status';

  static String investorScoreDetailPath(String loanId) =>
      '/investor/loans/${Uri.encodeComponent(loanId)}/score';
}

GoRoute _page(String path, Widget screen) =>
    GoRoute(path: path, builder: (context, state) => screen);

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.splash,
  redirect: (context, state) async {
    final path = state.matchedLocation;
    final isBorrowerRoute =
        path == AppRoutes.borrowerDashboard ||
        path.startsWith('${AppRoutes.borrowerDashboard}/');
    final isInvestorRoute =
        path == AppRoutes.investorDashboard ||
        path.startsWith('${AppRoutes.investorDashboard}/');
    final waitingBorrower = path == AppRoutes.waitingBorrower;
    final waitingInvestor = path == AppRoutes.waitingInvestor;
    if (!isBorrowerRoute &&
        !isInvestorRoute &&
        !waitingBorrower &&
        !waitingInvestor) {
      return null;
    }

    final auth = AuthService.instance;
    if (!SupabaseConfig.isConfigured || auth.currentUser == null) {
      return AppRoutes.login;
    }

    final profile = await auth.currentProfile();
    if (profile == null) return AppRoutes.login;

    final isBorrower = profile.role == AuthRole.borrower.value;
    final isInvestor = profile.role == AuthRole.investor.value;
    if (!isBorrower && !isInvestor) return AppRoutes.login;
    if (isBorrower && (isInvestorRoute || waitingInvestor)) {
      return profile.isVerified
          ? AppRoutes.borrowerDashboard
          : AppRoutes.waitingBorrower;
    }
    if (isInvestor && (isBorrowerRoute || waitingBorrower)) {
      return profile.isVerified
          ? AppRoutes.investorDashboard
          : AppRoutes.waitingInvestor;
    }
    if (!profile.isVerified) {
      if (waitingBorrower || waitingInvestor) return null;
      return isBorrower ? AppRoutes.waitingBorrower : AppRoutes.waitingInvestor;
    }
    if (waitingBorrower || waitingInvestor) {
      return isBorrower
          ? AppRoutes.borrowerDashboard
          : AppRoutes.investorDashboard;
    }
    return null;
  },
  routes: [
    _page(AppRoutes.splash, const SplashScreen()),
    _page(AppRoutes.login, const LoginScreen()),
    _page(AppRoutes.forgotPassword, const ForgotPasswordScreen()),
    _page(
      AppRoutes.forgotPasswordInvestor,
      const ForgotPasswordScreen(isInvestor: true),
    ),
    _page(AppRoutes.register, const RoleSelectionScreen()),
    _page(AppRoutes.registerBorrower, const BorrowerRegistrationScreen()),
    _page(AppRoutes.registerInvestor, const InvestorRegistrationScreen()),
    GoRoute(
      path: AppRoutes.verifyEmail,
      builder: (context, state) {
        final request = state.extra;
        if (request is! AuthOtpRequest) return const LoginScreen();
        return VerifyEmailScreen(request: request);
      },
    ),
    _page(
      AppRoutes.waitingBorrower,
      const WaitingVerificationScreen(isInvestor: false),
    ),
    _page(
      AppRoutes.waitingInvestor,
      const WaitingVerificationScreen(isInvestor: true),
    ),
    _page(AppRoutes.borrowerDashboard, const BorrowerDashboardScreen()),
    _page(AppRoutes.applyLoan, const ApplyLoanScreen()),
    GoRoute(
      path: AppRoutes.applicationStatus,
      builder: (context, state) =>
          ApplicationStatusScreen(loanId: state.pathParameters['loanId']!),
    ),
    _page(AppRoutes.myLoans, const MyLoansScreen()),
    _page(AppRoutes.borrowerProfile, const BorrowerProfileScreen()),
    _page(AppRoutes.payments, const PaymentsScreen()),
    GoRoute(
      path: AppRoutes.paymentDetail,
      builder: (context, state) {
        final installmentId =
            state.uri.queryParameters['installmentId'] ??
            (state.extra is String ? state.extra as String : null);
        return PaymentDetailScreen(installmentId: installmentId);
      },
    ),
    GoRoute(
      path: AppRoutes.paymentGateway,
      builder: (context, state) {
        return PaymentGatewayScreen(paymentExtra: state.extra);
      },
    ),
    _page(AppRoutes.investorDashboard, const InvestorDashboardScreen()),
    _page(AppRoutes.marketplace, const LoanMarketplaceScreen()),
    _page(AppRoutes.portfolio, const InvestorPortfolioScreen()),
    _page(AppRoutes.investorProfile, const InvestorProfileScreen()),
    GoRoute(
      path: AppRoutes.investorScoreDetail,
      builder: (context, state) =>
          InvestorScoreDetailScreen(loanId: state.pathParameters['loanId']!),
    ),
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
