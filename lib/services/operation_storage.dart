import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/financial_operation.dart';

class OperationStorage {
  OperationStorage(this.householdId);

  final String householdId;

  String get _expensesKey => 'ourbudget_expenses_$householdId';

  String get _incomesKey => 'ourbudget_incomes_$householdId';

  String get _transfersKey => 'ourbudget_transfers_$householdId';

  String get _deletedOperationsKey =>
      'ourbudget_deleted_operations_$householdId';

  String get _pendingOperationsKey =>
      'ourbudget_pending_operations_$householdId';

  String get _pendingOperationsBackupKey =>
      'ourbudget_pending_operations_backup_$householdId';

  Future<Map<String, String>> loadDeletedOperations() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_deletedOperationsKey);

    if (saved == null) return {};

    try {
      return Map<String, String>.from(jsonDecode(saved) as Map);
    } catch (error) {
      debugPrint('Ошибка чтения удалённых операций: $error');
      return {};
    }
  }

  Future<void> saveDeletedOperations(
    Map<String, String> deletedOperations,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _deletedOperationsKey,
      jsonEncode(deletedOperations),
    );
  }

  Future<Set<String>> loadPendingOperations() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_pendingOperationsKey);

    if (saved != null) {
      try {
        return Set<String>.from(jsonDecode(saved) as List);
      } catch (error) {
        debugPrint('Ошибка чтения основной очереди операций: $error');
      }
    }

    final backup = prefs.getString(_pendingOperationsBackupKey);

    if (backup != null) {
      try {
        final restored = Set<String>.from(jsonDecode(backup) as List);

        await prefs.setString(_pendingOperationsKey, backup);

        debugPrint('Очередь операций восстановлена из резервной копии');

        return restored;
      } catch (error) {
        debugPrint('Ошибка чтения резервной копии очереди: $error');
      }
    }

    return {};
  }

  Future<void> savePendingOperations(
    Set<String> pendingOperations,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final encoded = jsonEncode(pendingOperations.toList());

    await prefs.setString(_pendingOperationsKey, encoded);
    await prefs.setString(_pendingOperationsBackupKey, encoded);
  }

  Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_expensesKey);

    if (saved == null) return [];

    try {
      return (jsonDecode(saved) as List)
          .map((item) => Expense.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (error) {
      debugPrint('Ошибка чтения локальных расходов: $error');
      return [];
    }
  }

  Future<List<Income>> loadIncomes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_incomesKey);

    if (saved == null) return [];

    try {
      return (jsonDecode(saved) as List)
          .map((item) => Income.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (error) {
      debugPrint('Ошибка чтения локальных доходов: $error');
      return [];
    }
  }

  Future<List<Transfer>> loadTransfers() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_transfersKey);

    if (saved == null) return [];

    try {
      return (jsonDecode(saved) as List)
          .map((item) => Transfer.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (error) {
      debugPrint('Ошибка чтения локальных переводов: $error');
      return [];
    }
  }

  Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _expensesKey,
      jsonEncode(expenses.map((expense) => expense.toJson()).toList()),
    );
  }

  Future<void> saveIncomes(List<Income> incomes) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _incomesKey,
      jsonEncode(incomes.map((income) => income.toJson()).toList()),
    );
  }

  Future<void> saveTransfers(List<Transfer> transfers) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _transfersKey,
      jsonEncode(transfers.map((transfer) => transfer.toJson()).toList()),
    );
  }
}
