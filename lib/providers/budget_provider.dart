import 'dart:async';
import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/firebase_sync_service.dart';
import '../services/storage_service.dart';

class BudgetProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final FirebaseSyncService _syncService = FirebaseSyncService();
  StreamSubscription<List<BudgetModel>>? _cloudSub;

  List<BudgetModel> _budgets = [];
  bool _isLoading = false;

  List<BudgetModel> get budgets => _budgets;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _budgets = await _storageService.loadBudgets();

    _isLoading = false;
    notifyListeners();

    await _startCloudSync();
  }

  Future<void> _startCloudSync() async {
    if (!_syncService.isAvailable) return;
    await _syncService.ensureSignedIn();
    await _cloudSub?.cancel();
    _cloudSub = _syncService.watchBudgets()?.listen((cloudItems) async {
      if (cloudItems.isEmpty && _budgets.isNotEmpty) {
        for (final b in _budgets) {
          await _syncService.upsertBudget(b);
        }
        return;
      }
      _budgets = cloudItems;
      await _storageService.saveBudgets(_budgets);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _cloudSub?.cancel();
    super.dispose();
  }

  // Current month's budget items
  List<BudgetModel> get currentMonthBudgets {
    final now = DateTime.now();
    return _budgets
        .where((b) => b.month == now.month && b.year == now.year)
        .toList();
  }

  double get totalMonthlyBudget {
    return currentMonthBudgets.fold(0.0, (sum, b) => sum + b.monthlyLimit);
  }

  double calculateSpentForCategory(String category, List<TransactionModel> transactions) {
    final now = DateTime.now();
    return transactions
        .where((t) =>
            t.isExpense &&
            t.category.toLowerCase() == category.toLowerCase() &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double calculateRemainingBudget(double totalSpent) {
    final remaining = totalMonthlyBudget - totalSpent;
    return remaining > 0 ? remaining : 0.0;
  }

  double calculateBudgetPercentage(double totalSpent) {
    if (totalMonthlyBudget <= 0) return 0.0;
    return ((totalSpent / totalMonthlyBudget) * 100).clamp(0.0, 100.0);
  }

  Future<void> setBudget({
    required String category,
    required double limit,
  }) async {
    final now = DateTime.now();
    final index = _budgets.indexWhere(
      (b) =>
          b.category.toLowerCase() == category.toLowerCase() &&
          b.month == now.month &&
          b.year == now.year,
    );

    late final BudgetModel updated;
    if (index != -1) {
      updated = _budgets[index].copyWith(monthlyLimit: limit);
      _budgets[index] = updated;
    } else {
      updated = BudgetModel(
        category: category,
        monthlyLimit: limit,
        month: now.month,
        year: now.year,
      );
      _budgets.add(updated);
    }

    await _storageService.saveBudgets(_budgets);
    notifyListeners();
    await _syncService.upsertBudget(updated);
  }

  Future<void> updateBudget(BudgetModel budget) async {
    final index = _budgets.indexWhere((b) => b.id == budget.id);
    if (index != -1) {
      _budgets[index] = budget;
      await _storageService.saveBudgets(_budgets);
      notifyListeners();
      await _syncService.upsertBudget(budget);
    }
  }

  Future<void> deleteBudget(String id) async {
    _budgets.removeWhere((b) => b.id == id);
    await _storageService.saveBudgets(_budgets);
    notifyListeners();
    await _syncService.deleteBudget(id);
  }
}

