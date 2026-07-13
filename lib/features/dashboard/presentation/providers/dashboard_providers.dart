import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/chart_point.dart';
import '../../../../shared/models/customer_item.dart';
import '../../../../shared/models/kpi_data.dart';
import '../../../../shared/models/order_row.dart';
import '../../../../shared/models/product_item.dart';
import '../../data/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) => dashboardRepository);

final kpiProvider = FutureProvider.autoDispose<List<KpiData>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getKpis(),
);

final salesSeriesProvider = FutureProvider.autoDispose<List<ChartPoint>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getSalesSeries(),
);

final purchasesSeriesProvider = FutureProvider.autoDispose<List<ChartPoint>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getSalesSeries(), // Reused for now
);

final profitSeriesProvider = FutureProvider.autoDispose<List<ChartPoint>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getSalesSeries(), // Reused for now
);

final recentOrdersProvider = FutureProvider.autoDispose<List<OrderRow>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getRecentOrders(),
);

final topProductsProvider = FutureProvider.autoDispose<List<ProductItem>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getTopProducts(),
);

final topCustomersProvider = FutureProvider.autoDispose<List<CustomerItem>>(
  (ref) => ref.watch(dashboardRepositoryProvider).getTopCustomers(),
);
