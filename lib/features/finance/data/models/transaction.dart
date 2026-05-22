import 'package:equatable/equatable.dart';

class Transaction extends Equatable {
  final String id;
  final double amount;
  final String category;
  final String note;
  final DateTime date;
  final bool isExpense;

  const Transaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.isExpense,
  });

  @override
  List<Object?> get props => [id, amount, category, note, date, isExpense];
}
