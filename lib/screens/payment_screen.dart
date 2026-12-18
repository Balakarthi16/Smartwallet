import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/api_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final ApiService _api = ApiService();
  final _amountCtrl = TextEditingController(text: '199');
  List<Map<String, dynamic>> _history = [];
  bool _isLoading = false;
  String? _status;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHistory() async {
    try {
      final data = await _api.get('/payments/history');
      if (data is List && mounted) {
        setState(() {
          _history = data.cast<Map<String, dynamic>>();
        });
      }
    } catch (_) {}
  }

  Future<void> _initiateOrder() async {
    final amount = double.tryParse(_amountCtrl.text.trim()) ?? 0;
    if (amount <= 0) return;

    setState(() {
      _isLoading = true;
      _status = null;
    });

    try {
      final idempotencyKey = const Uuid().v4();
      final res = await _api.post('/payments/create-order', {
        'amount': amount,
        'currency': 'INR',
        'idempotency_key': idempotencyKey,
      });
      setState(() {
        _status =
            'Sandbox Order Created: ${res['provider_order_id']} (${res['status']}). Complete checkout via Razorpay SDK.';
      });
      await _loadHistory();
    } catch (e) {
      setState(() {
        _status =
            'Payment backend unavailable. Configure Razorpay Sandbox keys in FastAPI .env.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Payments (Razorpay Sandbox)')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Authorised Payment Gateway Integration. SmartWallet never stores UPI PINs, bank passwords, or OTPs.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount (INR)',
              prefixIcon: Icon(Icons.currency_rupee),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isLoading ? null : _initiateOrder,
            icon: const Icon(Icons.lock_outline),
            label: Text(_isLoading ? 'Creating Order...' : 'Initiate Secure Checkout'),
          ),
          if (_status != null) ...[
            const SizedBox(height: 12),
            Text(_status!, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
          const Divider(height: 32),
          Text('Payment History', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_history.isEmpty)
            const Text('No payment records yet.')
          else
            ..._history.map((p) => ListTile(
                  title: Text('₹${p['amount']} • ${p['status']}'),
                  subtitle: Text('Order: ${p['provider_order_id']}'),
                )),
        ],
      ),
    );
  }
}
