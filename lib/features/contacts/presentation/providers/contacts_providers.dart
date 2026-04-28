import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/contact.dart';
import '../../data/contacts_repository.dart';

final contactsRepositoryProvider =
    Provider<ContactsRepository>((_) => contactsRepository);

/// Flux temps réel des contacts par type (customer / supplier).
final contactsStreamProvider = StreamProvider.autoDispose
    .family<List<Contact>, ContactKind>((ref, kind) {
  return ref.watch(contactsRepositoryProvider).watch(kind);
});

/// Liste synchronisée (vide pendant le chargement).
final contactsProvider =
    Provider.family<List<Contact>, ContactKind>((ref, kind) {
  return ref.watch(contactsStreamProvider(kind)).asData?.value ?? const [];
});

/// Recherche libre par nom / email / entreprise.
final contactsQueryProvider =
    StateProvider.family<String, ContactKind>((_, _) => '');

final filteredContactsProvider =
    Provider.family<List<Contact>, ContactKind>((ref, kind) {
  final list = ref.watch(contactsProvider(kind));
  final q = ref.watch(contactsQueryProvider(kind)).toLowerCase();
  if (q.isEmpty) return list;
  return list.where((c) {
    return c.name.toLowerCase().contains(q) ||
        c.email.toLowerCase().contains(q) ||
        c.company.toLowerCase().contains(q);
  }).toList();
});

final contactByIdProvider =
    Provider.family<Contact?, ({ContactKind kind, String id})>((ref, args) {
  final list = ref.watch(contactsProvider(args.kind));
  try {
    return list.firstWhere((c) => c.id == args.id);
  } catch (_) {
    return null;
  }
});
