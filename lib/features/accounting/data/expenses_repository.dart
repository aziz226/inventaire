import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../shared/models/expense.dart';

class ExpensesRepository {
  ExpensesRepository(this._client);
  final SupabaseClient _client;

  Stream<List<Expense>> watch() {
    return _client
        .from('expenses')
        .stream(primaryKey: ['id'])
        .order('date')
        .map((rows) =>
            rows.reversed.map((r) => Expense.fromRow(r)).toList());
  }

  Future<Expense> create(Expense e) async {
    final payload = {
      ...e.toInsert(),
      'user_id': _client.auth.currentUser?.id,
    };
    final row =
        await _client.from('expenses').insert(payload).select().single();
    return Expense.fromRow(row);
  }

  Future<Expense> update(Expense e) async {
    final row = await _client
        .from('expenses')
        .update(e.toInsert())
        .eq('id', e.id)
        .select()
        .single();
    return Expense.fromRow(row);
  }

  Future<void> delete(String id) async {
    await _client.from('expenses').delete().eq('id', id);
  }
}

final expensesRepository = ExpensesRepository(supabase);
