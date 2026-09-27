import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/storage_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set transparent status bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize secure local storage & master encryption key
  try {
    await StorageService().init();
  } catch (e) {
    debugPrint('Storage initialization fallback: $e');
  }

  runApp(const SmartWalletApp());
}
