import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/transaction.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';

const _kind = TransactionKind.purchase;

final purchasesProvider = Provider<List<Transaction>>(
    (ref) => ref.watch(transactionsProvider(_kind)));

final purchaseByIdProvider = Provider.family<Transaction?, String>((ref, id) {
  final all = ref.watch(purchasesProvider);
  try {
    return all.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
});
