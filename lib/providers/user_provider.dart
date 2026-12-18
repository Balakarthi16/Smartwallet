import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../services/firebase_sync_service.dart';
import '../services/storage_service.dart';
import '../services/encryption_service.dart';

class UserProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final EncryptionService _encryptionService = EncryptionService();
  final FirebaseSyncService _syncService = FirebaseSyncService();

  UserModel? _user;
  bool _isLoggedIn = false;
  bool _isDarkMode = false;
  String _currencySymbol = '₹';
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isLoggedIn => _isLoggedIn;
  bool get isDarkMode => _isDarkMode;
  String get currencySymbol => _currencySymbol;
  bool get isLoading => _isLoading;

  Future<void> init() async {
    _isLoggedIn = _storageService.isLoggedIn();
    _isDarkMode = _storageService.isDarkMode();
    _currencySymbol = _storageService.getCurrencySymbol();
    _user = _storageService.getUserProfile();

    if (_user == null && _isLoggedIn) {
      // Create a default session user if state exists
      _user = UserModel(
        id: const Uuid().v4(),
        fullName: 'Demo Student',
        email: 'student@college.edu',
        monthlyIncome: 40000.0,
        currencySymbol: _currencySymbol,
      );
      await _storageService.saveUserProfile(_user!);
    }
    notifyListeners();
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      String userId = const Uuid().v4();
      if (_syncService.isAvailable) {
        final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.trim().toLowerCase(),
          password: password,
        );
        await cred.user?.updateDisplayName(fullName.trim());
        userId = cred.user?.uid ?? userId;
      }

      final salt = _encryptionService.generateSalt();
      final hash = _encryptionService.hashPassword(password, salt);

      await _storageService.saveUserCredentials(
        email: email,
        salt: salt,
        passwordHash: hash,
      );

      _user = UserModel(
        id: userId,
        fullName: fullName.trim(),
        email: email.trim().toLowerCase(),
        monthlyIncome: 40000.0,
        currencySymbol: _currencySymbol,
      );

      await _storageService.saveUserProfile(_user!);
      await _storageService.setLoggedIn(true);
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_syncService.isAvailable) {
        try {
          final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email.trim().toLowerCase(),
            password: password,
          );
          final fbUser = cred.user;
          _user = UserModel(
            id: fbUser?.uid ?? const Uuid().v4(),
            fullName: fbUser?.displayName ?? 'SmartWallet User',
            email: fbUser?.email ?? email.trim().toLowerCase(),
            monthlyIncome: 40000.0,
            currencySymbol: _currencySymbol,
          );
          await _storageService.saveUserProfile(_user!);
          await _storageService.setLoggedIn(true);
          _isLoggedIn = true;
          _isLoading = false;
          notifyListeners();
          return null;
        } on FirebaseAuthException catch (e) {
          _isLoading = false;
          notifyListeners();
          return e.message ?? 'Login failed. Please check your email and password.';
        }
      }

      final creds = _storageService.getUserCredentials();

      if (creds == null) {
        // Allow demo login if user hasn't registered yet
        if (email.trim().toLowerCase() == 'demo@smartwallet.com' &&
            password == 'password123') {
          _user = UserModel(
            id: const Uuid().v4(),
            fullName: 'Alex Morgan',
            email: 'demo@smartwallet.com',
            monthlyIncome: 40000.0,
            currencySymbol: _currencySymbol,
          );
          await _storageService.saveUserProfile(_user!);
          await _storageService.setLoggedIn(true);
          _isLoggedIn = true;
          _isLoading = false;
          notifyListeners();
          return null; // Success
        }
        _isLoading = false;
        notifyListeners();
        return 'No account found. Please register first or use demo@smartwallet.com / password123';
      }

      final storedEmail = creds['email'] as String;
      final storedSalt = creds['salt'] as String;
      final storedHash = creds['passwordHash'] as String;

      if (storedEmail != email.trim().toLowerCase()) {
        _isLoading = false;
        notifyListeners();
        return 'Email does not match registered account';
      }

      final isValid = _encryptionService.verifyPassword(
        password,
        storedSalt,
        storedHash,
      );

      if (!isValid) {
        _isLoading = false;
        notifyListeners();
        return 'Incorrect password. Please verify and try again.';
      }

      _user = _storageService.getUserProfile() ??
          UserModel(
            id: const Uuid().v4(),
            fullName: 'Smart User',
            email: email.trim().toLowerCase(),
            monthlyIncome: 40000.0,
            currencySymbol: _currencySymbol,
          );

      await _storageService.setLoggedIn(true);
      _isLoggedIn = true;
      _isLoading = false;
      notifyListeners();
      return null; // Success
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return 'Authentication error occurred: $e';
    }
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required double monthlyIncome,
  }) async {
    if (_user == null) return;
    _user = _user!.copyWith(
      fullName: fullName,
      email: email,
      monthlyIncome: monthlyIncome,
    );
    await _storageService.saveUserProfile(_user!);
    notifyListeners();
  }

  Future<void> toggleDarkMode() async {
    _isDarkMode = !_isDarkMode;
    await _storageService.setDarkMode(_isDarkMode);
    notifyListeners();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    await _storageService.setCurrencySymbol(symbol);
    if (_user != null) {
      _user = _user!.copyWith(currencySymbol: symbol);
      await _storageService.saveUserProfile(_user!);
    }
    notifyListeners();
  }

  Future<void> logout() async {
    await _storageService.clearSession();
    _isLoggedIn = false;
    notifyListeners();
  }
}

