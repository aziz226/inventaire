import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/transaction.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';

const _kind = TransactionKind.sale;

final salesProvider = Provider<List<Transaction>>(
    (ref) => ref.watch(transactionsProvider(_kind)));

final saleByIdProvider = Provider.family<Transaction?, String>((ref, id) {
  final all = ref.watch(salesProvider);
  try {
    return all.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
});
