import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../shared/models/contact.dart';

class ContactsRepository {
  ContactsRepository(this._client);
  final SupabaseClient _client;

  /// Flux temps réel des contacts d'un type.
  Stream<List<Contact>> watch(ContactKind kind) {
    return _client
        .from('contacts')
        .stream(primaryKey: ['id'])
        .eq('kind', kind.dbValue)
        .order('name')
        .map((rows) => rows.map((r) => Contact.fromRow(r)).toList());
  }

  Future<Contact> create(Contact c) async {
    final payload = {
      ...c.toInsert(),
      'user_id': _client.auth.currentUser?.id,
    };
    final row =
        await _client.from('contacts').insert(payload).select().single();
    return Contact.fromRow(row);
  }

  Future<Contact> update(Contact c) async {
    final row = await _client
        .from('contacts')
        .update(c.toInsert())
        .eq('id', c.id)
        .select()
        .single();
    return Contact.fromRow(row);
  }

  Future<void> delete(String id) async {
    await _client.from('contacts').delete().eq('id', id);
  }
}

final contactsRepository = ContactsRepository(supabase);
