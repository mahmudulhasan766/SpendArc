import 'package:dartz/dartz.dart';
import 'package:spend_arc/core/usecase/usecase.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';
import '../../../../core/error/failures.dart';
import '../repositories/transaction_repository.dart';

class GetTransactions implements UseCase<List<Transaction>, NoParams> {
  final TransactionRepository repository;
  GetTransactions(this.repository);

  @override
  Future<Either<Failure, List<Transaction>>> call(NoParams params) async {
    return await repository.getAllTransactions();
  }
}