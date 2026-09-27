import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import '../widgets/adaptive_navigation.dart';
import 'dashboard_screen.dart';
import 'transaction_screen.dart';
import 'budget_screen.dart';
import 'analytics_screen.dart';
import 'marketing_dashboard_screen.dart';
import 'add_expense_screen.dart';
import 'landing_page_screen.dart';
import 'security_screen.dart';
import 'settings_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;
  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openAddExpense() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
    );
  }

  Future<void> _handleLogout() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final navigator = Navigator.of(context);
    await userProvider.logout();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  /// Returns the active content widget based on the selected navigation index.
  /// Indices 0–4: primary destinations (Dashboard, Transactions, Budget, Analytics, Marketing)
  /// Indices 5–7: secondary destinations (Landing Page, Security, Settings) — expanded only
  Widget _buildActiveContent() {
    switch (_selectedIndex) {
      case 0:
        return DashboardScreen(
          onAddExpense: _openAddExpense,
          onNavigateTab: (tabIdx) {
            // Map dashboard quick actions to navigation indices
            if (tabIdx >= 0 && tabIdx <= 4) {
              setState(() => _selectedIndex = tabIdx);
            }
          },
        );
      case 1:
        return const TransactionScreen();
      case 2:
        return const BudgetScreen();
      case 3:
        return const AnalyticsScreen();
      case 4:
        return const MarketingDashboardScreen();
      case 5:
        return const LandingPageScreen();
      case 6:
        return const SecurityScreen();
      case 7:
        return const SettingsScreen();
      default:
        return DashboardScreen(
          onAddExpense: _openAddExpense,
          onNavigateTab: _onDestinationSelected,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final windowClass = WindowClass.of(context);

    // On compact/medium, clamp to primary destinations (0–4)
    // Secondary destinations are only accessible from expanded sidebar
    if (!windowClass.isExpanded && _selectedIndex > 4) {
      // If user resized from expanded to compact while on a secondary page,
      // keep showing it but don't update the nav index
    }

    return AdaptiveNavigation(
      selectedIndex: _selectedIndex,
      onDestinationSelected: _onDestinationSelected,
      onLogout: _handleLogout,
      body: _buildActiveContent(),
      floatingActionButton: windowClass.isCompact
          ? FloatingActionButton.extended(
              onPressed: _openAddExpense,
              backgroundColor: AppColors.royalBlue,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.add, size: 20),
              label: const Text(
                'Add Expense',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }
}
