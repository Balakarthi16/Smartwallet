import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/budget_provider.dart';
import '../widgets/balance_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/financial_chart.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import 'add_income_screen.dart';
import 'ai_assistant_screen.dart';
import 'notifications_screen.dart';
import 'payment_screen.dart';
import 'profile_screen.dart';
import 'savings_goals_screen.dart';
import 'security_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onAddExpense;
  final ValueChanged<int> onNavigateTab;

  const DashboardScreen({
    super.key,
    required this.onAddExpense,
    required this.onNavigateTab,
  });

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final txProvider = Provider.of<TransactionProvider>(context);
    final budgetProvider = Provider.of<BudgetProvider>(context);
    final windowClass = WindowClass.of(context);

    final user = userProvider.user;
    final currency = userProvider.currencySymbol;

    final balance = txProvider.balance;
    final monthlyIncome = txProvider.currentMonthIncome > 0
        ? txProvider.currentMonthIncome
        : (user?.monthlyIncome ?? 40000.0);
    final monthlyExpense = txProvider.currentMonthExpense;
    final remainingBudget =
        budgetProvider.calculateRemainingBudget(monthlyExpense);
    final recentTransactions = txProvider.recentTransactions;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_getGreeting()}, ${user?.fullName.split(' ').first ?? 'User'}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Welcome back to your financial hub',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.normal,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shield_outlined),
            tooltip: 'Security Status',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SecurityScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 4),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfileScreen()),
                );
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primary.withOpacity(0.15),
                child: Text(
                  user?.fullName.isNotEmpty == true
                      ? user!.fullName[0].toUpperCase()
                      : 'U',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContentWidth),
          child: RefreshIndicator(
            onRefresh: () async {
              await txProvider.init();
              await budgetProvider.init();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Dashboard Content: Side-by-side on expanded, stacked on compact/medium
                  if (windowClass.isExpanded) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: BalanceCard(
                            balance: balance,
                            income: monthlyIncome,
                            expense: monthlyExpense,
                            remainingBudget: remainingBudget,
                            currencySymbol: currency,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _buildSpendingChartSection(
                            context,
                            txProvider,
                            currency,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions Bar
                    _buildQuickActions(context),
                    const SizedBox(height: 28),
                  ] else ...[
                    // Balance Card
                    BalanceCard(
                      balance: balance,
                      income: monthlyIncome,
                      expense: monthlyExpense,
                      remainingBudget: remainingBudget,
                      currencySymbol: currency,
                    ),
                    const SizedBox(height: 24),

                    // Quick Actions Bar
                    _buildQuickActions(context),
                    const SizedBox(height: 28),

                    // Monthly Spending Chart
                    _buildSpendingChartSection(
                      context,
                      txProvider,
                      currency,
                    ),
                    const SizedBox(height: 28),
                  ],

                  // Recent Transactions Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Recent Transactions',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => onNavigateTab(1), // Transactions Tab
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (recentTransactions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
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
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 48,
                            color: Theme.of(context).textTheme.bodyMedium?.color,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No transactions yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the button below to record your first expense',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add Your First Expense'),
                            onPressed: onAddExpense,
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: recentTransactions.length,
                      itemBuilder: (context, index) {
                        final tx = recentTransactions[index];
                        return TransactionTile(
                          transaction: tx,
                          currencySymbol: currency,
                          onDelete: () => txProvider.deleteTransaction(tx.id),
                        );
                      },
                    ),
                  const SizedBox(height: 24),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary.withOpacity(0.16),
                            AppColors.violet.withOpacity(0.10),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.35),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.28),
                            offset: const Offset(0, 8),
                            blurRadius: 16,
                            spreadRadius: -2,
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            offset: const Offset(0, 3),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.violet],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.45),
                                  offset: const Offset(0, 3),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.auto_awesome,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Designed and Developed by Bala',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.15),
                                  offset: const Offset(0, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Quick Actions Bar
  Widget _buildQuickActions(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildQuickAction(
          context,
          label: 'Add Expense',
          icon: Icons.add_circle_outline,
          color: AppColors.expense,
          onTap: onAddExpense,
        ),
        _buildQuickAction(
          context,
          label: 'Add Income',
          icon: Icons.account_balance_wallet_outlined,
          color: AppColors.income,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddIncomeScreen()),
          ),
        ),
        _buildQuickAction(
          context,
          label: 'Budgets',
          icon: Icons.pie_chart_outline,
          color: AppColors.primary,
          onTap: () => onNavigateTab(2), // Navigate to Budget Tab
        ),
        _buildQuickAction(
          context,
          label: 'Savings Goals',
          icon: Icons.savings_outlined,
          color: AppColors.income,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SavingsGoalsScreen()),
          ),
        ),
        _buildQuickAction(
          context,
          label: 'AI Assistant',
          icon: Icons.auto_awesome_outlined,
          color: AppColors.violet,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AiAssistantScreen()),
          ),
        ),
        _buildQuickAction(
          context,
          label: 'Payments',
          icon: Icons.payment_outlined,
          color: AppColors.info,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PaymentScreen()),
          ),
        ),
        _buildQuickAction(
          context,
          label: 'Notifications',
          icon: Icons.notifications_outlined,
          color: AppColors.warning,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NotificationsScreen()),
          ),
        ),
        _buildQuickAction(
          context,
          label: 'Analytics',
          icon: Icons.bar_chart_rounded,
          color: AppColors.violet,
          onTap: () => onNavigateTab(3), // Navigate to Analytics Tab
        ),
        _buildQuickAction(
          context,
          label: 'Marketing',
          icon: Icons.campaign_outlined,
          color: AppColors.pink,
          onTap: () => onNavigateTab(4), // Navigate to Marketing Tab
        ),
      ],
    );
  }

  // Monthly Spending Chart Section
  Widget _buildSpendingChartSection(
    BuildContext context,
    TransactionProvider txProvider,
    String currency,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Spending Trends',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () => onNavigateTab(3),
              child: const Text('Full Analytics'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkDivider
                  : AppColors.lightDivider,
            ),
          ),
          child: SpendingBarChart(
            transactions: txProvider.allTransactions,
            currencySymbol: currency,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        constraints: const BoxConstraints(minWidth: 78),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
