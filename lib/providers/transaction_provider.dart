import 'dart:async';
import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/firebase_sync_service.dart';
import '../services/storage_service.dart';

class TransactionProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final FirebaseSyncService _syncService = FirebaseSyncService();
  StreamSubscription<List<TransactionModel>>? _cloudSub;

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  // Filter States
  String _searchQuery = '';
  String? _selectedCategory;
  TransactionType? _selectedType;
  DateTimeRange? _selectedDateRange;

  List<TransactionModel> get allTransactions => _transactions;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  TransactionType? get selectedType => _selectedType;
  DateTimeRange? get selectedDateRange => _selectedDateRange;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _transactions = await _storageService.loadTransactions();
    _sortTransactions();

    _isLoading = false;
    notifyListeners();

    await _startCloudSync();
  }

  Future<void> _startCloudSync() async {
    if (!_syncService.isAvailable) return;
    await _syncService.ensureSignedIn();
    await _cloudSub?.cancel();
    _cloudSub = _syncService.watchTransactions()?.listen((cloudItems) async {
      if (cloudItems.isEmpty && _transactions.isNotEmpty) {
        for (final tx in _transactions) {
          await _syncService.upsertTransaction(tx);
        }
        return;
      }
      _transactions = cloudItems;
      _sortTransactions();
      await _storageService.saveTransactions(_transactions);
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _cloudSub?.cancel();
    super.dispose();
  }

  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  // Filtered transactions for Transaction History list
  List<TransactionModel> get filteredTransactions {
    return _transactions.where((item) {
      // Search title or note
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchesTitle = item.title.toLowerCase().contains(query);
        final matchesNote = item.note?.toLowerCase().contains(query) ?? false;
        final matchesCat = item.category.toLowerCase().contains(query);
        if (!matchesTitle && !matchesNote && !matchesCat) return false;
      }

      // Filter by category
      if (_selectedCategory != null && _selectedCategory != 'All') {
        if (item.category.toLowerCase() != _selectedCategory!.toLowerCase()) {
          return false;
        }
      }

      // Filter by transaction type (income / expense)
      if (_selectedType != null) {
        if (item.type != _selectedType) return false;
      }

      // Filter by date range
      if (_selectedDateRange != null) {
        final itemDate = DateTime(item.date.year, item.date.month, item.date.day);
        final start = DateTime(
          _selectedDateRange!.start.year,
          _selectedDateRange!.start.month,
          _selectedDateRange!.start.day,
        );
        final end = DateTime(
          _selectedDateRange!.end.year,
          _selectedDateRange!.end.month,
          _selectedDateRange!.end.day,
        );
        if (itemDate.isBefore(start) || itemDate.isAfter(end)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  // Recent transactions for Dashboard (top 5)
  List<TransactionModel> get recentTransactions {
    return _transactions.take(5).toList();
  }

  // Calculations
  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentMonthIncome {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.isIncome && t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get currentMonthExpense {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.isExpense && t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get balance => totalIncome - totalExpense;

  // CRUD Operations
  Future<void> addTransaction(TransactionModel transaction) async {
    _transactions.insert(0, transaction);
    _sortTransactions();
    await _storageService.saveTransactions(_transactions);
    notifyListeners();
    await _syncService.upsertTransaction(transaction);
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final index = _transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      _transactions[index] = transaction;
      _sortTransactions();
      await _storageService.saveTransactions(_transactions);
      notifyListeners();
      await _syncService.upsertTransaction(transaction);
    }
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    await _storageService.saveTransactions(_transactions);
    notifyListeners();
    await _syncService.deleteTransaction(id);
  }

  // Filter setters
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setTypeFilter(TransactionType? type) {
    _selectedType = type;
    notifyListeners();
  }

  void setDateRangeFilter(DateTimeRange? range) {
    _selectedDateRange = range;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedType = null;
    _selectedDateRange = null;
    notifyListeners();
  }
}

