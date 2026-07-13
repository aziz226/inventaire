import '../widgets/cards/status_chip.dart';
import 'transaction.dart';

class OrderRow {
  const OrderRow({
    required this.reference,
    required this.customer,
    required this.date,
    required this.amount,
    required this.status,
    required this.statusKind,
  });

  final String reference;
  final String customer;
  final DateTime date;
  final double amount;
  final String status;
  final StatusChipKind statusKind;

  factory OrderRow.fromTransaction(Transaction t) {
    return OrderRow(
      reference: t.reference,
      customer: t.contactName,
      date: t.date,
      amount: t.total,
      status: t.status.label,
      statusKind: t.status.chipKind,
    );
  }

  factory OrderRow.fromRow(Map<String, dynamic> row) {
    final t = Transaction.fromRow(row);
    return OrderRow.fromTransaction(t);
  }
}
