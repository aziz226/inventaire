import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/layout/dashboard_scaffold.dart';
import '../features/accounting/presentation/pages/accounting_overview_page.dart';
import '../features/accounting/presentation/pages/expense_form_page.dart';
import '../features/accounting/presentation/pages/expenses_list_page.dart';
import '../features/accounting/presentation/pages/savings_page.dart';
import '../features/auth/presentation/pages/forgot_password_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/otp_page.dart';
import '../features/auth/presentation/pages/signup_page.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/contacts/presentation/pages/contact_detail_page.dart';
import '../features/contacts/presentation/pages/contact_form_page.dart';
import '../features/contacts/presentation/pages/contacts_list_page.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/errors/not_found_page.dart';
import '../features/invoices/presentation/pages/invoice_detail_page.dart';
import '../features/invoices/presentation/pages/invoices_list_page.dart';
import '../features/products/presentation/pages/product_detail_page.dart';
import '../features/products/presentation/pages/product_form_page.dart';
import '../features/products/presentation/pages/products_list_page.dart';
import '../features/purchases/presentation/pages/purchase_detail_page.dart';
import '../features/purchases/presentation/pages/purchases_list_page.dart';
import '../features/reports/presentation/pages/reports_page.dart';
import '../features/sales/presentation/pages/sale_detail_page.dart';
import '../features/sales/presentation/pages/sales_list_page.dart';
import '../features/settings/presentation/pages/settings_page.dart';
import '../features/transactions/presentation/pages/transaction_form_page.dart';
import '../shared/models/transaction.dart' show TransactionKind;
import '../features/taxonomies/presentation/pages/taxonomies_list_page.dart';
import '../features/taxonomies/presentation/pages/taxonomy_detail_page.dart';
import '../features/taxonomies/presentation/pages/taxonomy_form_page.dart';
import '../shared/models/contact.dart';
import '../shared/models/taxonomy.dart';
import 'nav_config.dart';
import 'routes.dart';

/// Pont entre `authStateChangesProvider` et `GoRouter.refreshListenable`
/// pour que le router se réévalue à chaque connexion/déconnexion.
class _AuthRouterListenable extends ChangeNotifier {
  _AuthRouterListenable(Ref ref) {
    ref.listen(
      authStateChangesProvider,
      (_, _) => notifyListeners(),
      fireImmediately: false,
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final listenable = _AuthRouterListenable(ref);

  return GoRouter(
    initialLocation: Routes.dashboard,
    refreshListenable: listenable,
    errorBuilder: (_, _) => const NotFoundPage(),
    redirect: (context, state) {
      final isAuth = ref.read(isAuthenticatedProvider);
      final location = state.matchedLocation;
      final goingToAuth = location.startsWith('/auth');

      if (!isAuth && !goingToAuth) return Routes.login;
      if (isAuth && goingToAuth) return Routes.dashboard;
      return null;
    },
    routes: [
      // Auth routes (no shell).
      GoRoute(
        path: Routes.login,
        builder: (_, _) => const LoginPage(),
      ),
      GoRoute(
        path: Routes.signup,
        builder: (_, _) => const SignupPage(),
      ),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: Routes.otp,
        builder: (_, state) => OtpPage(
          email: state.uri.queryParameters['email'],
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => DashboardScaffold(
          navigationShell: navigationShell,
          sections: navSections,
        ),
        branches: [
          // Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.dashboard,
                builder: (_, _) => const DashboardPage(),
              ),
            ],
          ),
          // Products
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.products,
                builder: (_, _) => const ProductsListPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const ProductFormPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => ProductDetailPage(
                      productId: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => ProductFormPage(
                          productId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Categories
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.categories,
                builder: (_, _) =>
                    const TaxonomiesListPage(kind: TaxonomyKind.category),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, state) => TaxonomyFormPage(
                      kind: TaxonomyKind.category,
                      presetParentId: state.uri.queryParameters['parent'],
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => TaxonomyDetailPage(
                      kind: TaxonomyKind.category,
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => TaxonomyFormPage(
                          kind: TaxonomyKind.category,
                          id: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Brands
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.brands,
                builder: (_, _) =>
                    const TaxonomiesListPage(kind: TaxonomyKind.brand),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) =>
                        const TaxonomyFormPage(kind: TaxonomyKind.brand),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => TaxonomyDetailPage(
                      kind: TaxonomyKind.brand,
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => TaxonomyFormPage(
                          kind: TaxonomyKind.brand,
                          id: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Sales
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.sales,
                builder: (_, _) => const SalesListPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const TransactionFormPage(
                      kind: TransactionKind.sale,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => SaleDetailPage(
                      saleId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Purchases
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.purchases,
                builder: (_, _) => const PurchasesListPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const TransactionFormPage(
                      kind: TransactionKind.purchase,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => PurchaseDetailPage(
                      purchaseId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Invoices
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.invoices,
                builder: (_, _) => const InvoicesListPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const TransactionFormPage(
                      kind: TransactionKind.invoice,
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => InvoiceDetailPage(
                      invoiceId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Customers
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.customers,
                builder: (_, _) =>
                    const ContactsListPage(kind: ContactKind.customer),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) =>
                        const ContactFormPage(kind: ContactKind.customer),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => ContactDetailPage(
                      kind: ContactKind.customer,
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => ContactFormPage(
                          kind: ContactKind.customer,
                          id: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Suppliers
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.suppliers,
                builder: (_, _) =>
                    const ContactsListPage(kind: ContactKind.supplier),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) =>
                        const ContactFormPage(kind: ContactKind.supplier),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (_, state) => ContactDetailPage(
                      kind: ContactKind.supplier,
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (_, state) => ContactFormPage(
                          kind: ContactKind.supplier,
                          id: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Comptabilité — vue d'ensemble
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.accounting,
                builder: (_, _) => const AccountingOverviewPage(),
              ),
            ],
          ),
          // Dépenses
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.expenses,
                builder: (_, _) => const ExpensesListPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    builder: (_, _) => const ExpenseFormPage(),
                  ),
                  GoRoute(
                    path: ':id/edit',
                    builder: (_, state) => ExpenseFormPage(
                      expenseId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          // Coffre épargne
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.savings,
                builder: (_, _) => const SavingsPage(),
              ),
            ],
          ),
          // Reports
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.reports,
                builder: (_, _) => const ReportsPage(),
              ),
            ],
          ),
          // Settings
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (_, _) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
