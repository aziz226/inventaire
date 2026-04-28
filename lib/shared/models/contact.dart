/// Shared model for Customer and Supplier — both are contacts with the same
/// fields. A `kind` discriminates between them for display and filtering.
enum ContactKind {
  customer('customer'),
  supplier('supplier');

  const ContactKind(this.dbValue);
  final String dbValue;

  static ContactKind fromDb(String value) => ContactKind.values
      .firstWhere((k) => k.dbValue == value, orElse: () => customer);
}

class Contact {
  const Contact({
    required this.id,
    required this.kind,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
    required this.city,
    required this.country,
    required this.totalAmount,
    required this.transactionCount,
    required this.createdAt,
    this.userId,
  });

  final String id;
  final String? userId;
  final ContactKind kind;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String city;
  final String country;
  final double totalAmount;
  final int transactionCount;
  final DateTime createdAt;

  Map<String, dynamic> toInsert() => {
        'kind': kind.dbValue,
        'name': name,
        'email': email,
        'phone': phone,
        'company': company,
        'city': city,
        'country': country,
      };

  factory Contact.fromRow(Map<String, dynamic> row) => Contact(
        id: row['id'] as String,
        userId: row['user_id'] as String?,
        kind: ContactKind.fromDb(row['kind'] as String),
        name: row['name'] as String,
        email: (row['email'] as String?) ?? '',
        phone: (row['phone'] as String?) ?? '',
        company: (row['company'] as String?) ?? '',
        city: (row['city'] as String?) ?? '',
        country: (row['country'] as String?) ?? '',
        totalAmount: 0,
        transactionCount: 0,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  Contact copyWith({
    String? name,
    String? email,
    String? phone,
    String? company,
    String? city,
    String? country,
  }) {
    return Contact(
      id: id,
      userId: userId,
      kind: kind,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      city: city ?? this.city,
      country: country ?? this.country,
      totalAmount: totalAmount,
      transactionCount: transactionCount,
      createdAt: createdAt,
    );
  }

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}
