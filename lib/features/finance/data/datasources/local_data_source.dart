import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';

class LocalDataSource {
  static const String boxName = 'transactions';

  Future<void> init() async {
    await Hive.initFlutter();

    // Register Adapter (only once)
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionModelAdapter());
    }

    await Hive.openBox<TransactionModel>(boxName);
  }

  Box<TransactionModel> get _box => Hive.box(boxName);

  Stream<List<TransactionModel>> watch() => _box.watch().map((event) => _box.values.toList());

  Future<void> addTransaction(TransactionModel model) async {
    await _box.put(model.id, model);
  }

  Future<List<TransactionModel>> getAll() async => _box.values.toList();

  Future<void> deleteTransaction(String id) async {
    await _box.delete(id);
  }
}