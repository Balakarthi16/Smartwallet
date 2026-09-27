import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/budget_provider.dart';
import '../providers/user_provider.dart';
import '../services/analytics_service.dart';
import '../widgets/financial_chart.dart';
import '../widgets/stat_card.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import '../utils/formatters.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final windowClass = WindowClass.of(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final currency = userProvider.currencySymbol;

    final summary = AnalyticsService.calculateSummary(
      transactions: txProvider.allTransactions,
      budgets: budgetProvider.budgets,
      defaultIncome: userProvider.user?.monthlyIncome ?? 40000.0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Analytics'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Headline summary grid
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Highest Category',
                        value: summary.highestSpendingCategory,
                        subtitle: summary.highestCategoryAmount > 0
                            ? AppFormatters.formatCurrency(summary.highestCategoryAmount, symbol: currency)
                            : 'No expenses',
                        icon: Icons.star_outline_rounded,
                        iconColor: AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Daily Average',
                        value: AppFormatters.formatCurrency(summary.averageDailySpending, symbol: currency),
                        subtitle: 'Current month burn',
                        icon: Icons.today_rounded,
                        iconColor: AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Monthly Income',
                        value: AppFormatters.formatCurrency(summary.monthlyIncome, symbol: currency),
                        subtitle: 'Deposits',
                        icon: Icons.arrow_downward_rounded,
                        iconColor: AppColors.income,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Est. Savings',
                        value: AppFormatters.formatCurrency(summary.estimatedSavings, symbol: currency),
                        subtitle: 'Income - Expense',
                        icon: Icons.savings_outlined,
                        iconColor: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // Smart Spending Insights Section (Requirement 15)
                const Text(
                  'Smart Insights',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkDivider
                          : AppColors.lightDivider,
                    ),
                  ),
                  child: Column(
                    children: summary.smartInsights.map((insight) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 2),
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.lightbulb_outline,
                                size: 14,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                insight,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 28),

                // Chart Sections
                if (windowClass.isExpanded)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildPieChartSection(context, summary, currency),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildBarChartSection(context, summary, currency),
                      ),
                    ],
                  )
                else ...[
                  _buildPieChartSection(context, summary, currency),
                  const SizedBox(height: 28),
                  _buildBarChartSection(context, summary, currency),
                ],
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Chart 1: Expense by Category (Pie Chart)
  Widget _buildPieChartSection(
    BuildContext context,
    FinancialAnalyticsSummary summary,
    String currency,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expenses by Category',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkDivider
                  : AppColors.lightDivider,
            ),
          ),
          child: CategoryPieChart(
            categoryExpenses: summary.categoryExpenses,
            currencySymbol: currency,
          ),
        ),
      ],
    );
  }

  // Chart 2: Income vs Expense Comparison
  Widget _buildBarChartSection(
    BuildContext context,
    FinancialAnalyticsSummary summary,
    String currency,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Cash Flow Comparison',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkDivider
                  : AppColors.lightDivider,
            ),
          ),
          child: IncomeVsExpenseBarChart(
            income: summary.monthlyIncome,
            expense: summary.monthlyExpense,
            currencySymbol: currency,
          ),
        ),
      ],
    );
  }
}

