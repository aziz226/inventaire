import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/transaction.dart';
import '../../data/transactions_repository.dart';

final transactionsRepositoryProvider =
    Provider<TransactionsRepository>((_) => transactionsRepository);

/// Flux temps réel des transactions d'un type. Les lignes ne sont PAS
/// incluses (fetch séparé via [transactionLinesProvider] sur la page
/// détail).
final transactionsStreamProvider = StreamProvider.autoDispose
    .family<List<Transaction>, TransactionKind>((ref, kind) {
  return ref.watch(transactionsRepositoryProvider).watch(kind);
});

/// Raccourci pour lire la liste courante (valeur par défaut = liste vide
/// pendant le chargement) sans avoir à gérer AsyncValue partout.
final transactionsProvider =
    Provider.family<List<Transaction>, TransactionKind>((ref, kind) {
  return ref.watch(transactionsStreamProvider(kind)).asData?.value ??
      const [];
});

/// Lignes d'une transaction (pour la page détail uniquement).
final transactionLinesProvider =
    FutureProvider.autoDispose.family<List<TransactionLine>, String>(
  (ref, id) => ref.watch(transactionsRepositoryProvider).getLines(id),
);

// ─────────────────────────────────────────────────────────────────────────────
// Filtres
// ─────────────────────────────────────────────────────────────────────────────

enum TransactionSort {
  dateDesc('Plus récent d\'abord'),
  dateAsc('Plus ancien d\'abord'),
  amountDesc('Montant décroissant'),
  amountAsc('Montant croissant'),
  referenceAsc('Référence A → Z'),
  referenceDesc('Référence Z → A');

  const TransactionSort(this.label);
  final String label;
}

/// Identifiant mois "YYYY-MM" ou `null` pour "Tous".
typedef MonthKey = String;

class TransactionsFilter {
  const TransactionsFilter({
    this.query = '',
    this.month,
    this.status,
    this.sort = TransactionSort.dateDesc,
  });

  final String query;
  final MonthKey? month;
  final TransactionStatus? status;
  final TransactionSort sort;

  bool get isDefault =>
      query.isEmpty &&
      month == null &&
      status == null &&
      sort == TransactionSort.dateDesc;

  TransactionsFilter copyWith({
    String? query,
    MonthKey? month,
    TransactionStatus? status,
    TransactionSort? sort,
    bool clearMonth = false,
    bool clearStatus = false,
  }) {
    return TransactionsFilter(
      query: query ?? this.query,
      month: clearMonth ? null : (month ?? this.month),
      status: clearStatus ? null : (status ?? this.status),
      sort: sort ?? this.sort,
    );
  }
}

class TransactionsFilterNotifier
    extends FamilyNotifier<TransactionsFilter, TransactionKind> {
  @override
  TransactionsFilter build(TransactionKind _) => const TransactionsFilter();

  void setQuery(String q) => state = state.copyWith(query: q);
  void setMonth(MonthKey? m) =>
      state = state.copyWith(month: m, clearMonth: m == null);
  void setStatus(TransactionStatus? s) =>
      state = state.copyWith(status: s, clearStatus: s == null);
  void setSort(TransactionSort s) => state = state.copyWith(sort: s);
  void reset() => state = const TransactionsFilter();
}

final transactionsFilterProvider = NotifierProvider.family<
    TransactionsFilterNotifier,
    TransactionsFilter,
    TransactionKind>(TransactionsFilterNotifier.new);

/// Liste des mois "YYYY-MM" représentés dans les transactions (pour
/// peupler le dropdown Mois), triée du plus récent au plus ancien.
final availableMonthsProvider =
    Provider.family<List<MonthKey>, TransactionKind>((ref, kind) {
  final list = ref.watch(transactionsProvider(kind));
  final keys = list
      .map((t) =>
          '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}')
      .toSet()
      .toList()
    ..sort((a, b) => b.compareTo(a));
  return keys;
});

/// Liste filtrée + triée.
final filteredTransactionsProvider =
    Provider.family<List<Transaction>, TransactionKind>((ref, kind) {
  final all = ref.watch(transactionsProvider(kind));
  final f = ref.watch(transactionsFilterProvider(kind));

  final filtered = all.where((t) {
    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      if (!t.reference.toLowerCase().contains(q) &&
          !t.contactName.toLowerCase().contains(q)) {
        return false;
      }
    }
    if (f.month != null) {
      final key =
          '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
      if (key != f.month) return false;
    }
    if (f.status != null && t.status != f.status) return false;
    return true;
  }).toList();

  switch (f.sort) {
    case TransactionSort.dateDesc:
      filtered.sort((a, b) => b.date.compareTo(a.date));
    case TransactionSort.dateAsc:
      filtered.sort((a, b) => a.date.compareTo(b.date));
    case TransactionSort.amountDesc:
      filtered.sort((a, b) => b.total.compareTo(a.total));
    case TransactionSort.amountAsc:
      filtered.sort((a, b) => a.total.compareTo(b.total));
    case TransactionSort.referenceAsc:
      filtered.sort((a, b) => a.reference.compareTo(b.reference));
    case TransactionSort.referenceDesc:
      filtered.sort((a, b) => b.reference.compareTo(a.reference));
  }
  return filtered;
});

/// Totaux agrégés (utiles pour afficher "X résultats · Y €" sous la toolbar).
class TransactionsSummary {
  const TransactionsSummary({
    required this.count,
    required this.total,
    required this.byStatus,
  });
  final int count;
  final double total;
  final Map<TransactionStatus, double> byStatus;
}

final filteredTransactionsSummaryProvider =
    Provider.family<TransactionsSummary, TransactionKind>((ref, kind) {
  final list = ref.watch(filteredTransactionsProvider(kind));
  final byStatus = <TransactionStatus, double>{};
  var sum = 0.0;
  for (final t in list) {
    sum += t.total;
    byStatus.update(t.status, (v) => v + t.total,
        ifAbsent: () => t.total);
  }
  return TransactionsSummary(
    count: list.length,
    total: sum,
    byStatus: byStatus,
  );
});
