import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../theme/app_colors.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';

class BudgetProgressCard extends StatelessWidget {
  final BudgetModel budget;
  final double spent;
  final String currencySymbol;
  final VoidCallback? onEdit;

  const BudgetProgressCard({
    super.key,
    required this.budget,
    required this.spent,
    this.currencySymbol = '₹',
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final limit = budget.monthlyLimit;
    final percentage = limit > 0 ? (spent / limit) * 100 : 0.0;
    final isExceeded = spent > limit;
    final isApproaching = percentage >= 80.0 && !isExceeded;
    final remaining = (limit - spent) > 0 ? (limit - spent) : 0.0;

    Color statusColor;
    String statusText;
    if (isExceeded) {
      statusColor = AppColors.expense;
      statusText = 'Budget Exceeded!';
    } else if (isApproaching) {
      statusColor = AppColors.warning;
      statusText = 'Approaching Limit';
    } else {
      statusColor = AppColors.income;
      statusText = 'On Track';
    }

    final catColor = AppConstants.getCategoryColor(budget.category);
    final catIcon = AppConstants.getCategoryIcon(budget.category);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isExceeded
              ? AppColors.expense.withOpacity(0.5)
              : (isApproaching
                  ? AppColors.warning.withOpacity(0.5)
                  : Theme.of(context).brightness == Brightness.dark
                      ? AppColors.darkDivider
                      : AppColors.lightDivider),
          width: isExceeded || isApproaching ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: catColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(catIcon, color: catColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        budget.category,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Remaining: ${AppFormatters.formatCurrency(remaining, symbol: currencySymbol)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                  if (onEdit != null) ...[
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      onPressed: onEdit,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Edit Limit',
                    ),
                  ],
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppFormatters.formatCurrency(spent, symbol: currencySymbol)} / ${AppFormatters.formatCurrency(limit, symbol: currencySymbol)}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: statusColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (percentage / 100).clamp(0.0, 1.0),
              backgroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF334155)
                  : const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }
}

