import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/chart_point.dart';
import '../../../../shared/models/customer_item.dart';
import '../../../../shared/models/kpi_data.dart';
import '../../../../shared/models/order_row.dart';
import '../../../../shared/models/product_item.dart';
import '../../data/mock/dashboard_mock_data.dart';

/// Simulates latency so the UI exercises its loading states (swappable for
/// a real API later without touching widgets).
Future<T> _delay<T>(T value) =>
    Future.delayed(const Duration(milliseconds: 350), () => value);

final kpiProvider = FutureProvider.autoDispose<List<KpiData>>(
  (ref) => _delay(kpiMock),
);

final salesSeriesProvider = FutureProvider.autoDispose<List<ChartPoint>>(
  (ref) => _delay(salesSeriesMock),
);

final purchasesSeriesProvider = FutureProvider.autoDispose<List<ChartPoint>>(
  (ref) => _delay(purchasesSeriesMock),
);

final profitSeriesProvider = FutureProvider.autoDispose<List<ChartPoint>>(
  (ref) => _delay(profitSeriesMock),
);

final recentOrdersProvider = FutureProvider.autoDispose<List<OrderRow>>(
  (ref) => _delay(recentOrdersMock),
);

final topProductsProvider = FutureProvider.autoDispose<List<ProductItem>>(
  (ref) => _delay(topProductsMock),
);

final topCustomersProvider = FutureProvider.autoDispose<List<CustomerItem>>(
  (ref) => _delay(topCustomersMock),
);
