import 'package:dartz/dartz.dart';
import 'package:spend_arc/core/error/failures.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';

abstract class TransactionRepository {
  Future<Either<Failure, Unit>> addTransaction(Transaction transaction);
  Future<Either<Failure, List<Transaction>>> getAllTransactions();
  Stream<List<Transaction>> watchTransactions();

  Future<Either<Failure, Unit>> deleteTransaction(String id);
}