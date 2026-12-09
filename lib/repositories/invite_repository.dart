import 'package:supabase_flutter/supabase_flutter.dart';

class InviteRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> createInvite(String householdId) async {
    final code = await _supabase.rpc(
      'create_household_invite',
      params: {
        '_household_id': householdId,
      },
    );

    return code.toString();
  }
}
