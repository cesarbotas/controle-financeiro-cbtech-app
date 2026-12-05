import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:controle_financeiro/features/authentication/application/auth_notifier.dart';
import 'package:controle_financeiro/features/authentication/presentation/screens/create_profile_screen.dart';
import 'package:controle_financeiro/features/authentication/presentation/screens/login_screen.dart';
import 'package:controle_financeiro/features/authentication/presentation/screens/setup_pin_screen.dart';
import 'package:controle_financeiro/features/authentication/presentation/screens/welcome_screen.dart';
import 'package:controle_financeiro/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:controle_financeiro/features/settings/presentation/screens/settings_screen.dart';
import 'package:controle_financeiro/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:controle_financeiro/features/accounts/presentation/screens/account_form_screen.dart';
import 'package:controle_financeiro/features/accounts/presentation/screens/account_detail_screen.dart';
import 'package:controle_financeiro/features/accounts/presentation/screens/transfer_screen.dart';
import 'package:controle_financeiro/features/accounts/domain/entities/account.dart';
import 'package:controle_financeiro/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:controle_financeiro/features/transactions/presentation/screens/transaction_form_screen.dart';
import 'package:controle_financeiro/features/transactions/presentation/screens/transaction_detail_screen.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction_entity.dart';
import 'package:controle_financeiro/features/categories/domain/entities/category.dart' show TransactionType;
import 'package:controle_financeiro/features/credit_cards/presentation/screens/credit_cards_screen.dart';
import 'package:controle_financeiro/features/credit_cards/presentation/screens/credit_card_form_screen.dart';
import 'package:controle_financeiro/features/credit_cards/presentation/screens/credit_card_detail_screen.dart';
import 'package:controle_financeiro/features/credit_cards/presentation/screens/credit_card_purchase_form_screen.dart';
import 'package:controle_financeiro/features/credit_cards/presentation/screens/invoice_payment_screen.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/credit_card.dart';
import 'package:controle_financeiro/features/credit_cards/domain/entities/invoice.dart';
import 'package:controle_financeiro/features/reports/presentation/screens/reports_screen.dart';
import 'package:controle_financeiro/features/categories/presentation/screens/categories_screen.dart';
import 'package:controle_financeiro/features/backup/presentation/screens/backup_screen.dart';
import 'package:controle_financeiro/core/router/main_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  final rootNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/welcome',
    redirect: (context, state) {
      final status = authState.status;
      final path = state.uri.path;

      if (status == AuthStateStatus.loading ||
          status == AuthStateStatus.initial) {
        return null;
      }

      final isAuthRoute = path == '/welcome' ||
          path == '/create-profile' ||
          path == '/setup-pin' ||
          path == '/login';
      switch (status) {
        case AuthStateStatus.needsOnboarding:
          if (path != '/create-profile' && path != '/welcome') {
            return '/welcome';
          }
          break;
        case AuthStateStatus.needsPinSetup:
          if (path != '/setup-pin') {
            return '/setup-pin';
          }
          break;
        case AuthStateStatus.locked:
          if (path != '/login') {
            return '/login';
          }
          break;
        case AuthStateStatus.authenticated:
          if (isAuthRoute) {
            return '/dashboard';
          }
          break;
        default:
          break;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/create-profile',
        builder: (context, state) => const CreateProfileScreen(),
      ),
      GoRoute(
        path: '/setup-pin',
        builder: (context, state) => const SetupPinScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/transactions',
                builder: (context, state) => const TransactionsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/credit-cards',
                builder: (context, state) => const CreditCardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/reports',
                builder: (context, state) => const ReportsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => const AccountsScreen(),
      ),
      GoRoute(
        path: '/accounts/form',
        builder: (context, state) {
          final account = state.extra as Account?;
          return AccountFormScreen(account: account);
        },
      ),
      GoRoute(
        path: '/accounts/detail',
        builder: (context, state) {
          final account = state.extra as Account;
          return AccountDetailScreen(account: account);
        },
      ),
      GoRoute(
        path: '/accounts/transfer',
        builder: (context, state) => const TransferScreen(),
      ),
      GoRoute(
        path: '/transactions/form',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is TransactionEntity) {
            return TransactionFormScreen(transaction: extra);
          }
          final type = extra as TransactionType?;
          return TransactionFormScreen(initialType: type);
        },
      ),
      GoRoute(
        path: '/transactions/detail',
        builder: (context, state) {
          final tx = state.extra as TransactionEntity;
          return TransactionDetailScreen(transaction: tx);
        },
      ),
      GoRoute(
        path: '/credit-cards/form',
        builder: (context, state) => const CreditCardFormScreen(),
      ),
      GoRoute(
        path: '/credit-cards/detail',
        builder: (context, state) {
          final card = state.extra as CreditCard;
          return CreditCardDetailScreen(card: card);
        },
      ),
      GoRoute(
        path: '/credit-cards/purchase',
        builder: (context, state) {
          final extra = state.extra;
          if (extra is CreditCardPurchase) {
            return CreditCardPurchaseFormScreen(purchase: extra);
          }
          final card = extra as CreditCard?;
          return CreditCardPurchaseFormScreen(initialCardId: card?.id);
        },
      ),
      GoRoute(
        path: '/credit-cards/pay-invoice',
        builder: (context, state) {
          final inv = state.extra as Invoice;
          return InvoicePaymentScreen(invoice: inv);
        },
      ),
      GoRoute(
        path: '/backup',
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: '/settings/categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
    ],
  );
});
