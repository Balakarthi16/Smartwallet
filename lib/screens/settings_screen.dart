import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import 'security_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Privacy & Local Storage'),
        content: const SingleChildScrollView(
          child: Text(
            'SmartWallet operates on a strict Privacy-First and Offline-First model:\n\n'
            '1. Local Device Storage: All transaction entries, budgets, and personal financial metadata are retained exclusively on your device.\n\n'
            '2. Authenticated Encryption: Data saved to device disk storage is encrypted with AES-256-GCM. Unencrypted plaintext is never written to public directories.\n\n'
            '3. Zero External Tracking: No third-party ad networks or remote banking trackers are embedded.',
            style: TextStyle(fontSize: 13, height: 1.5),
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showCurrencyDialog(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final currencies = [
      {'symbol': '₹', 'name': 'INR - Indian Rupee'},
      {'symbol': '\$', 'name': 'USD - US Dollar'},
      {'symbol': '€', 'name': 'EUR - Euro'},
      {'symbol': '£', 'name': 'GBP - British Pound'},
    ];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Currency'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: currencies.map((c) {
            final isSelected = userProvider.currencySymbol == c['symbol'];
            return ListTile(
              leading: Text(
                c['symbol']!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              title: Text(c['name']!),
              trailing: isSelected
                  ? const Icon(Icons.check, color: AppColors.primary)
                  : null,
              onTap: () {
                userProvider.setCurrencySymbol(c['symbol']!);
                Navigator.pop(ctx);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxFormWidth),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
          _buildSectionHeader('Appearance & Display'),
          _buildSettingsGroup(
            context,
            children: [
              SwitchListTile(
                secondary: const Icon(Icons.dark_mode_outlined,
                    color: AppColors.primary),
                title: const Text('Dark Mode'),
                subtitle: const Text('Toggle high-contrast dark theme'),
                value: userProvider.isDarkMode,
                onChanged: (_) => userProvider.toggleDarkMode(),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.currency_exchange,
                    color: AppColors.income),
                title: const Text('Currency Symbol'),
                subtitle: Text('Current: ${userProvider.currencySymbol}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showCurrencyDialog(context),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.language, color: AppColors.info),
                title: Text('Application Language'),
                subtitle: Text('English (Default)'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Security & Data Protection'),
          _buildSettingsGroup(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.shield_outlined,
                    color: AppColors.income),
                title: const Text('Security Architecture'),
                subtitle: const Text('AES-256-GCM & Password Hashing'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SecurityScreen(),
                    ),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined,
                    color: AppColors.warning),
                title: const Text('Privacy & Offline Policy'),
                subtitle: const Text('Local storage assurances'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showPrivacyDialog(context),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('About & Information'),
          _buildSettingsGroup(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.info_outline,
                    color: AppColors.primary),
                title: const Text('About SmartWallet'),
                subtitle: const Text('Version 1.0.0 (Mini Project)'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AboutScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 30),
        ],
      ),
    ),
  ),
);
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFF94A3B8),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context,
      {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkDivider
              : AppColors.lightDivider,
        ),
      ),
      child: Column(children: children),
    );
  }
}

