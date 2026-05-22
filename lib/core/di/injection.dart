import 'dart:developer';
import 'package:get_it/get_it.dart';
import '../../features/finance/finance_injection.dart';

final sl = GetIt.instance;

Future<void> init() async {
  try {
    await initFinanceFeatures();
    log("SpendArc initialized successfully");
  } catch (e) {
    log("Initialization failed: $e");
    rethrow;
  }
}

