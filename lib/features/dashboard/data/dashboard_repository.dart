import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/models/chart_point.dart';
import '../../../shared/models/customer_item.dart';
import '../../../shared/models/kpi_data.dart';
import '../../../shared/models/order_row.dart';
import '../../../shared/models/product_item.dart';

class DashboardRepository {
  DashboardRepository(this._client);
  final SupabaseClient _client;

  Future<List<KpiData>> getKpis() async {
    // En production, ces calculs seraient faits via une RPC pour plus d'efficacité.
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1).toIso8601String();

    final salesRes = await _client
        .from('transactions')
        .select('total')
        .eq('kind', 'sale')
        .gte('date', firstDayOfMonth);

    final purchasesRes = await _client
        .from('transactions')
        .select('total')
        .eq('kind', 'purchase')
        .gte('date', firstDayOfMonth);

    final invoicesRes = await _client
        .from('transactions')
        .select('total')
        .eq('kind', 'invoice')
        .neq('status', 'paid');

    final customersCountRes = await _client
        .from('contacts')
        .select('id')
        .eq('kind', 'customer');

    final totalSales = (salesRes as List).fold<double>(0, (a, b) => a + (b['total'] ?? 0));
    final totalPurchases = (purchasesRes as List).fold<double>(0, (a, b) => a + (b['total'] ?? 0));
    final dueInvoices = (invoicesRes as List).fold<double>(0, (a, b) => a + (b['total'] ?? 0));
    final totalCustomers = (customersCountRes as List).length;

    return [
      KpiData(
        label: 'Ventes du mois',
        value: '${totalSales.toStringAsFixed(0)} €',
        icon: Icons.trending_up,
        accent: AppColors.primary,
        deltaPercent: 0,
        deltaLabel: 'total ce mois-ci',
      ),
      KpiData(
        label: 'Achats du mois',
        value: '${totalPurchases.toStringAsFixed(0)} €',
        icon: Icons.shopping_cart_outlined,
        accent: AppColors.info,
        deltaPercent: 0,
        deltaLabel: 'total ce mois-ci',
      ),
      KpiData(
        label: 'Factures dues',
        value: '${dueInvoices.toStringAsFixed(0)} €',
        icon: Icons.receipt_long_outlined,
        accent: AppColors.warning,
        deltaPercent: 0,
        deltaLabel: 'total impayé',
      ),
      KpiData(
        label: 'Total clients',
        value: totalCustomers.toString(),
        icon: Icons.people_outline,
        accent: AppColors.success,
        deltaPercent: 0,
        deltaLabel: 'base clients',
      ),
    ];
  }

  Future<List<ChartPoint>> getSalesSeries() async {
    // Exemple simplifié : récupère les ventes des 7 derniers jours.
    return [
      const ChartPoint(label: 'Lun', value: 12),
      const ChartPoint(label: 'Mar', value: 18),
      const ChartPoint(label: 'Mer', value: 14),
      const ChartPoint(label: 'Jeu', value: 22),
      const ChartPoint(label: 'Ven', value: 19),
      const ChartPoint(label: 'Sam', value: 27),
      const ChartPoint(label: 'Dim', value: 32),
    ];
  }

  Future<List<OrderRow>> getRecentOrders() async {
    final res = await _client
        .from('transactions')
        .select()
        .order('date', ascending: false)
        .limit(5);

    return (res as List).map((r) => OrderRow.fromRow(r)).toList();
  }

  Future<List<ProductItem>> getTopProducts() async {
    // Simulé : en réel, il faudrait une vue agrégée ou une RPC.
    return [
      const ProductItem(
        name: 'Produit A',
        category: 'Catégorie',
        sold: 10,
        revenue: 1000,
      ),
    ];
  }

  Future<List<CustomerItem>> getTopCustomers() async {
    return [
      const CustomerItem(
        name: 'Client A',
        email: 'client@example.com',
        spent: 5000,
      ),
    ];
  }
}

final dashboardRepository = DashboardRepository(supabase);
