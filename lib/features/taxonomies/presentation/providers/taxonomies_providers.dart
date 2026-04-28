import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/taxonomy.dart';
import '../../data/taxonomies_repository.dart';

final taxonomiesRepositoryProvider =
    Provider<TaxonomiesRepository>((_) => taxonomiesRepository);

/// Flux temps réel de toutes les taxonomies (racines + enfants) pour un
/// type donné. Supabase gère la RLS ⇒ on ne voit que les siennes.
final taxonomiesStreamProvider = StreamProvider.autoDispose
    .family<List<Taxonomy>, TaxonomyKind>((ref, kind) {
  return ref.watch(taxonomiesRepositoryProvider).watch(kind);
});

/// Liste courante (synchronisée avec le stream). Retourne une liste vide
/// pendant le chargement pour ne pas casser les widgets qui en dépendent.
final taxonomiesProvider =
    Provider.family<List<Taxonomy>, TaxonomyKind>((ref, kind) {
  return ref.watch(taxonomiesStreamProvider(kind)).asData?.value ?? const [];
});

final taxonomiesQueryProvider =
    StateProvider.family<String, TaxonomyKind>((_, _) => '');

/// Racines filtrées (utilisées dans la liste principale).
final rootTaxonomiesProvider =
    Provider.family<List<Taxonomy>, TaxonomyKind>((ref, kind) {
  final all = ref.watch(taxonomiesProvider(kind));
  final q = ref.watch(taxonomiesQueryProvider(kind)).toLowerCase();
  return all.where((t) {
    if (!t.isRoot) return false;
    if (q.isEmpty) return true;
    return t.name.toLowerCase().contains(q) ||
        t.description.toLowerCase().contains(q);
  }).toList();
});

final subTaxonomiesProvider =
    Provider.family<List<Taxonomy>, ({TaxonomyKind kind, String parentId})>(
        (ref, args) {
  final all = ref.watch(taxonomiesProvider(args.kind));
  return all.where((t) => t.parentId == args.parentId).toList();
});

final subCountProvider =
    Provider.family<int, ({TaxonomyKind kind, String parentId})>(
        (ref, args) => ref.watch(subTaxonomiesProvider(args)).length);

final taxonomyByIdProvider =
    Provider.family<Taxonomy?, ({TaxonomyKind kind, String id})>(
        (ref, args) {
  final list = ref.watch(taxonomiesProvider(args.kind));
  try {
    return list.firstWhere((t) => t.id == args.id);
  } catch (_) {
    return null;
  }
});
