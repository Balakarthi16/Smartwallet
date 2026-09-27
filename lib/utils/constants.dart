import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'SmartWallet';
  static const String appTagline = 'Track. Budget. Grow.';
  static const String appVersion = '1.0.0';

  // Storage Keys
  static const String keyOnboardingComplete = 'onboarding_complete';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserData = 'user_data';
  static const String keyUserCredentials = 'user_credentials';
  static const String keyTransactionsEncrypted = 'transactions_encrypted';
  static const String keyBudgetsEncrypted = 'budgets_encrypted';
  static const String keyCampaigns = 'marketing_campaigns';
  static const String keyDarkMode = 'dark_mode';
  static const String keyCurrencySymbol = 'currency_symbol';
  static const String keyEncryptionSecretKey = 'local_vault_key_v1';

  // Default Categories
  static const List<String> categories = [
    'Food',
    'Travel',
    'Shopping',
    'Education',
    'Bills',
    'Entertainment',
    'Health',
    'Others',
  ];

  static IconData getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant;
      case 'travel':
        return Icons.directions_car;
      case 'shopping':
        return Icons.shopping_bag;
      case 'education':
        return Icons.school;
      case 'bills':
        return Icons.receipt_long;
      case 'entertainment':
        return Icons.movie;
      case 'health':
        return Icons.medical_services;
      case 'salary':
      case 'investment':
      case 'freelance':
      case 'income':
        return Icons.account_balance_wallet;
      default:
        return Icons.category;
    }
  }

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return const Color(0xFFF59E0B); // Amber
      case 'travel':
        return const Color(0xFF3B82F6); // Blue
      case 'shopping':
        return const Color(0xFFEC4899); // Pink
      case 'education':
        return const Color(0xFF8B5CF6); // Purple
      case 'bills':
        return const Color(0xFFEF4444); // Red
      case 'entertainment':
        return const Color(0xFF10B981); // Emerald
      case 'health':
        return const Color(0xFF14B8A6); // Teal
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }
}

