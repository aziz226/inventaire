import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:inventaire/features/dashboard/presentation/pages/dashboard_page.dart';

void main() {
  testWidgets('DashboardPage renders title and description',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: DashboardPage())),
      ),
    );

    // Initial frame before FutureProviders settle.
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.textContaining('Welcome back'), findsOneWidget);

    // Let providers resolve their delayed mock data.
    await tester.pump(const Duration(milliseconds: 500));

    // KPI labels should now be visible.
    expect(find.text('Total Sales'), findsOneWidget);
    expect(find.text('New Customers'), findsOneWidget);
  });
}
