import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/financial_operation.dart';
import 'operation_storage.dart';
import 'operation_sync_service.dart';

class OperationQueueSyncService {
  OperationQueueSyncService({
    required this.storage,
    required this.syncService,
    required this.householdId,
  });

  final OperationStorage storage;
  final OperationSyncService syncService;
  final String householdId;

  Future<void> syncPendingOperations({
    required List<Expense> loadedExpenses,
    required List<Income> loadedIncomes,
    required Map<String, String> deletedOperations,
  }) async {
    final pendingOperations = await storage.loadPendingOperations();

    if (pendingOperations.isEmpty) return;

    for (final id in pendingOperations.toList()) {
      if (deletedOperations.containsKey(id)) {
        pendingOperations.remove(id);
        continue;
      }

      try {
        final expense = loadedExpenses.where((item) => item.id == id);

        if (expense.isNotEmpty) {
          final item = expense.first;

          await syncService.upsertOperation(syncService.operationToRow(
            householdId: householdId,
            userId: Supabase.instance.client.auth.currentUser!.id,
            id: item.id,
            type: 'expense',
            title: item.title,
            category: item.category,
            amount: item.amount,
            owner: item.owner,
            ownerId: item.ownerId,
            date: item.date,
            updatedAt: item.updatedAt,
          ));

          pendingOperations.remove(id);
          continue;
        }

        final income = loadedIncomes.where((item) => item.id == id);

        if (income.isNotEmpty) {
          final item = income.first;

          await syncService.upsertOperation(syncService.operationToRow(
            householdId: householdId,
            userId: Supabase.instance.client.auth.currentUser!.id,
            id: item.id,
            type: 'income',
            title: item.title,
            category: null,
            amount: item.amount,
            owner: item.owner,
            ownerId: item.ownerId,
            date: item.date,
            updatedAt: item.updatedAt,
          ));

          pendingOperations.remove(id);
          continue;
        }
      } catch (error) {
        debugPrint('Ошибка повторной отправки операции $id: $error');
      }
    }

    await storage.savePendingOperations(pendingOperations);
  }
}
