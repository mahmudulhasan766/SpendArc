part of 'transaction_bloc.dart';

abstract class TransactionState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionLoaded extends TransactionState {
  final List<Transaction> transactions;
  final bool isAdding;
  final bool success;
  final Failure? error;

  TransactionLoaded({
    required this.transactions,
    this.isAdding = false,
    this.success = false,
    this.error,
  });

  TransactionLoaded copyWith({
    List<Transaction>? transactions,
    bool? isAdding,
    bool? success,
    Failure? error,
  }) {
    return TransactionLoaded(
      transactions: transactions ?? this.transactions,
      isAdding: isAdding ?? this.isAdding,
      success: success ?? this.success,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [transactions, isAdding, success, error];
}

class TransactionError extends TransactionState {
  final Failure failure;
  TransactionError(this.failure);

  @override
  List<Object?> get props => [failure];
}