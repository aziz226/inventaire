import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/chart_point.dart';
import '../../../../shared/models/customer_item.dart';
import '../../../../shared/models/kpi_data.dart';
import '../../../../shared/models/order_row.dart';
import '../../../../shared/models/product_item.dart';
import '../../../../shared/widgets/cards/status_chip.dart';

const kpiMock = <KpiData>[
  KpiData(
    label: 'Total des ventes',
    value: '48 532 €',
    icon: Icons.trending_up,
    accent: AppColors.primary,
    deltaPercent: 12.5,
    deltaLabel: 'vs mois dernier',
  ),
  KpiData(
    label: 'Total des achats',
    value: '27 845 €',
    icon: Icons.shopping_cart_outlined,
    accent: AppColors.info,
    deltaPercent: -3.2,
    deltaLabel: 'vs mois dernier',
  ),
  KpiData(
    label: 'Factures dues',
    value: '9 120 €',
    icon: Icons.receipt_long_outlined,
    accent: AppColors.warning,
    deltaPercent: 8.1,
    deltaLabel: 'vs mois dernier',
  ),
  KpiData(
    label: 'Nouveaux clients',
    value: '1 284',
    icon: Icons.people_outline,
    accent: AppColors.success,
    deltaPercent: 4.6,
    deltaLabel: 'vs mois dernier',
  ),
];

const salesSeriesMock = <ChartPoint>[
  ChartPoint(label: 'Janv.', value: 12),
  ChartPoint(label: 'Févr.', value: 18),
  ChartPoint(label: 'Mars', value: 14),
  ChartPoint(label: 'Avr.', value: 22),
  ChartPoint(label: 'Mai', value: 19),
  ChartPoint(label: 'Juin', value: 27),
  ChartPoint(label: 'Juil.', value: 32),
  ChartPoint(label: 'Août', value: 28),
  ChartPoint(label: 'Sept.', value: 35),
  ChartPoint(label: 'Oct.', value: 31),
  ChartPoint(label: 'Nov.', value: 40),
  ChartPoint(label: 'Déc.', value: 48),
];

const purchasesSeriesMock = <ChartPoint>[
  ChartPoint(label: 'Janv.', value: 8),
  ChartPoint(label: 'Févr.', value: 11),
  ChartPoint(label: 'Mars', value: 9),
  ChartPoint(label: 'Avr.', value: 15),
  ChartPoint(label: 'Mai', value: 13),
  ChartPoint(label: 'Juin', value: 17),
  ChartPoint(label: 'Juil.', value: 21),
  ChartPoint(label: 'Août', value: 19),
  ChartPoint(label: 'Sept.', value: 24),
  ChartPoint(label: 'Oct.', value: 22),
  ChartPoint(label: 'Nov.', value: 28),
  ChartPoint(label: 'Déc.', value: 31),
];

const profitSeriesMock = <ChartPoint>[
  ChartPoint(label: 'Lun', value: 2.4),
  ChartPoint(label: 'Mar', value: 3.1),
  ChartPoint(label: 'Mer', value: 2.8),
  ChartPoint(label: 'Jeu', value: 4.2),
  ChartPoint(label: 'Ven', value: 3.9),
  ChartPoint(label: 'Sam', value: 5.1),
  ChartPoint(label: 'Dim', value: 4.7),
];

final recentOrdersMock = <OrderRow>[
  OrderRow(
    reference: 'FAC-001',
    customer: 'Olivia Martin',
    date: DateTime(2026, 4, 14),
    amount: 1299.00,
    status: 'Payé',
    statusKind: StatusChipKind.success,
  ),
  OrderRow(
    reference: 'FAC-002',
    customer: 'Liam Bennett',
    date: DateTime(2026, 4, 13),
    amount: 459.50,
    status: 'En attente',
    statusKind: StatusChipKind.warning,
  ),
  OrderRow(
    reference: 'FAC-003',
    customer: 'Ava Thompson',
    date: DateTime(2026, 4, 13),
    amount: 2150.75,
    status: 'Payé',
    statusKind: StatusChipKind.success,
  ),
  OrderRow(
    reference: 'FAC-004',
    customer: 'Noah Carter',
    date: DateTime(2026, 4, 12),
    amount: 320.00,
    status: 'Remboursé',
    statusKind: StatusChipKind.danger,
  ),
  OrderRow(
    reference: 'FAC-005',
    customer: 'Mia Rodriguez',
    date: DateTime(2026, 4, 11),
    amount: 870.25,
    status: 'En attente',
    statusKind: StatusChipKind.warning,
  ),
];

const topProductsMock = <ProductItem>[
  ProductItem(
    name: 'Casque sans fil Pro',
    category: 'Électronique',
    sold: 342,
    revenue: 51300.00,
  ),
  ProductItem(
    name: 'Chaise ergonomique',
    category: 'Mobilier',
    sold: 189,
    revenue: 37800.00,
  ),
  ProductItem(
    name: 'Clavier mécanique RGB',
    category: 'Électronique',
    sold: 276,
    revenue: 27600.00,
  ),
  ProductItem(
    name: 'Bureau assis-debout',
    category: 'Mobilier',
    sold: 98,
    revenue: 24500.00,
  ),
];

const topCustomersMock = <CustomerItem>[
  CustomerItem(
    name: 'Emma Watson',
    email: 'emma@dreamspos.co',
    spent: 12840.00,
  ),
  CustomerItem(
    name: 'Daniel Craig',
    email: 'dan.craig@example.com',
    spent: 9420.50,
  ),
  CustomerItem(
    name: 'Scarlett Johansson',
    email: 'sj@example.com',
    spent: 7890.25,
  ),
  CustomerItem(
    name: 'Tom Hardy',
    email: 'th@example.com',
    spent: 6250.00,
  ),
];
