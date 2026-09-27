import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/encryption_service.dart';
import '../theme/app_colors.dart';
import '../utils/breakpoints.dart';
import '../widgets/stat_card.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final EncryptionService _encryptionService = EncryptionService();

  final TextEditingController _inputController = TextEditingController(
    text: '{"title": "College Tuition", "amount": 25000.0, "category": "Education"}',
  );

  String? _encryptedJson;
  String? _decryptedText;
  String? _tamperStatus;
  bool _isProcessing = false;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _runEncryption() async {
    setState(() {
      _isProcessing = true;
      _tamperStatus = null;
      _decryptedText = null;
    });

    try {
      final encrypted = await _encryptionService.encrypt(_inputController.text);
      setState(() {
        _encryptedJson = encrypted;
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _tamperStatus = 'Encryption failed: $e';
        _isProcessing = false;
      });
    }
  }

  Future<void> _runDecryption() async {
    if (_encryptedJson == null) return;

    setState(() {
      _isProcessing = true;
      _tamperStatus = null;
    });

    try {
      final decrypted = await _encryptionService.decrypt(_encryptedJson!);
      setState(() {
        _decryptedText = decrypted;
        _tamperStatus = 'Decryption & 128-bit MAC verification SUCCESSFUL!';
        _isProcessing = false;
      });
    } catch (e) {
      setState(() {
        _decryptedText = null;
        _tamperStatus = 'VERIFICATION FAILED: $e';
        _isProcessing = false;
      });
    }
  }

  void _simulateTampering() {
    if (_encryptedJson == null) return;

    try {
      final Map<String, dynamic> data = jsonDecode(_encryptedJson!);
      String cipher = data['ciphertext'] as String;

      // Tamper with the ciphertext by altering the first character
      String tamperedChar = cipher.startsWith('A') ? 'B' : 'A';
      String tamperedCipher = tamperedChar + cipher.substring(1);
      data['ciphertext'] = tamperedCipher;

      setState(() {
        _encryptedJson = jsonEncode(data);
        _decryptedText = null;
        _tamperStatus =
            'Ciphertext intentionally tampered! Press "Verify & Decrypt" to test authentication failure.';
      });
    } catch (e) {
      // Ignored
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security & Cryptography Lab'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Breakpoints.maxContentWidth),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header Banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.income.withOpacity(0.4),
                  width: 1.5,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.security, color: AppColors.income, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Active Security Architecture',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.income.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'ARMED',
                          style: TextStyle(
                            color: AppColors.income,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'SmartWallet implements Authenticated Encryption (AEAD) to protect sensitive transaction balances, budget limits, and user profiles.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Security Specifications Grid
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Financial Encryption',
                    value: 'AES-256-GCM',
                    subtitle: 'Confidentiality + Integrity',
                    icon: Icons.lock_outline_rounded,
                    iconColor: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Password Security',
                    value: 'Salted SHA-256',
                    subtitle: 'One-Way Hash (No AES)',
                    icon: Icons.tag_rounded,
                    iconColor: AppColors.income,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Nonce / IV Policy',
                    value: '12-Byte Random',
                    subtitle: 'Fresh per write, No Reuse',
                    icon: Icons.autorenew_rounded,
                    iconColor: AppColors.warning,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    title: 'Authentication Tag',
                    value: '128-bit MAC',
                    subtitle: 'Rejects Tampered Data',
                    icon: Icons.verified_user_outlined,
                    iconColor: AppColors.info,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Live Interactive Viva Demonstration Section (Requirement 18)
            const Text(
              'Interactive Encryption Demonstration',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Step-by-step test bench showing plaintext to ciphertext transformation and authentication tag integrity checking.',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
            const SizedBox(height: 14),

            // Step 1: Original Data
            Container(
              padding: const EdgeInsets.all(16),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.text_fields_rounded,
                          size: 16, color: AppColors.primary),
                      SizedBox(width: 6),
                      Text(
                        '1. Original Sensitive Data (Plaintext)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _inputController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      hintText: 'Enter plaintext financial record',
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: const Text('Encrypt with AES-256-GCM'),
                      onPressed: _isProcessing ? null : _runEncryption,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Step 2: Encrypted Payload & Tampering Sandbox
            if (_encryptedJson != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.enhanced_encryption_rounded,
                            size: 16, color: AppColors.warning),
                        SizedBox(width: 6),
                        Text(
                          '2. Encrypted Payload (IV + Tag + Ciphertext)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _encryptedJson!,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.lock_open, size: 18),
                            label: const Text('Verify & Decrypt'),
                            onPressed: _isProcessing ? null : _runDecryption,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(Icons.bug_report_outlined,
                                size: 18, color: AppColors.expense),
                            label: const Text(
                              'Simulate Tamper',
                              style: TextStyle(color: AppColors.expense),
                            ),
                            onPressed: _simulateTampering,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Step 3: Decrypted Data or Tamper Verification Alert
            if (_tamperStatus != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _tamperStatus!.contains('FAILED')
                      ? AppColors.expense.withOpacity(0.12)
                      : (_tamperStatus!.contains('tampered')
                          ? AppColors.warning.withOpacity(0.12)
                          : AppColors.income.withOpacity(0.12)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _tamperStatus!.contains('FAILED')
                        ? AppColors.expense
                        : (_tamperStatus!.contains('tampered')
                            ? AppColors.warning
                            : AppColors.income),
                  ),
                ),
                child: Text(
                  _tamperStatus!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _tamperStatus!.contains('FAILED')
                        ? AppColors.expense
                        : (_tamperStatus!.contains('tampered')
                            ? AppColors.warning
                            : AppColors.income),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (_decryptedText != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.income),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check_circle_outline,
                            color: AppColors.income, size: 18),
                        SizedBox(width: 6),
                        Text(
                          '3. Verified Decrypted Output (Plaintext)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.income,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _decryptedText!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Educational / Viva Theory Card (Requirement 18)
            Container(
              padding: const EdgeInsets.all(16),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Why AES-256-GCM Matters for College Viva:',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Confidentiality: AES (Advanced Encryption Standard) with a 256-bit key provides military-grade privacy.\n'
                    '• Authenticity & Integrity: Galois/Counter Mode (GCM) computes an authentication MAC tag. If any byte is changed in the storage database, decryption verification immediately throws an error.\n'
                    '• Nonce Freshness: An IV is never reused with the same key, mitigating replay and chosen-ciphertext attacks.\n'
                    '• Separation of Concerns: Passwords utilize salted one-way hashes (SHA-256) rather than reversible encryption.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    ),
  ),
);
  }
}

