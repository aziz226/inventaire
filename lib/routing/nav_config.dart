import 'package:flutter/material.dart';

import '../core/layout/nav_item.dart';
import 'routes.dart';

/// Sections et items affichés dans la barre latérale. L'ordre est important —
/// l'index plat (toutes sections confondues) correspond à la branche dans le
/// `StatefulShellRoute`.
const navSections = <NavSection>[
  NavSection(
    title: 'Principal',
    items: [
      NavItem(
        label: 'Tableau de bord',
        icon: Icons.dashboard_outlined,
        route: Routes.dashboard,
      ),
    ],
  ),
  NavSection(
    title: 'Inventaire',
    items: [
      NavItem(
        label: 'Produits',
        icon: Icons.inventory_2_outlined,
        route: Routes.products,
      ),
      NavItem(
        label: 'Catégories',
        icon: Icons.category_outlined,
        route: Routes.categories,
      ),
      NavItem(
        label: 'Marques',
        icon: Icons.verified_outlined,
        route: Routes.brands,
      ),
    ],
  ),
  NavSection(
    title: 'Transactions',
    items: [
      NavItem(
        label: 'Ventes',
        icon: Icons.point_of_sale_outlined,
        route: Routes.sales,
      ),
      NavItem(
        label: 'Achats',
        icon: Icons.shopping_cart_outlined,
        route: Routes.purchases,
      ),
      NavItem(
        label: 'Factures',
        icon: Icons.receipt_long_outlined,
        route: Routes.invoices,
      ),
    ],
  ),
  NavSection(
    title: 'Contacts',
    items: [
      NavItem(
        label: 'Clients',
        icon: Icons.people_outline,
        route: Routes.customers,
      ),
      NavItem(
        label: 'Fournisseurs',
        icon: Icons.local_shipping_outlined,
        route: Routes.suppliers,
      ),
    ],
  ),
  NavSection(
    title: 'Comptabilité',
    items: [
      NavItem(
        label: 'Vue d\'ensemble',
        icon: Icons.account_balance_outlined,
        route: Routes.accounting,
      ),
      NavItem(
        label: 'Dépenses',
        icon: Icons.payments_outlined,
        route: Routes.expenses,
      ),
      NavItem(
        label: 'Coffre épargne',
        icon: Icons.savings_outlined,
        route: Routes.savings,
      ),
    ],
  ),
  NavSection(
    title: 'Analyses',
    items: [
      NavItem(
        label: 'Rapports',
        icon: Icons.bar_chart_outlined,
        route: Routes.reports,
      ),
    ],
  ),
  NavSection(
    title: 'Système',
    items: [
      NavItem(
        label: 'Paramètres',
        icon: Icons.settings_outlined,
        route: Routes.settings,
      ),
    ],
  ),
];

List<NavItem> flattenedNavItems() =>
    [for (final s in navSections) ...s.items];
