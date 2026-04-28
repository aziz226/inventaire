import '../widgets/cards/status_chip.dart';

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
}
