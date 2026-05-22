import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spend_arc/features/finance/data/models/transaction.dart';
import 'package:spend_arc/features/finance/presentation/widgets/add_transaction_sheet.dart';
import '../bloc/transaction_bloc.dart';
import '../widgets/arc_meter.dart';
import '../widgets/custom_line_chart.dart';
import '../widgets/transaction_list.dart';
import '../widgets/particle_burst.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _particleController;
  bool _showParticles = false;

  @override
  void initState() {
    super.initState();
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _particleController.dispose();
    super.dispose();
  }

  void _triggerParticleBurst() {
    setState(() => _showParticles = true);
    _particleController.forward(from: 0).then((_) {
      setState(() => _showParticles = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F1A),
      appBar: AppBar(
        title: const Text("SpendArc", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: BlocConsumer<TransactionBloc, TransactionState>(
        listener: (context, state) {
          if (state is TransactionLoaded && state.success) {
            _triggerParticleBurst();
          }
        },
        builder: (context, state) {
          final transactions = state is TransactionLoaded ? state.transactions : <Transaction>[];

          final totalExpense = transactions
              .where((t) => t.isExpense)
              .fold(0.0, (sum, t) => sum + t.amount);

          final totalIncome = transactions
              .where((t) => !t.isExpense)
              .fold(0.0, (sum, t) => sum + t.amount);

          final balance = totalIncome - totalExpense;
          final expenseRatio = totalIncome > 0 ? (totalExpense / (totalIncome + totalExpense)).clamp(0.0, 1.0) : 0.0;

          return Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Balance Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        children: [
                          const Text("Total Balance", style: TextStyle(fontSize: 16, color: Colors.white70)),
                          Text(
                            "\$${balance.toStringAsFixed(2)}",
                            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Arc Meter + Stats
                    Row(
                      children: [
                        Expanded(
                          child: ArcMeter(percentage: expenseRatio),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                              _buildStatCard("Income", totalIncome, Colors.green),
                              const SizedBox(height: 12),
                              _buildStatCard("Expense", totalExpense, Colors.red),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Line Chart
                    const Text("Spending Trend", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    CustomLineChart(transactions: transactions),

                    const SizedBox(height: 32),

                    // Transactions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Recent Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        TextButton(onPressed: () {}, child: const Text("See All")),
                      ],
                    ),
                    TransactionList(transactions: transactions),
                  ],
                ),
              ),

              // Particle Burst Overlay
              if (_showParticles)
                ParticleBurst(controller: _particleController),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTransactionSheet(context),
        backgroundColor: const Color(0xFF6366F1),
        child: const Icon(Icons.add, size: 32),
      ),
    );
  }

  Widget _buildStatCard(String label, double amount, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(
            "\$${amount.toStringAsFixed(2)}",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  void _showAddTransactionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1A1A2E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: const AddTransactionSheet(),
      ),
    );
  }
}