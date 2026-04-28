import '../widgets/cards/status_chip.dart';

enum TransactionKind {
  sale('sale', 'Vente'),
  purchase('purchase', 'Achat'),
  invoice('invoice', 'Facture');

  const TransactionKind(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static TransactionKind fromDb(String value) =>
      TransactionKind.values.firstWhere((k) => k.dbValue == value,
          orElse: () => TransactionKind.sale);
}

enum TransactionStatus {
  paid('paid', 'Payé', StatusChipKind.success),
  pending('pending', 'En attente', StatusChipKind.warning),
  overdue('overdue', 'En retard', StatusChipKind.danger),
  refunded('refunded', 'Remboursé', StatusChipKind.danger),
  received('received', 'Reçu', StatusChipKind.success),
  cancelled('cancelled', 'Annulé', StatusChipKind.danger);

  const TransactionStatus(this.dbValue, this.label, this.chipKind);
  final String dbValue;
  final String label;
  final StatusChipKind chipKind;

  static TransactionStatus fromDb(String value) =>
      TransactionStatus.values.firstWhere((s) => s.dbValue == value,
          orElse: () => TransactionStatus.pending);

  /// Statuts pertinents pour un type de transaction donné (évite de
  /// proposer "Reçu" sur une vente par exemple).
  static List<TransactionStatus> forKind(TransactionKind kind) {
    switch (kind) {
      case TransactionKind.sale:
      case TransactionKind.invoice:
        return const [paid, pending, overdue, refunded, cancelled];
      case TransactionKind.purchase:
        return const [received, pending, cancelled];
    }
  }
}

class TransactionLine {
  const TransactionLine({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    this.id,
    this.transactionId,
    this.productId,
  });

  final String? id;
  final String? transactionId;
  final String? productId;
  final String productName;
  final int quantity;
  final double unitPrice;

  double get subtotal => quantity * unitPrice;

  Map<String, dynamic> toInsert(String transactionId) => {
        'transaction_id': transactionId,
        'product_id': productId,
        'product_name': productName,
        'quantity': quantity,
        'unit_price': unitPrice,
      };

  factory TransactionLine.fromRow(Map<String, dynamic> row) =>
      TransactionLine(
        id: row['id'] as String?,
        transactionId: row['transaction_id'] as String?,
        productId: row['product_id'] as String?,
        productName: row['product_name'] as String,
        quantity: (row['quantity'] as num).toInt(),
        unitPrice: (row['unit_price'] as num).toDouble(),
      );

  TransactionLine copyWith({
    String? productId,
    String? productName,
    int? quantity,
    double? unitPrice,
  }) {
    return TransactionLine(
      id: id,
      transactionId: transactionId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
    );
  }
}

class Transaction {
  const Transaction({
    required this.id,
    required this.kind,
    required this.reference,
    required this.contactName,
    required this.date,
    required this.total,
    required this.itemCount,
    required this.tax,
    required this.status,
    required this.paymentMethod,
    required this.notes,
    required this.createdAt,
    this.contactId,
    this.lines = const [],
    this.userId,
  });

  final String id;
  final String? userId;
  final TransactionKind kind;
  final String reference;

  final String? contactId;
  final String contactName; // snapshot pour l'affichage dans la liste

  final DateTime date;

  /// Montant **total** (sous-total + taxe), calculé côté client et
  /// dénormalisé sur la ligne transactions pour éviter un JOIN à chaque
  /// affichage de liste.
  final double total;

  /// Nombre total d'unités (somme des quantités), idem dénormalisé.
  final int itemCount;

  final double tax;
  final TransactionStatus status;
  final String paymentMethod;
  final String notes;
  final DateTime createdAt;

  /// Lignes chargées à la demande (utiliser [TransactionsRepository.getLines]).
  /// Vide par défaut dans les flux de liste.
  final List<TransactionLine> lines;

  double get subtotal => total - tax;

  /// Alias historique pour compatibilité avec le widget partagé
  /// `TransactionsTable` / `TransactionDetail`.
  String get counterpartyName => contactName;

  Map<String, dynamic> toInsert() => {
        'kind': kind.dbValue,
        'reference': reference,
        'contact_id': contactId,
        'contact_name': contactName,
        'date': _dateOnly(date),
        'tax': tax,
        'total': total,
        'item_count': itemCount,
        'status': status.dbValue,
        'payment_method': paymentMethod,
        'notes': notes,
      };

  factory Transaction.fromRow(
    Map<String, dynamic> row, {
    List<TransactionLine> lines = const [],
  }) {
    return Transaction(
      id: row['id'] as String,
      userId: row['user_id'] as String?,
      kind: TransactionKind.fromDb(row['kind'] as String),
      reference: row['reference'] as String,
      contactId: row['contact_id'] as String?,
      contactName: (row['contact_name'] as String?) ?? '',
      date: DateTime.parse(row['date'] as String),
      tax: (row['tax'] as num?)?.toDouble() ?? 0,
      total: (row['total'] as num?)?.toDouble() ?? 0,
      itemCount: (row['item_count'] as num?)?.toInt() ?? 0,
      status: TransactionStatus.fromDb(row['status'] as String),
      paymentMethod: (row['payment_method'] as String?) ?? 'Espèces',
      notes: (row['notes'] as String?) ?? '',
      createdAt: DateTime.parse(row['created_at'] as String),
      lines: lines,
    );
  }

  Transaction copyWith({
    String? reference,
    String? contactId,
    String? contactName,
    DateTime? date,
    double? tax,
    double? total,
    int? itemCount,
    TransactionStatus? status,
    String? paymentMethod,
    String? notes,
    List<TransactionLine>? lines,
  }) {
    return Transaction(
      id: id,
      userId: userId,
      kind: kind,
      reference: reference ?? this.reference,
      contactId: contactId ?? this.contactId,
      contactName: contactName ?? this.contactName,
      date: date ?? this.date,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      lines: lines ?? this.lines,
    );
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
