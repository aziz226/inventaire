import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/transaction.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';

const _kind = TransactionKind.invoice;

final invoicesProvider = Provider<List<Transaction>>(
    (ref) => ref.watch(transactionsProvider(_kind)));

final invoiceByIdProvider = Provider.family<Transaction?, String>((ref, id) {
  final all = ref.watch(invoicesProvider);
  try {
    return all.firstWhere((t) => t.id == id);
  } catch (_) {
    return null;
  }
});
