/// Catégories de dépenses prédéfinies (couvrent 90 % des usages POS).
/// Le champ [Expense.category] reste un `String` libre pour permettre
/// l'ajout futur de catégories personnalisées sans migration.
class ExpenseCategories {
  ExpenseCategories._();

  static const List<String> values = [
    'Salaires',
    'Loyer',
    'Électricité / Eau',
    'Internet / Téléphone',
    'Marketing',
    'Fournitures',
    'Transport',
    'Maintenance',
    'Taxes',
    'Autre',
  ];
}

class Expense {
  const Expense({
    required this.id,
    required this.category,
    required this.description,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    required this.notes,
    required this.createdAt,
    this.receiptUrl,
    this.userId,
  });

  final String id;
  final String? userId;
  final String category;
  final String description;
  final double amount;
  final DateTime date;
  final String paymentMethod;
  final String notes;
  final String? receiptUrl;
  final DateTime createdAt;

  Map<String, dynamic> toInsert() => {
        'category': category,
        'description': description,
        'amount': amount,
        'date': _dateOnly(date),
        'payment_method': paymentMethod,
        'notes': notes,
        'receipt_url': receiptUrl,
      };

  factory Expense.fromRow(Map<String, dynamic> row) => Expense(
        id: row['id'] as String,
        userId: row['user_id'] as String?,
        category: row['category'] as String,
        description: row['description'] as String,
        amount: (row['amount'] as num).toDouble(),
        date: DateTime.parse(row['date'] as String),
        paymentMethod: (row['payment_method'] as String?) ?? 'Espèces',
        notes: (row['notes'] as String?) ?? '',
        receiptUrl: row['receipt_url'] as String?,
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  Expense copyWith({
    String? category,
    String? description,
    double? amount,
    DateTime? date,
    String? paymentMethod,
    String? notes,
    String? receiptUrl,
    bool clearReceipt = false,
  }) {
    return Expense(
      id: id,
      userId: userId,
      category: category ?? this.category,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      receiptUrl: clearReceipt ? null : (receiptUrl ?? this.receiptUrl),
      createdAt: createdAt,
    );
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
