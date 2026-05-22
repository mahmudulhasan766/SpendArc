import 'package:hive_flutter/hive_flutter.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';
part 'transaction_model.g.dart';   // ← Important for code generation

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String category;

  @HiveField(3)
  final String note;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final bool isExpense;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.isExpense,
  });

  // Convert Model → Entity
  Transaction toEntity() {
    return Transaction(
      id: id,
      amount: amount,
      category: category,
      note: note,
      date: date,
      isExpense: isExpense,
    );
  }

  // Convert Entity → Model
  factory TransactionModel.fromEntity(Transaction transaction) {
    return TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      category: transaction.category,
      note: transaction.note,
      date: transaction.date,
      isExpense: transaction.isExpense,
    );
  }
}