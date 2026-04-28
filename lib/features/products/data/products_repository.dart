import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_init.dart';
import '../../../shared/models/product.dart';

class ProductsRepository {
  ProductsRepository(this._client);
  final SupabaseClient _client;

  static const String _bucket = 'product-images';

  /// Stream temps réel des produits de l'utilisateur courant. RLS applique
  /// le filtre par user_id automatiquement.
  Stream<List<Product>> watch() {
    return _client
        .from('products')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map((rows) =>
            rows.reversed.map((r) => Product.fromRow(r)).toList());
  }

  Future<List<Product>> list() async {
    final rows = await _client
        .from('products')
        .select()
        .order('created_at', ascending: false);
    return rows.map((r) => Product.fromRow(r)).toList();
  }

  Future<Product> getById(String id) async {
    final row =
        await _client.from('products').select().eq('id', id).single();
    return Product.fromRow(row);
  }

  Future<Product> create(Product product) async {
    final payload = {
      ..._toInsert(product),
      'user_id': _client.auth.currentUser?.id,
    };
    final row =
        await _client.from('products').insert(payload).select().single();
    return Product.fromRow(row);
  }

  /// Upload une image pour un produit qui n'a pas encore été créé.
  /// Utilise un "draftId" temporaire (préfixé `draft-`) puis, quand
  /// l'upload réussit, retourne l'URL publique. Le fichier restera sous
  /// ce chemin — pas grave, ce n'est qu'un nom de fichier.
  Future<String> uploadNewImage({
    required Uint8List bytes,
    required String extension,
  }) async {
    final draftId = 'draft-${DateTime.now().microsecondsSinceEpoch}';
    return uploadImage(
      productId: draftId,
      bytes: bytes,
      extension: extension,
    );
  }

  Future<Product> update(Product product) async {
    final row = await _client
        .from('products')
        .update(_toInsert(product))
        .eq('id', product.id)
        .select()
        .single();
    return Product.fromRow(row);
  }

  Future<void> delete(String id) async {
    await _client.from('products').delete().eq('id', id);
  }

  // -- Storage ----------------------------------------------------------

  /// Upload une image produit vers le bucket `product-images`. Retourne
  /// l'URL publique à stocker dans `image_url`. Le fichier est placé sous
  /// `<user_id>/<productId>-<timestamp>.<ext>` pour respecter les policies
  /// standards "chaque user écrit dans son dossier".
  Future<String> uploadImage({
    required String productId,
    required Uint8List bytes,
    required String extension,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) {
      throw StateError('Utilisateur non connecté.');
    }
    final ext = _normalizeExtension(extension);
    final path =
        '$userId/$productId-${DateTime.now().millisecondsSinceEpoch}.$ext';
    try {
      await _client.storage.from(_bucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: _contentType(ext),
            ),
          );
    } on StorageException catch (e) {
      throw StateError(
          'Échec de l\'upload : ${e.message}. Vérifiez que le bucket "product-images" existe et que ses policies sont configurées (ré-exécute schema.sql).');
    }
    return _client.storage.from(_bucket).getPublicUrl(path);
  }

  /// Ramène une extension propre (gère les cas où image_picker web donne
  /// un blob sans extension ou le nom complet du fichier).
  String _normalizeExtension(String raw) {
    final cleaned =
        raw.trim().toLowerCase().replaceAll(RegExp(r'^\.+'), '');
    const allowed = {'jpg', 'jpeg', 'png', 'webp', 'gif'};
    if (allowed.contains(cleaned)) return cleaned == 'jpeg' ? 'jpg' : cleaned;
    // si on a reçu un nom complet du style "photo.png"
    if (cleaned.contains('.')) {
      final last = cleaned.split('.').last;
      if (allowed.contains(last)) return last == 'jpeg' ? 'jpg' : last;
    }
    return 'jpg';
  }

  /// Upload depuis un fichier local (mobile / desktop).
  Future<String> uploadImageFile({
    required String productId,
    required File file,
    required String extension,
  }) async {
    final bytes = await file.readAsBytes();
    return uploadImage(
      productId: productId,
      bytes: bytes,
      extension: extension,
    );
  }

  // -- Mapping ----------------------------------------------------------

  Map<String, dynamic> _toInsert(Product p) => {
        'name': p.name,
        'sku': p.sku,
        'category_id': p.categoryId,
        'brand_id': p.brandId,
        'price': p.price,
        'cost': p.cost,
        'stock': p.stock,
        'description': p.description,
        'image_url': p.imageUrl,
      };

  String _contentType(String ext) {
    switch (ext.toLowerCase()) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}

final productsRepository = ProductsRepository(supabase);
