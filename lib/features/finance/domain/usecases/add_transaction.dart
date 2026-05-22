import 'package:dartz/dartz.dart';
import 'package:spend_arc/core/usecase/usecase.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';
import '../../../../core/error/failures.dart';
import '../repositories/transaction_repository.dart';

class AddTransaction implements UseCase<Unit, Transaction> {
  final TransactionRepository repository;
  AddTransaction(this.repository);

  @override
  Future<Either<Failure, Unit>> call(Transaction transaction) async {
    return await repository.addTransaction(transaction);
  }
}