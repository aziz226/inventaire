import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/expense.dart';
import '../../../../shared/models/savings_movement.dart';
import '../../../../shared/models/transaction.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';
import '../../data/expenses_repository.dart';
import '../../data/savings_repository.dart';

// ── Repositories ────────────────────────────────────────────────────────────

final expensesRepositoryProvider =
    Provider<ExpensesRepository>((_) => expensesRepository);

final savingsRepositoryProvider =
    Provider<SavingsRepository>((_) => savingsRepository);

// ── Streams ─────────────────────────────────────────────────────────────────

final expensesStreamProvider =
    StreamProvider.autoDispose<List<Expense>>((ref) {
  return ref.watch(expensesRepositoryProvider).watch();
});

final expensesProvider = Provider<List<Expense>>((ref) {
  return ref.watch(expensesStreamProvider).asData?.value ?? const [];
});

final expenseByIdProvider = Provider.family<Expense?, String>((ref, id) {
  final list = ref.watch(expensesProvider);
  try {
    return list.firstWhere((e) => e.id == id);
  } catch (_) {
    return null;
  }
});

final savingsStreamProvider =
    StreamProvider.autoDispose<List<SavingsMovement>>((ref) {
  return ref.watch(savingsRepositoryProvider).watch();
});

final savingsProvider = Provider<List<SavingsMovement>>((ref) {
  return ref.watch(savingsStreamProvider).asData?.value ?? const [];
});

/// Solde courant du coffre d'épargne : somme signée de tous les mouvements.
final savingsBalanceProvider = Provider<double>((ref) {
  return ref
      .watch(savingsProvider)
      .fold<double>(0, (a, m) => a + m.signedAmount);
});

// ── Agrégats mensuels ───────────────────────────────────────────────────────

/// Dépenses filtrées sur le mois courant.
final currentMonthExpensesProvider = Provider<List<Expense>>((ref) {
  final now = DateTime.now();
  return ref.watch(expensesProvider).where((e) {
    return e.date.year == now.year && e.date.month == now.month;
  }).toList();
});

final currentMonthExpensesTotalProvider = Provider<double>((ref) {
  return ref
      .watch(currentMonthExpensesProvider)
      .fold<double>(0, (a, e) => a + e.amount);
});

// ── Ventes du mois ────────────────────────────────────────────────────────

/// Toutes les ventes enregistrées sur le mois courant (tous statuts).
final currentMonthSalesProvider = Provider<List<Transaction>>((ref) {
  final now = DateTime.now();
  return ref.watch(transactionsProvider(TransactionKind.sale)).where((t) {
    return t.date.year == now.year && t.date.month == now.month;
  }).toList();
});

/// Total (TTC) des ventes du mois courant — valeur "live" qui se met à
/// jour dès qu'une vente est ajoutée/supprimée.
final currentMonthSalesTotalProvider = Provider<double>((ref) {
  return ref
      .watch(currentMonthSalesProvider)
      .fold<double>(0, (a, t) => a + t.total);
});

final currentMonthSalesCountProvider = Provider<int>((ref) {
  return ref.watch(currentMonthSalesProvider).length;
});

/// Répartition des dépenses par catégorie (mois courant).
final expensesByCategoryProvider = Provider<Map<String, double>>((ref) {
  final map = <String, double>{};
  for (final e in ref.watch(currentMonthExpensesProvider)) {
    map.update(e.category, (v) => v + e.amount, ifAbsent: () => e.amount);
  }
  return map;
});

/// Total des dépenses par mois (12 derniers mois), clé = "YYYY-MM".
final expensesByMonthProvider = Provider<Map<String, double>>((ref) {
  final map = <String, double>{};
  for (final e in ref.watch(expensesProvider)) {
    final key =
        '${e.date.year}-${e.date.month.toString().padLeft(2, '0')}';
    map.update(key, (v) => v + e.amount, ifAbsent: () => e.amount);
  }
  return map;
});
