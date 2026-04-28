import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../shared/models/taxonomy.dart';

/// Repository Supabase pour `categories` ET `brands`.
///
/// Une même implémentation sert les deux — seul le nom de table change.
class TaxonomiesRepository {
  TaxonomiesRepository(this._client);
  final SupabaseClient _client;

  String _table(TaxonomyKind kind) =>
      kind == TaxonomyKind.category ? 'categories' : 'brands';

  Stream<List<Taxonomy>> watch(TaxonomyKind kind) {
    return _client
        .from(_table(kind))
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) => rows.map((r) => _fromRow(r, kind)).toList());
  }

  Future<List<Taxonomy>> list(TaxonomyKind kind) async {
    final rows = await _client
        .from(_table(kind))
        .select()
        .order('created_at', ascending: false);
    return rows.map((r) => _fromRow(r, kind)).toList();
  }

  Future<Taxonomy> create(TaxonomyKind kind, Taxonomy t) async {
    final row = await _client
        .from(_table(kind))
        .insert(_toInsert(t, kind))
        .select()
        .single();
    return _fromRow(row, kind);
  }

  Future<Taxonomy> update(TaxonomyKind kind, Taxonomy t) async {
    final row = await _client
        .from(_table(kind))
        .update(_toInsert(t, kind))
        .eq('id', t.id)
        .select()
        .single();
    return _fromRow(row, kind);
  }

  Future<void> delete(TaxonomyKind kind, String id) async {
    await _client.from(_table(kind)).delete().eq('id', id);
  }

  // -- Mapping ----------------------------------------------------------

  Map<String, dynamic> _toInsert(Taxonomy t, TaxonomyKind kind) {
    final map = <String, dynamic>{
      'name': t.name,
      'description': t.description,
    };
    // user_id est automatiquement rempli côté client — Supabase accepte
    // qu'on l'envoie, mais le plus propre est de laisser la session s'en
    // charger via auth.uid() en `default` si on préfère.
    if (_client.auth.currentUser != null) {
      map['user_id'] = _client.auth.currentUser!.id;
    }
    if (kind == TaxonomyKind.category) {
      map['parent_id'] = t.parentId;
    }
    return map;
  }

  Taxonomy _fromRow(Map<String, dynamic> row, TaxonomyKind kind) {
    return Taxonomy(
      id: row['id'] as String,
      kind: kind,
      parentId: row['parent_id'] as String?,
      name: row['name'] as String,
      description: (row['description'] as String?) ?? '',
      // Les compteurs productCount seront calculés côté UI au besoin.
      productCount: 0,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }
}

final taxonomiesRepository = TaxonomiesRepository(supabase);
