import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';

/// Handles real-time Cloud Firestore synchronization for transactions and budgets.
/// Safely no-ops if Firebase is not yet configured.
class FirebaseSyncService {
  FirebaseSyncService._internal();
  static final FirebaseSyncService _instance = FirebaseSyncService._internal();
  factory FirebaseSyncService() => _instance;

  bool get isAvailable => Firebase.apps.isNotEmpty;

  String? get _uid {
    if (!isAvailable) return null;
    return FirebaseAuth.instance.currentUser?.uid;
  }

  /// Ensures an anonymous or authenticated Firebase session exists for real-time sync.
  Future<String?> ensureSignedIn() async {
    if (!isAvailable) return null;
    final auth = FirebaseAuth.instance;
    if (auth.currentUser != null) return auth.currentUser!.uid;
    try {
      final cred = await auth.signInAnonymously();
      return cred.user?.uid;
    } catch (e) {
      debugPrint('Firebase anonymous sign-in skipped: $e');
      return null;
    }
  }

  CollectionReference<Map<String, dynamic>>? _txCollection(String uid) {
    if (!isAvailable) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('transactions');
  }

  CollectionReference<Map<String, dynamic>>? _budgetCollection(String uid) {
    if (!isAvailable) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('budgets');
  }

  Stream<List<TransactionModel>>? watchTransactions() {
    final uid = _uid;
    if (uid == null) return null;
    return _txCollection(uid)!
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => TransactionModel.fromJson(doc.data()))
            .toList());
  }

  Future<void> upsertTransaction(TransactionModel tx) async {
    final uid = _uid ?? await ensureSignedIn();
    if (uid == null) return;
    await _txCollection(uid)!.doc(tx.id).set(tx.toJson());
  }

  Future<void> deleteTransaction(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _txCollection(uid)!.doc(id).delete();
  }

  Stream<List<BudgetModel>>? watchBudgets() {
    final uid = _uid;
    if (uid == null) return null;
    return _budgetCollection(uid)!.snapshots().map((snap) =>
        snap.docs.map((doc) => BudgetModel.fromJson(doc.data())).toList());
  }

  Future<void> upsertBudget(BudgetModel budget) async {
    final uid = _uid ?? await ensureSignedIn();
    if (uid == null) return;
    await _budgetCollection(uid)!.doc(budget.id).set(budget.toJson());
  }

  Future<void> deleteBudget(String id) async {
    final uid = _uid;
    if (uid == null) return;
    await _budgetCollection(uid)!.doc(id).delete();
  }
}
