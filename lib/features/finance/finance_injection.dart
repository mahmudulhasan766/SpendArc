import 'package:get_it/get_it.dart';
import 'data/datasources/local_data_source.dart';
import 'data/repositories/transaction_repository_impl.dart';
import 'domain/repositories/transaction_repository.dart';
import 'domain/usecases/add_transaction.dart';
import 'domain/usecases/get_transactions.dart';
import 'domain/usecases/delete_transaction.dart' hide DeleteTransaction;
import 'presentation/bloc/transaction_bloc.dart';

final sl = GetIt.instance;

Future<void> initFinanceFeatures() async {
  // ====================== DATA SOURCES ======================
  final localDataSource = LocalDataSource();
  await localDataSource.init();

  sl.registerLazySingleton<LocalDataSource>(() => localDataSource);

  // ====================== REPOSITORIES ======================
  sl.registerLazySingleton<TransactionRepository>(
        () => TransactionRepositoryImpl(sl<LocalDataSource>()),
  );

  // ====================== USE CASES ======================
  sl.registerLazySingleton<AddTransaction>(
        () => AddTransaction(sl<TransactionRepository>()),
  );

  sl.registerLazySingleton<GetTransactions>(
        () => GetTransactions(sl<TransactionRepository>()),
  );

 /* sl.registerLazySingleton<DeleteTransaction>(
        () => DeleteTransaction(sl<TransactionRepository>()),
  );
*/
  // ====================== BLOC ======================
  sl.registerFactory<TransactionBloc>(
        () => TransactionBloc(
      addTransaction: sl<AddTransaction>(),
      getTransactions: sl<GetTransactions>(),
      deleteTransaction: sl<DeleteTransaction>(),
    ),
  );
}