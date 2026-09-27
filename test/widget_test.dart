import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartwallet/services/encryption_service.dart';
import 'package:smartwallet/services/analytics_service.dart';
import 'package:smartwallet/models/transaction_model.dart';
import 'package:smartwallet/models/budget_model.dart';
import 'package:flutter/material.dart';
import 'package:smartwallet/widgets/adaptive_navigation.dart';
import 'package:smartwallet/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AES-256-GCM Encryption and Decryption test', () async {
    final encryptionService = EncryptionService();
    await encryptionService.initializeKey();

    const sampleData = 'Secret college finance data: ₹50,000';
    final encrypted = await encryptionService.encrypt(sampleData);
    expect(encrypted.contains('ciphertext'), isTrue);
    expect(encrypted.contains('nonce'), isTrue);
    expect(encrypted.contains('mac'), isTrue);

    final decrypted = await encryptionService.decrypt(encrypted);
    expect(decrypted, equals(sampleData));
  });

  test('Password Hashing with Salt is one-way and verifies correctly', () {
    final encryptionService = EncryptionService();
    final salt = encryptionService.generateSalt();
    const password = 'securePassword123';

    final hash = encryptionService.hashPassword(password, salt);
    expect(hash.isNotEmpty, isTrue);

    final isValid = encryptionService.verifyPassword(password, salt, hash);
    expect(isValid, isTrue);

    final isWrong = encryptionService.verifyPassword('wrongPassword', salt, hash);
    expect(isWrong, isFalse);
  });

  test('Financial Analytics calculation summary test', () {
    final now = DateTime.now();
    final transactions = [
      TransactionModel(
        title: 'Salary',
        amount: 30000.0,
        category: 'Others',
        date: now,
        type: TransactionType.income,
      ),
      TransactionModel(
        title: 'Groceries',
        amount: 5000.0,
        category: 'Food',
        date: now,
        type: TransactionType.expense,
      ),
    ];
    final budgets = [
      BudgetModel(category: 'Food', monthlyLimit: 8000.0, month: now.month, year: now.year),
    ];

    final summary = AnalyticsService.calculateSummary(
      transactions: transactions,
      budgets: budgets,
    );

    expect(summary.totalIncome, equals(30000.0));
    expect(summary.totalExpense, equals(5000.0));
    expect(summary.netBalance, equals(25000.0));
    expect(summary.highestSpendingCategory, equals('Food'));
  });

  testWidgets('SmartWalletApp boots smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartWalletApp());
    expect(find.byType(SmartWalletApp), findsOneWidget);
    // Allow splash timer and animations to settle
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('AdaptiveNavigation renders BottomNavigationBar on compact screens (<600dp)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: AdaptiveNavigation(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('Compact Content'),
        ),
      ),
    );

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Compact Content'), findsOneWidget);
  });

  testWidgets('AdaptiveNavigation renders NavigationRail on medium screens (600-839dp)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(700, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: AdaptiveNavigation(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('Medium Content'),
        ),
      ),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('Medium Content'), findsOneWidget);
  });

  testWidgets('AdaptiveNavigation renders expanded sidebar on wide screens (>=840dp)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: AdaptiveNavigation(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          body: const Text('Expanded Content'),
        ),
      ),
    );

    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('MAIN'), findsOneWidget);
    expect(find.text('MORE'), findsOneWidget);
    expect(find.text('Expanded Content'), findsOneWidget);
  });
}
