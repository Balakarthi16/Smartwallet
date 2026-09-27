import '../models/transaction_model.dart';
import '../models/budget_model.dart';

class FinancialAnalyticsSummary {
  final double totalIncome;
  final double totalExpense;
  final double netBalance;
  final double monthlyIncome;
  final double monthlyExpense;
  final double totalBudget;
  final double remainingBudget;
  final double budgetUsagePercentage;
  final double averageDailySpending;
  final String highestSpendingCategory;
  final double highestCategoryAmount;
  final double estimatedSavings;
  final Map<String, double> categoryExpenses;
  final List<String> smartInsights;

  FinancialAnalyticsSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.monthlyIncome,
    required this.monthlyExpense,
    required this.totalBudget,
    required this.remainingBudget,
    required this.budgetUsagePercentage,
    required this.averageDailySpending,
    required this.highestSpendingCategory,
    required this.highestCategoryAmount,
    required this.estimatedSavings,
    required this.categoryExpenses,
    required this.smartInsights,
  });
}

class AnalyticsService {
  static FinancialAnalyticsSummary calculateSummary({
    required List<TransactionModel> transactions,
    required List<BudgetModel> budgets,
    double defaultIncome = 0.0,
  }) {
    final now = DateTime.now();
    double totalInc = 0.0;
    double totalExp = 0.0;
    double monthlyInc = 0.0;
    double monthlyExp = 0.0;

    final Map<String, double> categoryExpenses = {};

    for (final t in transactions) {
      if (t.isIncome) {
        totalInc += t.amount;
        if (t.date.month == now.month && t.date.year == now.year) {
          monthlyInc += t.amount;
        }
      } else {
        totalExp += t.amount;
        if (t.date.month == now.month && t.date.year == now.year) {
          monthlyExp += t.amount;
          categoryExpenses[t.category] =
              (categoryExpenses[t.category] ?? 0.0) + t.amount;
        }
      }
    }

    if (monthlyInc == 0.0 && defaultIncome > 0) {
      monthlyInc = defaultIncome;
      totalInc += defaultIncome;
    }

    final netBalance = totalInc - totalExp;

    double totalMonthlyBudget = 0.0;
    for (final b in budgets) {
      if (b.month == now.month && b.year == now.year) {
        totalMonthlyBudget += b.monthlyLimit;
      }
    }
    if (totalMonthlyBudget == 0.0) {
      totalMonthlyBudget = 25000.0; // default baseline if unset
    }

    final remainingBudget = (totalMonthlyBudget - monthlyExp) > 0
        ? (totalMonthlyBudget - monthlyExp)
        : 0.0;

    final budgetUsagePercentage = totalMonthlyBudget > 0
        ? ((monthlyExp / totalMonthlyBudget) * 100).clamp(0.0, 100.0)
        : 0.0;

    final daysElapsed = now.day > 0 ? now.day : 1;
    final averageDailySpending = monthlyExp / daysElapsed;

    // Highest spending category
    String highestCategory = 'None';
    double highestAmount = 0.0;
    categoryExpenses.forEach((cat, amt) {
      if (amt > highestAmount) {
        highestAmount = amt;
        highestCategory = cat;
      }
    });

    final estimatedSavings = (monthlyInc - monthlyExp) > 0 ? (monthlyInc - monthlyExp) : 0.0;

    // Smart Spending-analysis Insights (Requirement 15)
    final List<String> insights = [];

    if (highestCategory != 'None') {
      insights.add('You spent the most on $highestCategory this month (${(highestAmount / (monthlyExp > 0 ? monthlyExp : 1) * 100).toStringAsFixed(0)}% of monthly expenses).');
    }

    if (monthlyExp <= totalMonthlyBudget) {
      insights.add('Your spending is comfortably within your monthly budget.');
    } else {
      insights.add('Attention: Your total spending has exceeded the set monthly budget.');
    }

    insights.add('You have utilized ${budgetUsagePercentage.toStringAsFixed(1)}% of your monthly budget.');

    if (averageDailySpending > 0) {
      insights.add('Your current burn rate is ₹${averageDailySpending.toStringAsFixed(0)} per day across $daysElapsed days.');
    }

    return FinancialAnalyticsSummary(
      totalIncome: totalInc,
      totalExpense: totalExp,
      netBalance: netBalance,
      monthlyIncome: monthlyInc,
      monthlyExpense: monthlyExp,
      totalBudget: totalMonthlyBudget,
      remainingBudget: remainingBudget,
      budgetUsagePercentage: budgetUsagePercentage,
      averageDailySpending: averageDailySpending,
      highestSpendingCategory: highestCategory,
      highestCategoryAmount: highestAmount,
      estimatedSavings: estimatedSavings,
      categoryExpenses: categoryExpenses,
      smartInsights: insights,
    );
  }
}

