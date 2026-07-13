import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../shared/models/transaction.dart';

/// Repository partagé pour Ventes / Achats / Factures.
/// Une seule table Supabase `transactions` avec colonne `kind`.
class TransactionsRepository {
  TransactionsRepository(this._client);
  final SupabaseClient _client;

  /// Flux temps réel des transactions d'un type donné.
  Stream<List<Transaction>> watch(TransactionKind kind) {
    return _client
        .from('transactions')
        .stream(primaryKey: ['id'])
        .eq('kind', kind.dbValue)
        .order('date')
        .map((rows) =>
            rows.reversed.map((r) => Transaction.fromRow(r)).toList());
  }

  /// Récupère une transaction avec ses lignes (pour la page détail).
  Future<Transaction> getWithLines(String id) async {
    final headerRow =
        await _client.from('transactions').select().eq('id', id).single();
    final lineRows = await _client
        .from('transaction_lines')
        .select()
        .eq('transaction_id', id);
    final lines =
        lineRows.map((r) => TransactionLine.fromRow(r)).toList();
    return Transaction.fromRow(headerRow, lines: lines);
  }

  Future<List<TransactionLine>> getLines(String transactionId) async {
    final rows = await _client
        .from('transaction_lines')
        .select()
        .eq('transaction_id', transactionId);
    return rows.map((r) => TransactionLine.fromRow(r)).toList();
  }

  /// Crée une transaction + ses lignes. Le total et item_count sont
  /// calculés côté client avant insert pour rester cohérents.
  Future<Transaction> create({
    required Transaction header,
    required List<TransactionLine> lines,
  }) async {
    // Calcul denormalisé
    final subtotal = lines.fold<double>(0, (a, l) => a + l.subtotal);
    final itemCount = lines.fold<int>(0, (a, l) => a + l.quantity);
    final h = header.copyWith(
      total: subtotal + header.tax,
      itemCount: itemCount,
    );

    final payload = {
      ...h.toInsert(),
      'user_id': _client.auth.currentUser?.id,
    };
    final headerRow = await _client
        .from('transactions')
        .insert(payload)
        .select()
        .single();
    final created = Transaction.fromRow(headerRow);

    if (lines.isNotEmpty) {
      final lineRows = lines.map((l) => l.toInsert(created.id)).toList();
      await _client.from('transaction_lines').insert(lineRows);

      // Mise à jour du stock (en réel, privilégier une RPC ou un Trigger SQL)
      for (final line in lines) {
        if (line.productId != null) {
          try {
            final productRes = await _client
                .from('products')
                .select('stock')
                .eq('id', line.productId!)
                .single();
            final currentStock = (productRes['stock'] as num).toInt();
            final factor = (header.kind == TransactionKind.sale ||
                    header.kind == TransactionKind.invoice)
                ? -1
                : 1;
            final newStock = currentStock + (line.quantity * factor);

            await _client
                .from('products')
                .update({'stock': newStock}).eq('id', line.productId!);
          } catch (e) {
            // On log l'erreur mais on ne bloque pas la création de la transaction
            print('Erreur mise à jour stock : $e');
          }
        }
      }
    }

    final reloadedLines = await getLines(created.id);
    return created.copyWith(lines: reloadedLines);
  }

  /// Met à jour l'en-tête (status, date, notes…). Pour modifier les
  /// lignes, supprimer puis recréer la transaction.
  Future<Transaction> updateHeader(Transaction txn) async {
    final row = await _client
        .from('transactions')
        .update(txn.toInsert())
        .eq('id', txn.id)
        .select()
        .single();
    return Transaction.fromRow(row);
  }

  Future<void> updateStatus(String id, TransactionStatus status) async {
    await _client
        .from('transactions')
        .update({'status': status.dbValue}).eq('id', id);
  }

  Future<void> delete(String id) async {
    // Les lignes sont supprimées en cascade via la FK on delete cascade.
    await _client.from('transactions').delete().eq('id', id);
  }

  /// Génère une prochaine référence basée sur le préfixe du type.
  /// Pattern : VNT-20260417-0001 etc.
  String generateReference(TransactionKind kind) {
    final prefix = switch (kind) {
      TransactionKind.sale => 'VNT',
      TransactionKind.purchase => 'ACH',
      TransactionKind.invoice => 'FAC',
    };
    final now = DateTime.now();
    final date =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
    final suffix = (now.millisecondsSinceEpoch % 10000)
        .toString()
        .padLeft(4, '0');
    return '$prefix-$date-$suffix';
  }
}

final transactionsRepository = TransactionsRepository(supabase);
