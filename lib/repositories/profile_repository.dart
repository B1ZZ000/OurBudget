import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class ProfileRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> loadCachedProfiles(
    String householdId,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'ourbudget_profiles_$householdId';

    final savedProfiles = prefs.getString(cacheKey);

    if (savedProfiles == null) {
      return [];
    }

    try {
      return List<Map<String, dynamic>>.from(
        jsonDecode(savedProfiles),
      );
    } catch (error) {
      debugPrint('Ошибка чтения локальных профилей: $error');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchHouseholdProfiles(
    String householdId,
  ) async {
    final response = await _supabase.rpc(
      'get_household_profiles',
      params: {
        '_household_id': householdId,
      },
    );

    final profiles = List<Map<String, dynamic>>.from(response);

    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'ourbudget_profiles_$householdId';

    await prefs.setString(cacheKey, jsonEncode(profiles));

    return profiles;
  }

  Future<void> updateProfile({
    required String userId,
    required String displayName,
    required String gender,
  }) async {
    await _supabase.from('profiles').update({
      'display_name': displayName,
      'gender': gender,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', userId);
  }
}
