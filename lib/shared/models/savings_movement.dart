enum SavingsDirection {
  deposit('Dépôt', 'deposit'),
  withdrawal('Retrait', 'withdrawal');

  const SavingsDirection(this.label, this.dbValue);
  final String label;
  final String dbValue;

  static SavingsDirection fromDb(String value) {
    return SavingsDirection.values.firstWhere(
      (d) => d.dbValue == value,
      orElse: () => SavingsDirection.deposit,
    );
  }
}

class SavingsMovement {
  const SavingsMovement({
    required this.id,
    required this.direction,
    required this.amount,
    required this.note,
    required this.date,
    required this.createdAt,
    this.userId,
  });

  final String id;
  final String? userId;
  final SavingsDirection direction;
  final double amount;
  final String note;
  final DateTime date;
  final DateTime createdAt;

  /// Signed amount : `+amount` pour un dépôt, `-amount` pour un retrait.
  double get signedAmount =>
      direction == SavingsDirection.deposit ? amount : -amount;

  Map<String, dynamic> toInsert() => {
        'direction': direction.dbValue,
        'amount': amount,
        'note': note,
        'date': _dateOnly(date),
      };

  factory SavingsMovement.fromRow(Map<String, dynamic> row) => SavingsMovement(
        id: row['id'] as String,
        userId: row['user_id'] as String?,
        direction: SavingsDirection.fromDb(row['direction'] as String),
        amount: (row['amount'] as num).toDouble(),
        note: (row['note'] as String?) ?? '',
        date: DateTime.parse(row['date'] as String),
        createdAt: DateTime.parse(row['created_at'] as String),
      );

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
