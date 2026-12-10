import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/operation_storage.dart';
import '../services/operation_sync_service.dart';
import '../models/financial_operation.dart';

class OperationRepository {
  OperationRepository({
    required this.storage,
    required this.syncService,
    required this.householdId,
  });

  final OperationStorage storage;
  final OperationSyncService syncService;
  final String householdId;

  Future<List<Map<String, dynamic>>> fetchOperations() async {
    final response = await Supabase.instance.client
        .from('operations')
        .select(
          'id, type, title, category, amount, owner, owner_id, '
          'operation_date, updated_at, deleted_at, '
          'transfer_from_id, transfer_to_id',
        )
        .eq('household_id', householdId);

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> syncDeletedOperations({
    required List<Map<String, dynamic>> rows,
    required Map<String, String> deletedOperations,
  }) async {
    final rowsById = {
      for (final row in rows) row['id'] as String: row,
    };

    for (final entry in deletedOperations.entries) {
      try {
        final matchingRow = rowsById[entry.key];

        if (matchingRow == null) {
          continue;
        }

        final serverDeletedAt = matchingRow['deleted_at'];

        if (serverDeletedAt != null) {
          continue;
        }

        await Supabase.instance.client
            .from('operations')
            .update({'deleted_at': entry.value})
            .eq('id', entry.key)
            .eq('household_id', householdId);
      } catch (error) {
        debugPrint('Ошибка повторной синхронизации удаления: $error');
      }
    }
  }

  Future<bool> deleteOperation(String id) async {
    final deletedOperations = await storage.loadDeletedOperations();

    final deletedAt = DateTime.now().toUtc().toIso8601String();

    deletedOperations[id] = deletedAt;

    await storage.saveDeletedOperations(deletedOperations);

    final pendingOperations = await storage.loadPendingOperations();
    pendingOperations.remove(id);
    await storage.savePendingOperations(pendingOperations);

    try {
      await Supabase.instance.client
          .from('operations')
          .update({'deleted_at': deletedAt})
          .eq('id', id)
          .eq('household_id', householdId);
    } catch (error) {
      debugPrint('Удаление сохранено локально, синхронизация позже: $error');
    }

    return true;
  }

  Future<bool> saveOperation({
    required String id,
    required String type,
    required String title,
    required String? category,
    required double amount,
    required String owner,
    String? ownerId,
    String? transferFromId,
    String? transferToId,
    required DateTime date,
    required DateTime updatedAt,
  }) async {
    final deletedOperations = await storage.loadDeletedOperations();

    if (deletedOperations.containsKey(id)) {
      return false;
    }

    final pendingOperations = await storage.loadPendingOperations();
    pendingOperations.add(id);
    await storage.savePendingOperations(pendingOperations);

    try {
      final userId = Supabase.instance.client.auth.currentUser!.id;

      final row = syncService.operationToRow(
        householdId: householdId,
        userId: userId,
        id: id,
        type: type,
        title: title,
        category: category,
        amount: amount,
        owner: owner,
        ownerId: ownerId,
        transferFromId: transferFromId,
        transferToId: transferToId,
        date: date,
        updatedAt: updatedAt,
      );

      await syncService.upsertOperation(row);

      pendingOperations.remove(id);
      await storage.savePendingOperations(pendingOperations);

      return true;
    } catch (error) {
      debugPrint('Ошибка отправки операции в Supabase: $error');
      return false;
    }
  }

  Future<OperationMergeResult> mergeOperations({
    required List<Map<String, dynamic>> rows,
    required List<Expense> loadedExpenses,
    required List<Income> loadedIncomes,
    required List<Transfer> loadedTransfers,
    required Set<String> pendingOperations,
    required Map<String, String> deletedOperations,
  }) async {
    final mergedExpenses = <String, Expense>{};
    final mergedIncomes = <String, Income>{};
    final mergedTransfers = <String, Transfer>{};

    for (final row in rows) {
      final rowId = row['id'] as String;
      final deletedAt = row['deleted_at'] as String?;

      if (deletedAt != null) {
        deletedOperations[rowId] = deletedAt;
        continue;
      }

      if (deletedOperations.containsKey(rowId)) {
        continue;
      }

      final date = DateTime.parse(row['operation_date'] as String);

      if (row['type'] == 'expense') {
        final expense = Expense(
          id: row['id'] as String,
          title: row['title'] as String,
          category: (row['category'] as String?) ?? 'Другое',
          amount: (row['amount'] as num).toDouble(),
          owner: row['owner'] as String,
          ownerId: row['owner_id'] as String?,
          date: date,
          updatedAt: DateTime.tryParse(row['updated_at'] as String? ?? ''),
        );
        mergedExpenses[expense.id] = expense;
      } else if (row['type'] == 'income') {
        final income = Income(
          id: row['id'] as String,
          title: row['title'] as String,
          amount: (row['amount'] as num).toDouble(),
          owner: row['owner'] as String,
          ownerId: row['owner_id'] as String?,
          date: date,
          updatedAt: DateTime.tryParse(row['updated_at'] as String? ?? ''),
        );
        mergedIncomes[income.id] = income;
      } else if (row['type'] == 'transfer') {
        final transfer = Transfer(
          id: row['id'] as String,
          title: row['title'] as String? ?? '',
          amount: (row['amount'] as num).toDouble(),
          fromOwner: row['owner'] as String,
          fromOwnerId: row['transfer_from_id'] as String?,
          toOwner: '',
          toOwnerId: row['transfer_to_id'] as String?,
          date: date,
          updatedAt: DateTime.tryParse(row['updated_at'] as String? ?? ''),
        );
        mergedTransfers[transfer.id] = transfer;
      }
    }

    for (final expense in loadedExpenses) {
      if (pendingOperations.contains(expense.id) &&
          !deletedOperations.containsKey(expense.id) &&
          !mergedExpenses.containsKey(expense.id)) {
        mergedExpenses[expense.id] = expense;
      }
    }

    for (final income in loadedIncomes) {
      if (pendingOperations.contains(income.id) &&
          !deletedOperations.containsKey(income.id) &&
          !mergedIncomes.containsKey(income.id)) {
        mergedIncomes[income.id] = income;
      }
    }

    for (final transfer in loadedTransfers) {
      if (pendingOperations.contains(transfer.id) &&
          !deletedOperations.containsKey(transfer.id) &&
          !mergedTransfers.containsKey(transfer.id)) {
        mergedTransfers[transfer.id] = transfer;
      }
    }

    return OperationMergeResult(
      expenses: mergedExpenses.values.toList(),
      incomes: mergedIncomes.values.toList(),
      transfers: mergedTransfers.values.toList(),
      deletedOperations: deletedOperations,
    );
  }
}

class OperationMergeResult {
  OperationMergeResult({
    required this.expenses,
    required this.incomes,
    required this.transfers,
    required this.deletedOperations,
  });

  final List<Expense> expenses;
  final List<Income> incomes;
  final List<Transfer> transfers;
  final Map<String, String> deletedOperations;
}
