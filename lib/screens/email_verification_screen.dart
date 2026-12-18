import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'home_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;
  const EmailVerificationScreen({super.key, required this.email});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isChecking = false;
  bool _isSending = false;
  String? _statusMessage;

  Future<void> _resendVerification() async {
    if (Firebase.apps.isEmpty) return;
    setState(() {
      _isSending = true;
      _statusMessage = null;
    });
    try {
      await FirebaseAuth.instance.currentUser?.sendEmailVerification();
      setState(() => _statusMessage = 'Verification email sent to ${widget.email}.');
    } catch (e) {
      setState(() => _statusMessage = 'Could not send email: $e');
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  Future<void> _checkVerified() async {
    if (Firebase.apps.isEmpty) return;
    setState(() {
      _isChecking = true;
      _statusMessage = null;
    });
    try {
      await FirebaseAuth.instance.currentUser?.reload();
      final verified = FirebaseAuth.instance.currentUser?.emailVerified ?? false;
      if (verified && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        setState(() => _statusMessage = 'Email not verified yet. Please check your inbox.');
      }
    } catch (e) {
      setState(() => _statusMessage = 'Verification check failed: $e');
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Your Email')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.mark_email_read_outlined,
                    size: 72, color: AppColors.primary),
                const SizedBox(height: 20),
                Text(
                  'Check your inbox',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'We sent a verification link to ${widget.email}. Verify your email to unlock full account sync.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 16),
                  Text(_statusMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.primary)),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isChecking ? null : _checkVerified,
                    child: _isChecking
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('I Have Verified My Email'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _isSending ? null : _resendVerification,
                  child: Text(_isSending ? 'Sending...' : 'Resend Verification Email'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
