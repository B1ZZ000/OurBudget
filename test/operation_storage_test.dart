import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ourbudget/services/operation_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Восстановление очереди из резервной копии', () async {
    const householdId = 'test-household';

    SharedPreferences.setMockInitialValues({
      'ourbudget_pending_operations_$householdId': 'broken json',
      'ourbudget_pending_operations_backup_$householdId':
          '["operation-1", "operation-2"]',
    });

    final storage = OperationStorage(householdId);

    final pending = await storage.loadPendingOperations();

    expect(
      pending,
      {'operation-1', 'operation-2'},
    );

    final prefs = await SharedPreferences.getInstance();

    expect(
      prefs.getString('ourbudget_pending_operations_$householdId'),
      '["operation-1", "operation-2"]',
    );
  });

  test('Повреждение обеих копий очереди не вызывает сбой', () async {
    const householdId = 'test-household-corrupted';

    SharedPreferences.setMockInitialValues({
      'ourbudget_pending_operations_$householdId': 'broken main',
      'ourbudget_pending_operations_backup_$householdId': 'broken backup',
    });

    final storage = OperationStorage(householdId);

    final pending = await storage.loadPendingOperations();

    expect(pending, isEmpty);

    final prefs = await SharedPreferences.getInstance();

    expect(
      prefs.getString('ourbudget_pending_operations_$householdId'),
      'broken main',
    );

    expect(
      prefs.getString('ourbudget_pending_operations_backup_$householdId'),
      'broken backup',
    );
  });
}
