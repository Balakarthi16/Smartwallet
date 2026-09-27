import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/user_model.dart';
import '../models/campaign_model.dart';
import '../utils/constants.dart';
import 'encryption_service.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;
  final EncryptionService _encryptionService = EncryptionService();

  Future<void> init() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();

      final storedKeyHex = _prefs?.getString(AppConstants.keyEncryptionSecretKey);
      List<int>? keyBytes;
      if (storedKeyHex != null) {
        keyBytes = _hexToBytes(storedKeyHex);
      }
      final generatedBytes =
          await _encryptionService.initializeKey(existingKeyBytes: keyBytes);
      if (storedKeyHex == null) {
        await _prefs?.setString(
          AppConstants.keyEncryptionSecretKey,
          _bytesToHex(generatedBytes),
        );
      }
    } catch (e) {
      // Safe fallback on web or limited sandbox
    }
  }

  String _bytesToHex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  List<int> _hexToBytes(String hex) {
    final result = <int>[];
    for (int i = 0; i < hex.length; i += 2) {
      result.add(int.parse(hex.substring(i, i + 2), radix: 16));
    }
    return result;
  }

  // --- Onboarding & Auth State ---
  bool isOnboardingComplete() {
    return _prefs?.getBool(AppConstants.keyOnboardingComplete) ?? false;
  }

  Future<void> setOnboardingComplete(bool value) async {
    await _prefs?.setBool(AppConstants.keyOnboardingComplete, value);
  }

  bool isLoggedIn() {
    return _prefs?.getBool(AppConstants.keyIsLoggedIn) ?? false;
  }

  Future<void> setLoggedIn(bool value) async {
    await _prefs?.setBool(AppConstants.keyIsLoggedIn, value);
  }

  // --- User Profile & Auth Credentials ---
  Future<void> saveUserCredentials({
    required String email,
    required String salt,
    required String passwordHash,
  }) async {
    final creds = {
      'email': email.toLowerCase().trim(),
      'salt': salt,
      'passwordHash': passwordHash,
    };
    await _prefs?.setString(AppConstants.keyUserCredentials, jsonEncode(creds));
  }

  Map<String, dynamic>? getUserCredentials() {
    final raw = _prefs?.getString(AppConstants.keyUserCredentials);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> saveUserProfile(UserModel user) async {
    await _prefs?.setString(
      AppConstants.keyUserData,
      jsonEncode(user.toJson()),
    );
  }

  UserModel? getUserProfile() {
    final raw = _prefs?.getString(AppConstants.keyUserData);
    if (raw == null) return null;
    return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  // --- Transactions (Encrypted with AES-256-GCM) ---
  Future<void> saveTransactions(List<TransactionModel> transactions) async {
    final listJson = transactions.map((t) => t.toJson()).toList();
    final jsonString = jsonEncode(listJson);
    final encryptedData = await _encryptionService.encrypt(jsonString);
    await _prefs?.setString(AppConstants.keyTransactionsEncrypted, encryptedData);
  }

  Future<List<TransactionModel>> loadTransactions() async {
    final encryptedData = _prefs?.getString(AppConstants.keyTransactionsEncrypted);
    if (encryptedData == null || encryptedData.isEmpty) {
      // Seed default demo transactions if brand new installation
      final demoList = getSeedTransactions();
      await saveTransactions(demoList);
      return demoList;
    }

    try {
      final decryptedJson = await _encryptionService.decrypt(encryptedData);
      final List<dynamic> decodedList = jsonDecode(decryptedJson);
      return decodedList
          .map((item) => TransactionModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // Graceful fallback if decryption fails
      return getSeedTransactions();
    }
  }

  // --- Budgets (Encrypted with AES-256-GCM) ---
  Future<void> saveBudgets(List<BudgetModel> budgets) async {
    final listJson = budgets.map((b) => b.toJson()).toList();
    final jsonString = jsonEncode(listJson);
    final encryptedData = await _encryptionService.encrypt(jsonString);
    await _prefs?.setString(AppConstants.keyBudgetsEncrypted, encryptedData);
  }

  Future<List<BudgetModel>> loadBudgets() async {
    final encryptedData = _prefs?.getString(AppConstants.keyBudgetsEncrypted);
    final now = DateTime.now();
    if (encryptedData == null || encryptedData.isEmpty) {
      final defaultBudgets = getSeedBudgets(now.month, now.year);
      await saveBudgets(defaultBudgets);
      return defaultBudgets;
    }

    try {
      final decryptedJson = await _encryptionService.decrypt(encryptedData);
      final List<dynamic> decodedList = jsonDecode(decryptedJson);
      return decodedList
          .map((item) => BudgetModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return getSeedBudgets(now.month, now.year);
    }
  }

  // --- Marketing Campaigns ---
  Future<void> saveCampaigns(List<CampaignModel> campaigns) async {
    final listJson = campaigns.map((c) => c.toJson()).toList();
    await _prefs?.setString(AppConstants.keyCampaigns, jsonEncode(listJson));
  }

  List<CampaignModel> loadCampaigns() {
    final raw = _prefs?.getString(AppConstants.keyCampaigns);
    if (raw == null || raw.isEmpty) {
      final seed = getSeedCampaigns();
      saveCampaigns(seed);
      return seed;
    }
    try {
      final List<dynamic> list = jsonDecode(raw);
      return list
          .map((item) => CampaignModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      return getSeedCampaigns();
    }
  }

  // --- Settings ---
  bool isDarkMode() {
    return _prefs?.getBool(AppConstants.keyDarkMode) ?? false;
  }

  Future<void> setDarkMode(bool value) async {
    await _prefs?.setBool(AppConstants.keyDarkMode, value);
  }

  String getCurrencySymbol() {
    return _prefs?.getString(AppConstants.keyCurrencySymbol) ?? '₹';
  }

  Future<void> setCurrencySymbol(String symbol) async {
    await _prefs?.setString(AppConstants.keyCurrencySymbol, symbol);
  }

  Future<void> clearSession() async {
    await _prefs?.setBool(AppConstants.keyIsLoggedIn, false);
  }

  // --- Demo Seed Data ---
  static List<TransactionModel> getSeedTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(
        title: 'Monthly Salary',
        amount: 40000.0,
        category: 'Others',
        date: DateTime(now.year, now.month, 1, 9, 0),
        type: TransactionType.income,
        note: 'Primary salary deposit',
      ),
      TransactionModel(
        title: 'Cafeteria & Lunch',
        amount: 250.0,
        category: 'Food',
        date: DateTime(now.year, now.month, now.day, 13, 15),
        type: TransactionType.expense,
        note: '[Demo] Campus lunch with friends',
      ),
      TransactionModel(
        title: 'Metro Commute',
        amount: 120.0,
        category: 'Travel',
        date: DateTime(now.year, now.month, now.day, 8, 45),
        type: TransactionType.expense,
        note: '[Demo] Smart card recharge',
      ),
      TransactionModel(
        title: 'Campus Bookstore',
        amount: 850.0,
        category: 'Shopping',
        date: DateTime(now.year, now.month, now.day - 1, 16, 20),
        type: TransactionType.expense,
        note: '[Demo] Reference textbook purchase',
      ),
      TransactionModel(
        title: 'Online Coding Course',
        amount: 500.0,
        category: 'Education',
        date: DateTime(now.year, now.month, now.day - 2, 11, 0),
        type: TransactionType.expense,
        note: '[Demo] Flutter Masterclass subscription',
      ),
      TransactionModel(
        title: 'Electricity & Broadband Bill',
        amount: 1200.0,
        category: 'Bills',
        date: DateTime(now.year, now.month, now.day - 3, 10, 30),
        type: TransactionType.expense,
        note: '[Demo] Monthly broadband connection',
      ),
      TransactionModel(
        title: 'Weekend Movie Ticket',
        amount: 300.0,
        category: 'Entertainment',
        date: DateTime(now.year, now.month, now.day - 4, 19, 0),
        type: TransactionType.expense,
        note: '[Demo] Cinema with classmates',
      ),
    ];
  }

  static List<BudgetModel> getSeedBudgets(int month, int year) {
    return [
      BudgetModel(category: 'Food', monthlyLimit: 5000.0, month: month, year: year),
      BudgetModel(category: 'Travel', monthlyLimit: 3000.0, month: month, year: year),
      BudgetModel(category: 'Shopping', monthlyLimit: 4000.0, month: month, year: year),
      BudgetModel(category: 'Education', monthlyLimit: 2000.0, month: month, year: year),
      BudgetModel(category: 'Bills', monthlyLimit: 5000.0, month: month, year: year),
      BudgetModel(category: 'Entertainment', monthlyLimit: 2500.0, month: month, year: year),
      BudgetModel(category: 'Health', monthlyLimit: 2000.0, month: month, year: year),
      BudgetModel(category: 'Others', monthlyLimit: 3000.0, month: month, year: year),
    ];
  }

  static List<CampaignModel> getSeedCampaigns() {
    final now = DateTime.now();
    return [
      CampaignModel(
        name: 'Instagram Reels - Campus Life',
        platform: 'Social Media',
        purpose: 'Brand Awareness & App Visibility',
        status: CampaignStatus.active,
        reach: 12400,
        clicks: 1240,
        conversions: 480,
        appInstalls: 620,
        cost: 2500.0,
        startDate: now.subtract(const Duration(days: 14)),
      ),
      CampaignModel(
        name: 'Google Ads – App Install Promo',
        platform: 'Google Ads',
        purpose: 'Performance Campaign',
        status: CampaignStatus.active,
        reach: 25600,
        clicks: 3200,
        conversions: 1420,
        appInstalls: 1800,
        cost: 7200.0,
        startDate: now.subtract(const Duration(days: 20)),
      ),
      CampaignModel(
        name: 'Email Marketing – Welcome Drip',
        platform: 'Email Marketing',
        purpose: 'User Engagement & Onboarding',
        status: CampaignStatus.scheduled,
        reach: 8200,
        clicks: 950,
        conversions: 350,
        appInstalls: 410,
        cost: 800.0,
        startDate: now.add(const Duration(days: 2)),
      ),
      CampaignModel(
        name: 'SEO – Personal Finance 101',
        platform: 'SEO',
        purpose: 'Organic Growth & Search Ranking',
        status: CampaignStatus.active,
        reach: 18900,
        clicks: 2100,
        conversions: 740,
        appInstalls: 920,
        cost: 1200.0,
        startDate: now.subtract(const Duration(days: 30)),
      ),
      CampaignModel(
        name: 'App Store Optimization (ASO)',
        platform: 'ASO',
        purpose: 'Organic Store Discovery & Keyword Indexing',
        status: CampaignStatus.active,
        reach: 14500,
        clicks: 1850,
        conversions: 810,
        appInstalls: 1100,
        cost: 1500.0,
        startDate: now.subtract(const Duration(days: 25)),
      ),
    ];
  }
}

