import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:spend_arc/core/usecase/usecase.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';
import '../../domain/usecases/add_transaction.dart';
import '../../domain/usecases/get_transactions.dart';
import '../../domain/usecases/delete_transaction.dart';
import '../../../../core/error/failures.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final AddTransaction addTransaction;
  final GetTransactions getTransactions;
  final DeleteTransaction deleteTransaction;

  TransactionBloc({
    required this.addTransaction,
    required this.getTransactions,
    required this.deleteTransaction,
  }) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddNewTransaction>(_onAddNewTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
  }

  Future<void> _onLoadTransactions(
      LoadTransactions event, Emitter<TransactionState> emit) async {
    emit(TransactionLoading());

    final result = await getTransactions(NoParams());

    result.fold(
          (failure) => emit(TransactionError(failure)),
          (transactions) => emit(TransactionLoaded(transactions: transactions)),
    );
  }

  Future<void> _onAddNewTransaction(
      AddNewTransaction event, Emitter<TransactionState> emit) async {
    final currentState = state;
    if (currentState is! TransactionLoaded) return;

    final previousTransactions = List<Transaction>.from(currentState.transactions);

    // Optimistic Update
    emit(currentState.copyWith(
      transactions: [...previousTransactions, event.transaction],
      isAdding: true,
      success: false,
    ));

    final result = await addTransaction(event.transaction);

    result.fold(
          (failure) {
        // Rollback on failure
        emit(currentState.copyWith(
          transactions: previousTransactions,
          error: failure,
        ));
      },
          (_) {
        emit(currentState.copyWith(
          transactions: [...previousTransactions, event.transaction],
          success: true,
        ));
      },
    );
  }

  Future<void> _onDeleteTransaction(
      DeleteTransaction event, Emitter<TransactionState> emit) async {
    final currentState = state;
    if (currentState is! TransactionLoaded) return;

    final previousTransactions = List<Transaction>.from(currentState.transactions);

    // Optimistic Delete
    final updatedList = previousTransactions.where((t) => t.id != event.id).toList();
    emit(currentState.copyWith(transactions: updatedList));

    // In real app, call delete usecase and rollback if failed
  }
}