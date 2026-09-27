import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/budget_model.dart';
import '../providers/budget_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import '../widgets/budget_progress.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  void _showSetBudgetDialog(
    BuildContext context, {
    BudgetModel? existingBudget,
  }) {
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currency = userProvider.currencySymbol;

    String selectedCategory = existingBudget?.category ?? AppConstants.categories.first;
    final limitController = TextEditingController(
      text: existingBudget != null
          ? existingBudget.monthlyLimit.toStringAsFixed(0)
          : '5000',
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(existingBudget == null ? 'Set Category Budget' : 'Edit Budget Limit'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (existingBudget == null) ...[
                    const Text(
                      'Category',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: selectedCategory,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      items: AppConstants.categories.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Row(
                            children: [
                              Icon(
                                AppConstants.getCategoryIcon(cat),
                                size: 18,
                                color: AppConstants.getCategoryColor(cat),
                              ),
                              const SizedBox(width: 8),
                              Text(cat),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => selectedCategory = val);
                      },
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    Text(
                      'Category: ${existingBudget.category}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: limitController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Monthly Limit ($currency)',
                      prefixText: '$currency ',
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) return 'Enter a budget limit';
                      final numVal = double.tryParse(val.trim());
                      if (numVal == null || numVal <= 0) return 'Must be greater than 0';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final limit = double.parse(limitController.text.trim());
                  await budgetProvider.setBudget(
                    category: selectedCategory,
                    limit: limit,
                  );
                  if (context.mounted) Navigator.pop(ctx);
                },
                child: const Text('Save Limit'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final windowClass = WindowClass.of(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final currency = userProvider.currencySymbol;

    final now = DateTime.now();
    final monthName = DateFormat('MMMM yyyy').format(now);

    final budgets = budgetProvider.currentMonthBudgets;
    final totalBudget = budgetProvider.totalMonthlyBudget;
    final totalSpent = txProvider.currentMonthExpense;
    final remainingBudget = budgetProvider.calculateRemainingBudget(totalSpent);
    final overallPercentage = budgetProvider.calculateBudgetPercentage(totalSpent);

    final isOverallExceeded = totalSpent > totalBudget;
    final isOverallApproaching = overallPercentage >= 80.0 && !isOverallExceeded;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Budget Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_chart_rounded),
            tooltip: 'Add / Update Budget',
            onPressed: () => _showSetBudgetDialog(context),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContentWidth),
          child: RefreshIndicator(
            onRefresh: () async {
              await budgetProvider.init();
              await txProvider.init();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              // Monthly Header Banner
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        monthName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Monthly Expense Thresholds',
                        style: TextStyle(
                          fontSize: 13,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.tune_rounded, size: 16),
                    label: const Text('Set Budget'),
                    onPressed: () => _showSetBudgetDialog(context),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Total Budget Summary Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isOverallExceeded
                        ? [const Color(0xFF991B1B), const Color(0xFFDC2626)]
                        : (isOverallApproaching
                            ? [const Color(0xFFD97706), const Color(0xFFF59E0B)]
                            : [const Color(0xFF1E1B4B), const Color(0xFF4338CA)]),
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (isOverallExceeded
                              ? AppColors.expense
                              : AppColors.primary)
                          .withOpacity(0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Monthly Budget',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isOverallExceeded
                                ? 'EXCEEDED'
                                : (isOverallApproaching
                                    ? 'WARNING (>80%)'
                                    : 'ON TRACK'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.formatCurrency(totalBudget, symbol: currency),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (overallPercentage / 100).clamp(0.0, 1.0),
                        backgroundColor: Colors.white.withOpacity(0.25),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isOverallExceeded
                              ? Colors.white
                              : (isOverallApproaching
                                  ? const Color(0xFFFEF08A)
                                  : const Color(0xFF34D399)),
                        ),
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Spent So Far',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            Text(
                              AppFormatters.formatCurrency(totalSpent, symbol: currency),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text(
                              'Remaining',
                              style: TextStyle(color: Colors.white70, fontSize: 11),
                            ),
                            Text(
                              AppFormatters.formatCurrency(remainingBudget, symbol: currency),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // Categories Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Category Breakdowns',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${budgets.length} Categories',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (budgets.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.pie_chart_outline, size: 48),
                      const SizedBox(height: 12),
                      const Text(
                        'Set your monthly budget',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _showSetBudgetDialog(context),
                        child: const Text('Add Category Budget'),
                      ),
                    ],
                  ),
                )
              else if (windowClass.isExpanded)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: budgets.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 8,
                    childAspectRatio: 2.8,
                  ),
                  itemBuilder: (context, index) {
                    final b = budgets[index];
                    final spent = budgetProvider.calculateSpentForCategory(
                      b.category,
                      txProvider.allTransactions,
                    );
                    return BudgetProgressCard(
                      budget: b,
                      spent: spent,
                      currencySymbol: currency,
                      onEdit: () =>
                          _showSetBudgetDialog(context, existingBudget: b),
                    );
                  },
                )
              else
                ...budgets.map((b) {
                  final spent = budgetProvider.calculateSpentForCategory(
                    b.category,
                    txProvider.allTransactions,
                  );
                  return BudgetProgressCard(
                    budget: b,
                    spent: spent,
                    currencySymbol: currency,
                    onEdit: () => _showSetBudgetDialog(context, existingBudget: b),
                  );
                }),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    ),
  ),
);
  }
}

