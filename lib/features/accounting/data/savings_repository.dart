import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../shared/models/savings_movement.dart';

class SavingsRepository {
  SavingsRepository(this._client);
  final SupabaseClient _client;

  Stream<List<SavingsMovement>> watch() {
    return _client
        .from('savings_movements')
        .stream(primaryKey: ['id'])
        .order('date')
        .map((rows) =>
            rows.reversed.map((r) => SavingsMovement.fromRow(r)).toList());
  }

  Future<SavingsMovement> create(SavingsMovement m) async {
    final payload = {
      ...m.toInsert(),
      'user_id': _client.auth.currentUser?.id,
    };
    final row = await _client
        .from('savings_movements')
        .insert(payload)
        .select()
        .single();
    return SavingsMovement.fromRow(row);
  }

  Future<void> delete(String id) async {
    await _client.from('savings_movements').delete().eq('id', id);
  }
}

final savingsRepository = SavingsRepository(supabase);
