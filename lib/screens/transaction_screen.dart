import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import '../utils/constants.dart';
import '../widgets/transaction_tile.dart';
import 'add_expense_screen.dart';

class TransactionScreen extends StatelessWidget {
  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final txProvider = Provider.of<TransactionProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);
    final currency = userProvider.currencySymbol;
    final transactions = txProvider.filteredTransactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range_outlined),
            tooltip: 'Filter by Date Range',
            onPressed: () async {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2030),
                initialDateRange: txProvider.selectedDateRange,
              );
              txProvider.setDateRangeFilter(range);
            },
          ),
          if (txProvider.searchQuery.isNotEmpty ||
              txProvider.selectedCategory != null ||
              txProvider.selectedType != null ||
              txProvider.selectedDateRange != null)
            IconButton(
              icon: const Icon(Icons.filter_alt_off_outlined),
              tooltip: 'Reset Filters',
              onPressed: () => txProvider.resetFilters(),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filters Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              border: Border(
                bottom: BorderSide(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkDivider
                      : AppColors.lightDivider,
                ),
              ),
            ),
            child: Column(
              children: [
                // Search Field
                TextField(
                  onChanged: (val) => txProvider.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search title, category, or notes...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: txProvider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () => txProvider.setSearchQuery(''),
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
                const SizedBox(height: 12),

                // Type Filter (All, Expense, Income)
                Row(
                  children: [
                    _buildTypeChip(
                      context,
                      label: 'All Types',
                      isSelected: txProvider.selectedType == null,
                      onTap: () => txProvider.setTypeFilter(null),
                    ),
                    const SizedBox(width: 8),
                    _buildTypeChip(
                      context,
                      label: 'Expenses',
                      isSelected:
                          txProvider.selectedType == TransactionType.expense,
                      onTap: () =>
                          txProvider.setTypeFilter(TransactionType.expense),
                      activeColor: AppColors.expense,
                    ),
                    const SizedBox(width: 8),
                    _buildTypeChip(
                      context,
                      label: 'Income',
                      isSelected:
                          txProvider.selectedType == TransactionType.income,
                      onTap: () =>
                          txProvider.setTypeFilter(TransactionType.income),
                      activeColor: AppColors.income,
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Category Chips Scroll
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: const Text('All Categories'),
                          selected: txProvider.selectedCategory == null ||
                              txProvider.selectedCategory == 'All',
                          onSelected: (_) => txProvider.setCategoryFilter(null),
                        ),
                      ),
                      ...AppConstants.categories.map((cat) {
                        final isSel = txProvider.selectedCategory == cat;
                        return Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(cat),
                            selected: isSel,
                            onSelected: (_) => txProvider
                                .setCategoryFilter(isSel ? null : cat),
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                if (txProvider.selectedDateRange != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Date Range: ${DateFormat('dd MMM').format(txProvider.selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(txProvider.selectedDateRange!.end)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => txProvider.setDateRangeFilter(null),
                        child: const Text(
                          'Clear',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.expense,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Transaction List Content
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: Breakpoints.maxContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Transaction Count / Summary Bar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${transactions.length} ${transactions.length == 1 ? 'Transaction' : 'Transactions'}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                          Text(
                            'Sorted newest first',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  Theme.of(context).textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Transaction List
                    Expanded(
                      child: transactions.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.receipt_long_outlined,
                                      size: 64,
                                      color: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.color,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No transactions found',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      txProvider.searchQuery.isNotEmpty ||
                                              txProvider.selectedCategory !=
                                                  null ||
                                              txProvider.selectedType != null ||
                                              txProvider.selectedDateRange !=
                                                  null
                                          ? 'Try adjusting your search criteria or reset filters.'
                                          : 'Start recording expenses using the + button below.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.color,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    if (txProvider.searchQuery.isNotEmpty ||
                                        txProvider.selectedCategory != null ||
                                        txProvider.selectedType != null ||
                                        txProvider.selectedDateRange != null)
                                      OutlinedButton.icon(
                                        icon:
                                            const Icon(Icons.refresh, size: 18),
                                        label: const Text('Reset All Filters'),
                                        onPressed: () =>
                                            txProvider.resetFilters(),
                                      )
                                    else
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.add, size: 18),
                                        label:
                                            const Text('Add Your First Expense'),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const AddExpenseScreen(),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              itemCount: transactions.length,
                              itemBuilder: (context, index) {
                                final tx = transactions[index];
                                return TransactionTile(
                                  transaction: tx,
                                  currencySymbol: currency,
                                  onDelete: () =>
                                      txProvider.deleteTransaction(tx.id),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    Color? activeColor,
  }) {
    final color = activeColor ?? AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}

