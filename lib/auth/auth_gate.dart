import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../theme/app_colors.dart';
import 'auth_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.onThemePressed,
    required this.homeBuilder,
  });

  final Future<void> Function(BuildContext) onThemePressed;
  final Widget Function(BuildContext context, String householdId) homeBuilder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;

        if (session != null) {
          return HouseholdGate(
            onThemePressed: () => onThemePressed(context),
            homeBuilder: homeBuilder,
          );
        }

        return const AuthPage();
      },
    );
  }
}

class HouseholdGate extends StatefulWidget {
  const HouseholdGate({
    super.key,
    required this.onThemePressed,
    required this.homeBuilder,
  });

  final VoidCallback onThemePressed;
  final Widget Function(BuildContext context, String householdId) homeBuilder;

  @override
  State<HouseholdGate> createState() => _HouseholdGateState();
}

class _HouseholdGateState extends State<HouseholdGate> {
  final _nameController = TextEditingController(text: 'Наш бюджет');
  final _codeController = TextEditingController();

  bool _loading = true;
  bool _processing = false;
  String? _message;
  Map<String, dynamic>? _household;

  @override
  void initState() {
    super.initState();
    _loadHousehold();
  }

  Future<void> _loadHousehold() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final result = await Supabase.instance.client.rpc(
        'get_my_households',
      );

      if (!mounted) return;

      final household =
          result.isNotEmpty ? Map<String, dynamic>.from(result.first) : null;

      if (household != null) {
        await prefs.setString(
          'ourbudget_last_household_id',
          household['household_id'] as String,
        );
      } else {
        await prefs.remove('ourbudget_last_household_id');
      }

      if (!mounted) return;

      setState(() {
        _household = household;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;

      final cachedHouseholdId = prefs.getString('ourbudget_last_household_id');

      setState(() {
        _household = cachedHouseholdId == null
            ? null
            : {'household_id': cachedHouseholdId};
        _message = cachedHouseholdId == null
            ? 'Не удалось загрузить общую книгу: $error'
            : null;
        _loading = false;
      });

      debugPrint('Ошибка загрузки общей книги: $error');
    }
  }

  Future<void> _createHousehold() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() => _message = 'Введите название книги');
      return;
    }

    await _runAction(() async {
      await Supabase.instance.client.rpc(
        'create_household',
        params: {'_name': _nameController.text.trim()},
      );
    });
  }

  Future<void> _joinHousehold() async {
    if (_codeController.text.trim().length != 8) {
      setState(() => _message = 'Введите код из 8 символов');
      return;
    }

    await _runAction(() async {
      await Supabase.instance.client.rpc(
        'join_household',
        params: {'_code': _codeController.text.trim()},
      );
    });
  }

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() {
      _processing = true;
      _message = null;
    });

    try {
      await action();
      await _loadHousehold();
    } catch (error) {
      if (!mounted) return;
      setState(() => _message = error.toString());
    } finally {
      if (mounted) {
        setState(() => _processing = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_household != null) {
      return widget.homeBuilder(
        context,
        _household!['household_id'] as String,
      );
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: AppColors.line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 52,
                      color: AppColors.gold,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Общий бюджет',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Создайте общую книгу или присоединитесь к уже существующей',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.muted),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Название общей книги',
                        prefixIcon: Icon(Icons.book_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _processing ? null : _createHousehold,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: const Color(0xFF171512),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Создать общую книгу'),
                    ),
                    const SizedBox(height: 28),
                    Divider(color: AppColors.line),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _codeController,
                      textCapitalization: TextCapitalization.characters,
                      maxLength: 8,
                      decoration: const InputDecoration(
                        labelText: 'Код приглашения',
                        prefixIcon: Icon(Icons.key_outlined),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _processing ? null : _joinHousehold,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.gold,
                        side: BorderSide(color: AppColors.gold),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Присоединиться по коду'),
                    ),
                    if (_processing) ...[
                      const SizedBox(height: 20),
                      const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ],
                    if (_message != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.red),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
