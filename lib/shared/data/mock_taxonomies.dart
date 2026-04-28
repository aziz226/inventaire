import '../models/taxonomy.dart';

class MockTaxonomies {
  MockTaxonomies._();

  /// Catégories racines + leurs sous-catégories (parentId renseigné).
  static final categories = <Taxonomy>[
    // === Racines ===
    Taxonomy(
      id: 'cat-001',
      kind: TaxonomyKind.category,
      name: 'Électronique',
      description:
          "Ordinateurs, audio, périphériques et accessoires électroniques.",
      productCount: 6,
      createdAt: DateTime(2024, 4, 12),
    ),
    Taxonomy(
      id: 'cat-002',
      kind: TaxonomyKind.category,
      name: 'Mobilier',
      description: 'Chaises, bureaux et mobilier de bureau.',
      productCount: 2,
      createdAt: DateTime(2024, 6, 2),
    ),
    Taxonomy(
      id: 'cat-003',
      kind: TaxonomyKind.category,
      name: 'Bureau',
      description: "Accessoires et équipements pour l'espace de travail.",
      productCount: 1,
      createdAt: DateTime(2024, 9, 18),
    ),
    Taxonomy(
      id: 'cat-004',
      kind: TaxonomyKind.category,
      name: 'Papeterie',
      description: 'Cahiers, stylos et fournitures de bureau.',
      productCount: 1,
      createdAt: DateTime(2024, 11, 4),
    ),

    // === Sous-catégories : Électronique ===
    Taxonomy(
      id: 'cat-001-a',
      kind: TaxonomyKind.category,
      parentId: 'cat-001',
      name: 'Audio',
      description: 'Casques, enceintes, micros et équipements audio.',
      productCount: 1,
      createdAt: DateTime(2024, 4, 15),
    ),
    Taxonomy(
      id: 'cat-001-b',
      kind: TaxonomyKind.category,
      parentId: 'cat-001',
      name: 'Écrans',
      description: 'Moniteurs, écrans incurvés et accessoires vidéo.',
      productCount: 1,
      createdAt: DateTime(2024, 5, 3),
    ),
    Taxonomy(
      id: 'cat-001-c',
      kind: TaxonomyKind.category,
      parentId: 'cat-001',
      name: 'Périphériques',
      description: 'Claviers, souris, webcams et autres périphériques.',
      productCount: 3,
      createdAt: DateTime(2024, 5, 20),
    ),
    Taxonomy(
      id: 'cat-001-d',
      kind: TaxonomyKind.category,
      parentId: 'cat-001',
      name: 'Connectique',
      description: 'Hubs, adaptateurs, câbles USB-C et HDMI.',
      productCount: 1,
      createdAt: DateTime(2024, 7, 8),
    ),

    // === Sous-catégories : Mobilier ===
    Taxonomy(
      id: 'cat-002-a',
      kind: TaxonomyKind.category,
      parentId: 'cat-002',
      name: 'Sièges',
      description: 'Chaises ergonomiques, fauteuils et tabourets.',
      productCount: 1,
      createdAt: DateTime(2024, 6, 5),
    ),
    Taxonomy(
      id: 'cat-002-b',
      kind: TaxonomyKind.category,
      parentId: 'cat-002',
      name: 'Bureaux',
      description: 'Bureaux fixes, assis-debout et modulaires.',
      productCount: 1,
      createdAt: DateTime(2024, 7, 14),
    ),

    // === Sous-catégories : Bureau ===
    Taxonomy(
      id: 'cat-003-a',
      kind: TaxonomyKind.category,
      parentId: 'cat-003',
      name: 'Éclairage',
      description: 'Lampes de bureau, lampadaires et éclairage d\'appoint.',
      productCount: 1,
      createdAt: DateTime(2024, 9, 20),
    ),

    // === Sous-catégories : Papeterie ===
    Taxonomy(
      id: 'cat-004-a',
      kind: TaxonomyKind.category,
      parentId: 'cat-004',
      name: 'Carnets',
      description: 'Carnets de notes, agendas et bloc-notes.',
      productCount: 1,
      createdAt: DateTime(2024, 11, 6),
    ),
    Taxonomy(
      id: 'cat-004-b',
      kind: TaxonomyKind.category,
      parentId: 'cat-004',
      name: 'Écriture',
      description: 'Stylos, crayons et marqueurs.',
      productCount: 0,
      createdAt: DateTime(2024, 11, 12),
    ),
  ];

  /// Marques n'ont pas de hiérarchie.
  static final brands = <Taxonomy>[
    Taxonomy(
      id: 'br-001',
      kind: TaxonomyKind.brand,
      name: 'AudioMax',
      description: "Spécialiste de l'audio haute fidélité sans fil.",
      productCount: 1,
      createdAt: DateTime(2024, 3, 10),
    ),
    Taxonomy(
      id: 'br-002',
      kind: TaxonomyKind.brand,
      name: 'ComfortWorks',
      description: 'Mobilier ergonomique pour professionnels.',
      productCount: 2,
      createdAt: DateTime(2024, 5, 14),
    ),
    Taxonomy(
      id: 'br-003',
      kind: TaxonomyKind.brand,
      name: 'KeySmith',
      description: 'Claviers et souris haut de gamme.',
      productCount: 2,
      createdAt: DateTime(2024, 7, 22),
    ),
    Taxonomy(
      id: 'br-004',
      kind: TaxonomyKind.brand,
      name: 'VisionTech',
      description: 'Écrans et webcams pour créateurs.',
      productCount: 2,
      createdAt: DateTime(2024, 8, 5),
    ),
    Taxonomy(
      id: 'br-005',
      kind: TaxonomyKind.brand,
      name: 'Lumio',
      description: 'Éclairage design pour le bureau.',
      productCount: 1,
      createdAt: DateTime(2025, 1, 12),
    ),
    Taxonomy(
      id: 'br-006',
      kind: TaxonomyKind.brand,
      name: 'PortPlus',
      description: 'Adaptateurs, hubs et connectique.',
      productCount: 1,
      createdAt: DateTime(2025, 2, 28),
    ),
    Taxonomy(
      id: 'br-007',
      kind: TaxonomyKind.brand,
      name: 'ScribeCo',
      description: 'Papeterie premium faite main.',
      productCount: 1,
      createdAt: DateTime(2025, 3, 17),
    ),
  ];
}
