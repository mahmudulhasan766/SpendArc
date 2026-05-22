import 'package:dartz/dartz.dart';
import 'package:spend_arc/core/error/failures.dart';
import 'package:spend_arc/features/finance/data/datasources/local_data_source.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';
import 'package:spend_arc/features/finance/data/models/transaction_model.dart';
import 'package:spend_arc/features/finance/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final LocalDataSource local;

  TransactionRepositoryImpl(this.local);

  @override
  Future<Either<Failure, Unit>> addTransaction(Transaction transaction) async {
    try {
      final model = TransactionModel.fromEntity(transaction);
      await local.addTransaction(model);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Future<Either<Failure, List<Transaction>>> getAllTransactions() async {
    try {
      final models = await local.getAll();
      return Right(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return Left(CacheFailure());
    }
  }

  @override
  Stream<List<Transaction>> watchTransactions() {
    return local.watch().map((models) => models.map((m) => m.toEntity()).toList());
  }

  @override
  Future<Either<Failure, Unit>> deleteTransaction(String id) async {
    try {
      await local.deleteTransaction(id);
      return const Right(unit);
    } catch (e) {
      return Left(CacheFailure());
    }
  }
}