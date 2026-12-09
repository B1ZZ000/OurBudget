import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MonthlyBudgetData {
  const MonthlyBudgetData({
    required this.id,
    required this.amount,
    required this.categoryBudgets,
  });

  final String id;
  final double amount;
  final Map<String, double> categoryBudgets;
}

class MonthlyBudgetRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  String _cacheKey(String householdId, String month) {
    return 'ourbudget_monthly_budget_${householdId}_$month';
  }

  Future<void> _saveToCache({
    required String householdId,
    required String month,
    required MonthlyBudgetData? data,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _cacheKey(householdId, month);

    if (data == null) {
      await prefs.remove(key);
      return;
    }

    await prefs.setString(
      key,
      jsonEncode({
        'id': data.id,
        'amount': data.amount,
        'categoryBudgets': data.categoryBudgets,
      }),
    );
  }

  Future<MonthlyBudgetData?> loadFromCache({
    required String householdId,
    required String month,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_cacheKey(householdId, month));

    if (cached == null) return null;

    try {
      final data = jsonDecode(cached) as Map<String, dynamic>;

      return MonthlyBudgetData(
        id: data['id'] as String,
        amount: (data['amount'] as num).toDouble(),
        categoryBudgets: (data['categoryBudgets'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        ),
      );
    } catch (_) {
      await prefs.remove(_cacheKey(householdId, month));
      return null;
    }
  }

  Future<MonthlyBudgetData?> fetchMonthlyBudget({
    required String householdId,
    required String month,
  }) async {
    final budget = await _supabase
        .from('monthly_budgets')
        .select('id, amount')
        .eq('household_id', householdId)
        .eq('month', month)
        .maybeSingle();

    if (budget == null) {
      await _saveToCache(
        householdId: householdId,
        month: month,
        data: null,
      );
      return null;
    }

    final categoryRows = await _supabase
        .from('monthly_budget_categories')
        .select('category, amount')
        .eq('budget_id', budget['id'])
        .eq('household_id', householdId);

    final categoryBudgets = <String, double>{};

    for (final row in categoryRows) {
      categoryBudgets[row['category'] as String] =
          (row['amount'] as num).toDouble();
    }

    final result = MonthlyBudgetData(
      id: budget['id'] as String,
      amount: (budget['amount'] as num).toDouble(),
      categoryBudgets: categoryBudgets,
    );

    await _saveToCache(
      householdId: householdId,
      month: month,
      data: result,
    );

    return result;
  }

  Future<MonthlyBudgetData> saveMonthlyBudget({
    required String householdId,
    required String month,
    required double amount,
  }) async {
    final savedBudget = await _supabase
        .from('monthly_budgets')
        .upsert(
          {
            'household_id': householdId,
            'month': month,
            'amount': amount,
          },
          onConflict: 'household_id,month',
        )
        .select('id, amount')
        .single();

    return MonthlyBudgetData(
      id: savedBudget['id'] as String,
      amount: (savedBudget['amount'] as num).toDouble(),
      categoryBudgets: {},
    );
  }

  Future<void> saveCategoryBudget({
    required String budgetId,
    required String householdId,
    required String category,
    required double amount,
  }) async {
    await _supabase.from('monthly_budget_categories').upsert(
      {
        'budget_id': budgetId,
        'household_id': householdId,
        'category': category,
        'amount': amount,
      },
      onConflict: 'budget_id,category',
    );
  }

  Future<void> deleteCategoryBudget({
    required String budgetId,
    required String householdId,
    required String category,
  }) async {
    await _supabase
        .from('monthly_budget_categories')
        .delete()
        .eq('budget_id', budgetId)
        .eq('household_id', householdId)
        .eq('category', category);
  }
}
