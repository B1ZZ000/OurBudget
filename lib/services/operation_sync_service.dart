import 'package:supabase_flutter/supabase_flutter.dart';

class OperationSyncService {
  Map<String, dynamic> operationToRow({
    required String householdId,
    required String userId,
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
  }) {
    return {
      'id': id,
      'household_id': householdId,
      'created_by': userId,
      'type': type,
      'title': title,
      'category': category,
      'amount': amount,
      'owner': owner,
      if (ownerId != null) 'owner_id': ownerId,
      if (transferFromId != null) 'transfer_from_id': transferFromId,
      if (transferToId != null) 'transfer_to_id': transferToId,
      'operation_date': date.toIso8601String().split('T').first,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  Future<void> upsertOperation(Map<String, dynamic> row) async {
    final supabase = Supabase.instance.client;

    await supabase.rpc(
      'save_household_operation',
      params: {
        'p_id': row['id'],
        'p_household_id': row['household_id'],
        'p_created_by': row['created_by'],
        'p_type': row['type'],
        'p_title': row['title'],
        'p_category': row['category'],
        'p_amount': row['amount'],
        'p_owner': row['owner'],
        'p_owner_id': row['owner_id'],
        'p_operation_date': row['operation_date'],
        'p_updated_at': row['updated_at'],
        'p_transfer_from_id': row['transfer_from_id'],
        'p_transfer_to_id': row['transfer_to_id'],
      },
    );
  }
}
