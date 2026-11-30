import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://bvpthojpanetmstreeea.supabase.co',
    publishableKey: 'sb_publishable_19DsFEHfCO7dttxdqLb0pw_C3ugk_P0',
  );

  runApp(const OurBudgetApp());
}

Color _bg = Color(0xFF090F1D);
Color _surface = Color(0xFF111B2D);
Color _surface2 = Color(0xFF17243A);
Color _gold = Color(0xFFD8B36A);
Color _goldSoft = Color(0xFF9D7C43);
Color _text = Color(0xFFF3F1EC);
Color _muted = Color(0xFF8D9AAF);
Color _line = Color(0xFF26344A);
Color _green = Color(0xFF79B89B);
Color _red = Color(0xFFD98787);
Color _heroStart = Color(0xFF1C1D21);

const List<String> _expenseCategories = ['Продукты', 'Кафе и рестораны', 'Доставка еды', 'Такси', 'Общественный транспорт', 'Автомобиль', 'Топливо', 'Жильё', 'Аренда', 'Коммунальные услуги', 'Интернет и связь', 'Покупки', 'Одежда и обувь', 'Дом и быт', 'Здоровье', 'Аптека', 'Спорт', 'Красота и уход', 'Развлечения', 'Кино и мероприятия', 'Путешествия', 'Подписки', 'Образование', 'Подарки', 'Питомцы', 'Переводы', 'Другое'];


class OurBudgetApp extends StatefulWidget {
  const OurBudgetApp({super.key});

  @override
  State<OurBudgetApp> createState() => _OurBudgetAppState();
}

class _OurBudgetAppState extends State<OurBudgetApp>
    with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.dark;

  bool get _isDark => _themeMode == ThemeMode.dark ||
      (_themeMode == ThemeMode.system &&
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('ourbudget_theme') ?? 'dark';
    if (!mounted) return;
    setState(() {
      _themeMode = switch (saved) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };
      _applyPalette(_isDark);
    });
  }

  Future<void> _setTheme(ThemeMode mode) async {
    setState(() {
      _themeMode = mode;
      _applyPalette(_isDark);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ourbudget_theme', switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.system => 'system',
      ThemeMode.dark => 'dark',
    });
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeMode == ThemeMode.system) {
      setState(() => _applyPalette(_isDark));
    }
  }

  void _applyPalette(bool dark) {
    if (dark) {
      _bg = const Color(0xFF101114);
      _surface = const Color(0xFF1A1B1F);
      _surface2 = const Color(0xFF222329);
      _gold = const Color(0xFFC2A477);
      _goldSoft = const Color(0xFF92764F);
      _text = const Color(0xFFF1EFEA);
      _muted = const Color(0xFF92939A);
      _line = const Color(0xFF303137);
      _green = const Color(0xFF83A995);
      _red = const Color(0xFFD18B87);
      _heroStart = const Color(0xFF25262C);
    } else {
      _bg = const Color(0xFFEDE9E0);
      _surface = const Color(0xFFF8F6F0);
      _surface2 = const Color(0xFFE5DFD3);
      _gold = const Color(0xFFAE9167);
      _goldSoft = const Color(0xFF8B7557);
      _text = const Color(0xFF292720);
      _muted = const Color(0xFF898478);
      _line = const Color(0xFFD8D1C5);
      _green = const Color(0xFF557C65);
      _red = const Color(0xFFB45F58);
      _heroStart = const Color(0xFFF3EFE6);
    }
  }

  ThemeData _buildTheme(bool dark) {
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: _bg,
      colorScheme: ColorScheme(
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: _gold,
        onPrimary: dark ? const Color(0xFF171512) : const Color(0xFFFFFCF6),
        secondary: _gold,
        onSecondary: dark ? const Color(0xFF171512) : const Color(0xFFFFFCF6),
        surface: _surface,
        onSurface: _text,
        error: _red,
        onError: Colors.white,
      ),
      fontFamily: 'Segoe UI',
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          color: _text, fontSize: 28, fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(
          color: _text, fontSize: 20, fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(color: _text, fontSize: 14),
        bodySmall: TextStyle(color: _muted, fontSize: 12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _bg,
        labelStyle: TextStyle(color: _muted),
        hintStyle: TextStyle(color: _muted),
        contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: _line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: _gold, width: 1.3),
        ),
      ),
    );
  }

  Future<void> _showThemePicker(BuildContext dialogContext) async {
    final selected = await showDialog<ThemeMode>(
      context: dialogContext,
      builder: (context) => SimpleDialog(
        title: Text('Оформление'),
        children: [
          _themeOption(context, 'Obsidian', 'Тёмная тема', ThemeMode.dark),
          _themeOption(context, 'Ivory', 'Светлая тема', ThemeMode.light),
          _themeOption(context, 'Как на устройстве', 'Автоматическое переключение', ThemeMode.system),
        ],
      ),
    );
    if (selected != null) await _setTheme(selected);
  }

  Widget _themeOption(
    BuildContext context, String title, String subtitle, ThemeMode mode,
  ) {
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, mode),
      child: Row(
        children: [
          Icon(
            _themeMode == mode ? Icons.radio_button_checked : Icons.radio_button_off,
            color: _themeMode == mode ? _gold : _muted,
          ),
          SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
              SizedBox(height: 3),
              Text(subtitle, style: TextStyle(color: _muted, fontSize: 12)),
            ],
          )),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _applyPalette(_isDark);
    return MaterialApp(
      title: 'OurBudget',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(false),
      darkTheme: _buildTheme(true),
      themeMode: _themeMode,
      home: AuthGate(
  onThemePressed: _showThemePicker,
),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.onThemePressed});

  final Future<void> Function(BuildContext) onThemePressed;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = Supabase.instance.client.auth.currentSession;

        if (session != null) {
          return HouseholdGate(
  onThemePressed: () => onThemePressed(context),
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
  });

  final VoidCallback onThemePressed;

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
    try {
      final result = await Supabase.instance.client.rpc(
        'get_my_households',
      );

      if (!mounted) return;

      setState(() {
        _household = result.isNotEmpty
            ? Map<String, dynamic>.from(result.first)
            : null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _message = 'Не удалось загрузить общую книгу: $error';
        _loading = false;
      });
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
      return HomePage(
  onThemePressed: widget.onThemePressed,
  householdId: _household!['household_id'] as String,
);
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Card(
              color: _surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: _line),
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
                      color: _gold,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Общий бюджет',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _text,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Создайте общую книгу или присоединитесь к уже существующей',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted),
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
                        backgroundColor: _gold,
                        foregroundColor: const Color(0xFF171512),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('Создать общую книгу'),
                    ),
                    const SizedBox(height: 28),
                    Divider(color: _line),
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
                        foregroundColor: _gold,
                        side: BorderSide(color: _gold),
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
                        style: TextStyle(color: _red),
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

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _loading = false;
  bool _showPassword = false;
  String? _message;

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() => _message = 'Заполни почту и пароль');
      return;
    }

    if (password.length < 6) {
      setState(() => _message = 'Пароль должен содержать минимум 6 символов');
      return;
    }

    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final auth = Supabase.instance.client.auth;

      if (_isLogin) {
        await auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (mounted) {
          setState(() => _message = 'Вход выполнен');
        }
      } else {
        final response = await auth.signUp(
          email: email,
          password: password,
        );

        if (mounted && response.session == null) {
          setState(() {
            _message = 'Аккаунт создан. Проверь почту и подтверди адрес, '
                'затем войди в приложение.';
          });
        }
      }
    } on AuthException catch (error) {
      if (mounted) {
        setState(() => _message = error.message);
      }
    } catch (error) {
      if (mounted) {
        setState(() => _message = 'Ошибка: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              color: _surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
                side: BorderSide(color: _line),
              ),
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 52,
                      color: _gold,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'OurBudget',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _text,
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isLogin
                          ? 'Войдите в свой аккаунт'
                          : 'Создайте аккаунт',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _muted),
                    ),
                    const SizedBox(height: 28),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Электронная почта',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: !_showPassword,
                      autofillHints: [
                        _isLogin
                            ? AutofillHints.password
                            : AutofillHints.newPassword,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Пароль',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() => _showPassword = !_showPassword);
                          },
                          icon: Icon(
                            _showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: const Color(0xFF171512),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _isLogin ? 'Войти' : 'Создать аккаунт',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () {
                              setState(() {
                                _isLogin = !_isLogin;
                                _message = null;
                              });
                            },
                      child: Text(
                        _isLogin
                            ? 'Нет аккаунта? Зарегистрироваться'
                            : 'Уже есть аккаунт? Войти',
                        style: TextStyle(color: _gold),
                      ),
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _message!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _gold),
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
class Expense {
  Expense({
    required this.title,
    required this.category,
    required this.amount,
    required this.owner,
    required this.date,
  });

  final String title;
  final String category;
  final double amount;
  final String owner;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'title': title,
    'category': category,
    'amount': amount,
    'owner': owner,
    'date': date.toIso8601String(),
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    title: json['title'] as String,
    category: json['category'] as String,
    amount: (json['amount'] as num).toDouble(),
    owner: json['owner'] as String,
    date: DateTime.parse(json['date'] as String),
  );
}
class Income {
  Income({
    required this.title,
    required this.amount,
    required this.owner,
    required this.date,
  });

  final String title;
  final double amount;
  final String owner;
  final DateTime date;

  Map<String, dynamic> toJson() => {
    'title': title,
    'amount': amount,
    'owner': owner,
    'date': date.toIso8601String(),
  };

  factory Income.fromJson(Map<String, dynamic> json) => Income(
    title: json['title'] as String,
    amount: (json['amount'] as num).toDouble(),
    owner: json['owner'] as String,
    date: DateTime.parse(json['date'] as String),
  );
}
class HomePage extends StatefulWidget {
  HomePage({
  super.key,
  required this.onThemePressed,
  required this.householdId,
});

final VoidCallback onThemePressed;
final String householdId;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
@override
  void initState() {
    super.initState();
    _loadExpenses();
    _loadIncomes();
  }

  Future<void> _loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('ourbudget_expenses');

    if (saved == null) {
      await _saveExpenses();
      return;
    }

    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      final loaded = decoded
          .map((item) => Expense.fromJson(item as Map<String, dynamic>))
          .toList();

      if (!mounted) return;

      setState(() {
        expenses
          ..clear()
          ..addAll(loaded);
      });
    } catch (error) {
      debugPrint('Ошибка загрузки расходов: $error');
    }
  }

Future<void> _loadIncomes() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('ourbudget_incomes');

    if (saved == null) {
      await _saveIncomes();
      return;
    }

    try {
      final decoded = jsonDecode(saved) as List<dynamic>;
      final loaded = decoded
          .map((item) => Income.fromJson(item as Map<String, dynamic>))
          .toList();

      if (!mounted) return;

      setState(() {
        incomes
          ..clear()
          ..addAll(loaded);
      });
    } catch (error) {
      debugPrint('Ошибка загрузки доходов: $error');
    }
  }

  Future<void> _saveExpenses() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'ourbudget_expenses',
      jsonEncode(expenses.map((expense) => expense.toJson()).toList()),
    );
  }
Future<void> _saveIncomes() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'ourbudget_incomes',
      jsonEncode(incomes.map((income) => income.toJson()).toList()),
    );
  }
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
int tab = 0;
String operationFilter = 'Все';

  final List<Expense> expenses = [];
  final List<Income> incomes = [];

  static final _monthNames = [
    'Январь', 'Февраль', 'Март', 'Апрель', 'Май', 'Июнь',
    'Июль', 'Август', 'Сентябрь', 'Октябрь', 'Ноябрь', 'Декабрь',
  ];

  String get monthLabel => '${_monthNames[month.month - 1]} ${month.year}';

  List<Expense> get visibleExpenses {
    final result = expenses.where((e) =>
      e.date.year == month.year && e.date.month == month.month
    ).toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  List<Income> get visibleIncomes {
    final result = incomes.where((e) =>
      e.date.year == month.year && e.date.month == month.month
    ).toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  double get total => visibleExpenses.fold(0, (sum, e) => sum + e.amount);

  double get incomeTotal =>
      visibleIncomes.fold(0, (sum, e) => sum + e.amount);

  double get balance => incomeTotal - total;

  double byOwner(String owner) => visibleExpenses
      .where((e) => e.owner == owner)
      .fold(0, (sum, e) => sum + e.amount);

  String money(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]} ',
    );

    return '$whole,${parts[1]} ₽';
  }

  String dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}';

  void changeMonth(int delta) {
    setState(() => month = DateTime(month.year, month.month + delta));
  }

  Future<void> addExpense({Expense? editingExpense}) async {
    final titleController = TextEditingController(text: editingExpense?.title ?? '');
    final amountController = TextEditingController(text: editingExpense?.amount.toString() ?? '');
    String owner = editingExpense?.owner ?? 'Я';
    String category = editingExpense?.category ?? 'Другое';
    DateTime date = editingExpense?.date ?? DateTime.now();

    final categories = _expenseCategories;

    final result = await showDialog<Expense>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) => AlertDialog(
          backgroundColor: _surface2,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: _line),
          ),
          title: Text(
            (editingExpense == null ? 'Новый расход' : 'Редактирование расхода'),
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'На что потратили',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                  ),
                  SizedBox(height: 13),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Сумма',
                      suffixText: '₽',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  SizedBox(height: 13),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Категория',
                      style: TextStyle(
                        color: _muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 9),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 3.15,
                    children: categories.map((item) {
                      final selected = category == item;
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => refreshDialog(() => category = item),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: selected ? _gold.withOpacity(0.13) : _surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: selected ? _gold : _line),
                          ),
                          child: Row(
                            children: [
                              Icon(_categoryIcon(item),
                                color: selected ? _gold : _muted, size: 18),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(item,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: _text, fontSize: 12,
                                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Кто оплатил',
                      style: TextStyle(color: _muted, fontSize: 12,
                        fontWeight: FontWeight.w600)),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _payerOption(
                          label: 'Я',
                          icon: Icons.person_outline_rounded,
                          selected: owner == 'Я',
                          onTap: () => refreshDialog(() => owner = 'Я'),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _payerOption(
                          label: 'Девушка',
                          icon: Icons.favorite_border_rounded,
                          selected: owner == 'Девушка',
                          onTap: () => refreshDialog(() => owner = 'Девушка'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.calendar_today_outlined, color: _gold,
                    ),
                    title: Text('Дата покупки'),
                    subtitle: Text(dateLabel(date)),
                    trailing: Icon(Icons.chevron_right, color: _muted),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: date,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (picked != null) {
                        refreshDialog(() => date = picked);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold, foregroundColor: _bg,
              ),
              onPressed: () {
                final value = double.tryParse(
                  amountController.text.trim().replaceAll(' ', '')
                      .replaceAll(',', '.'),
                );
                if (titleController.text.trim().isEmpty ||
                    value == null || value <= 0) {
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  Expense(
                    title: titleController.text.trim(),
                    category: category,
                    amount: value,
                    owner: owner,
                    date: date,
                  ),
                );
              },
              child: Text(editingExpense == null ? 'Добавить' : 'Сохранить изменения'),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    amountController.dispose();

    if (result != null && mounted) {
  setState(() {
    final index =
        editingExpense == null ? -1 : expenses.indexOf(editingExpense);

    if (index >= 0) {
      expenses[index] = result;
    } else {
      expenses.insert(0, result);
    }
  });

  await _saveExpenses();
}
  }

Future<void> addIncome({Income? editingIncome}) async {
    final titleController = TextEditingController(
      text: editingIncome?.title ?? '',
    );
    final amountController = TextEditingController(
      text: editingIncome?.amount.toString() ?? '',
    );

    String owner = editingIncome?.owner ?? 'Я';
    DateTime date = editingIncome?.date ?? DateTime.now();

    final result = await showDialog<Income>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) => AlertDialog(
          backgroundColor: _surface2,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: _line),
          ),
          title: Text(
            editingIncome == null
                ? 'Новый доход'
                : 'Редактирование дохода',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: 'Источник дохода',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                ),
                SizedBox(height: 13),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Сумма',
                    suffixText: '₽',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
                SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Кому поступили деньги',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _payerOption(
                        label: 'Я',
                        icon: Icons.person_outline_rounded,
                        selected: owner == 'Я',
                        onTap: () => refreshDialog(() => owner = 'Я'),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: _payerOption(
                        label: 'Девушка',
                        icon: Icons.favorite_border_rounded,
                        selected: owner == 'Девушка',
                        onTap: () =>
                            refreshDialog(() => owner = 'Девушка'),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.calendar_today_outlined,
                    color: _gold,
                  ),
                  title: Text('Дата получения'),
                  subtitle: Text(dateLabel(date)),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: _muted,
                  ),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2035),
                    );

                    if (picked != null) {
                      refreshDialog(() => date = picked);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _bg,
              ),
              onPressed: () {
                final value = double.tryParse(
                  amountController.text.trim()
                      .replaceAll(' ', '')
                      .replaceAll(',', '.'),
                );

                if (titleController.text.trim().isEmpty ||
                    value == null ||
                    value <= 0) {
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  Income(
                    title: titleController.text.trim(),
                    amount: value,
                    owner: owner,
                    date: date,
                  ),
                );
              },
              child: Text(
                editingIncome == null
                    ? 'Добавить'
                    : 'Сохранить изменения',
              ),
            ),
          ],
        ),
      ),
    );

    titleController.dispose();
    amountController.dispose();

    if (result != null && mounted) {
      setState(() {
        final index = editingIncome == null
            ? -1
            : incomes.indexOf(editingIncome);

        if (index >= 0) {
          incomes[index] = result;
        } else {
          incomes.insert(0, result);
        }
      });

      await _saveIncomes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 850;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (desktop) _sideNavigation(),
                Expanded(
                  child: Column(
                    children: [
                      _topBar(desktop),
                      Expanded(
                        child: _pageContent(desktop),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: desktop ? null : _bottomNavigation(),
          floatingActionButton: tab == 0
              ? FloatingActionButton.extended(
                  onPressed: addExpense,
                  backgroundColor: _gold,
                  foregroundColor: _bg,
                  elevation: 5,
                  icon: Icon(Icons.add_rounded),
                  label: Text(
                    'Добавить расход',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : tab == 1
                  ? FloatingActionButton.extended(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: _surface2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(22),
                            ),
                          ),
                          builder: (context) => SafeArea(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ListTile(
                                    leading: Icon(
                                      Icons.remove_circle_outline,
                                      color: _red,
                                    ),
                                    title: Text(
                                      'Добавить расход',
                                      style: TextStyle(color: _text),
                                    ),
                                    onTap: () {
                                      Navigator.pop(context);
                                      addExpense();
                                    },
                                  ),
                                  ListTile(
                                    leading: Icon(
                                      Icons.add_circle_outline,
                                      color: _green,
                                    ),
                                    title: Text(
                                      'Добавить доход',
                                      style: TextStyle(color: _text),
                                    ),
                                    onTap: () {
                                      Navigator.pop(context);
                                      addIncome();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                      backgroundColor: _gold,
                      foregroundColor: _bg,
                      elevation: 5,
                      icon: Icon(Icons.add_rounded),
                      label: Text(
                        'Добавить операцию',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    )
                  : null,
        );
      },
    );
  }

  Widget _sideNavigation() {
    return Container(
      width: 238,
      decoration: BoxDecoration(
        color: _surface,
        border: Border(right: BorderSide(color: _line)),
      ),
      padding: EdgeInsets.fromLTRB(18, 24, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [_gold, _goldSoft],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.account_balance_wallet_rounded,
                  color: _bg, size: 21,
                ),
              ),
              SizedBox(width: 11),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OurBudget',
                    style: TextStyle(
                      color: _text, fontSize: 17,
                      fontWeight: FontWeight.w800, letterSpacing: -0.4,
                    ),
                  ),
                  Text(
                    'ОБЩИЙ БЮДЖЕТ',
                    style: TextStyle(
                      color: _muted, fontSize: 9,
                      letterSpacing: 1.5, fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 42),
          _SectionLabel('МЕНЮ'),
          SizedBox(height: 12),
          _navItem(0, Icons.grid_view_rounded, 'Главная'),
          _navItem(1, Icons.receipt_long_rounded, 'Операции'),
          _navItem(2, Icons.insert_chart_outlined_rounded, 'Статистика'),
          _navItem(3, Icons.description_outlined, 'Отчёты'),
          Spacer(),
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _bg, borderRadius: BorderRadius.circular(15),
              border: Border.all(color: _line),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline, color: _gold, size: 18),
                SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Ваш общий бюджет\nв одном месте',
                    style: TextStyle(
                      color: _muted, fontSize: 11, height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),
          Text(
            'Версия прототипа 0.2',
            style: TextStyle(color: _muted, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = tab == index;
    return Padding(
      padding: EdgeInsets.only(bottom: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => tab = index),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 160),
          padding: EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? _gold.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? _gold.withValues(alpha: 0.22) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: selected ? _gold : _muted),
              SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: selected ? _text : _muted,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

Future<void> _createInvite() async {
  try {
    final code = await Supabase.instance.client.rpc(
      'create_household_invite',
      params: {'_household_id': widget.householdId},
    );

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Приглашение в общую книгу'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Передай этот код участнику:'),
            const SizedBox(height: 16),
            SelectableText(
              code.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
                color: _gold,
              ),
            ),
            const SizedBox(height: 12),
            const Text('Код действует 24 часа и используется один раз.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(
                ClipboardData(text: code.toString()),
              );
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Скопировать код'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  } catch (error) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Не удалось создать приглашение: $error')),
    );
  }
}  
Widget _topBar(bool desktop) {
    return Container(
      height: 76,
      padding: EdgeInsets.symmetric(horizontal: desktop ? 34 : 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _line, width: 0.7)),
      ),
      child: Row(
        children: [
          if (!desktop) ...[
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: _gold, size: 18,
              ),
            ),
            SizedBox(width: 10),
            Text(
              'OurBudget',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ] else ...[
            Text(
              ['Обзор бюджета', 'История операций', 'Статистика', 'Отчёты'][tab],
              style: TextStyle(
                color: _text, fontSize: 16, fontWeight: FontWeight.w600,
              ),
            ),
          ],
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(
              color: _surface, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _line),
            ),
            child: Row(
              children: [
                Icon(Icons.people_alt_outlined, color: _gold, size: 16),
                SizedBox(width: 7),
                Text(
                  'Общий бюджет',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
                    SizedBox(width: 6),
          IconButton(
            tooltip: 'Пригласить участника',
            onPressed: _createInvite,
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(
              minWidth: 38,
              minHeight: 38,
            ),
            icon: Icon(
              Icons.person_add_alt_1_rounded,
              color: _gold,
              size: 20,
            ),
          ),
          IconButton(
            tooltip: 'Оформление',
            onPressed: widget.onThemePressed,
            icon: Icon(Icons.contrast_rounded, color: _gold),
          ),
PopupMenuButton<String>(
            tooltip: 'Аккаунт',
            icon: Icon(Icons.account_circle_outlined, color: _gold),
            onSelected: (value) async {
              if (value == 'logout') {
                await Supabase.instance.client.auth.signOut();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 18),
                    SizedBox(width: 10),
                    Text('Выйти из аккаунта'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bottomNavigation() {
    return NavigationBar(
      height: 66,
      backgroundColor: _surface,
      indicatorColor: _gold.withValues(alpha: 0.15),
      selectedIndex: tab,
      onDestinationSelected: (value) => setState(() => tab = value),
      destinations: [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view),
          label: 'Главная',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined), label: 'Операции',
        ),
        NavigationDestination(
          icon: Icon(Icons.insert_chart_outlined), label: 'Статистика',
        ),
        NavigationDestination(
          icon: Icon(Icons.description_outlined), label: 'Отчёты',
        ),
      ],
    );
  }

  Widget _pageContent(bool desktop) {
    final horizontal = desktop ? 34.0 : 18.0;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 1180),
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 25, horizontal, 110),
          children: [
            if (tab == 0) _dashboard(desktop)
            else if (tab == 1) _operationsPage()
            else if (tab == 2) _statisticsPage()
            else _reportsPage(),
          ],
        ),
      ),
    );
  }

  Widget _dashboard(bool desktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _monthSelector(),
        SizedBox(height: 22),
        _heroCard(),
        SizedBox(height: 22),
        _sectionHeading('Последние операции', 'Все операции', () {
          setState(() => tab = 1);
        }),
        SizedBox(height: 12),
        if (visibleExpenses.isEmpty)
          _emptyState('За этот месяц расходов пока нет')
        else
          ...visibleExpenses.take(5).map(_expenseTile),
        SizedBox(height: 18),
        _privacyNote(),
      ],
    );
  }

  Widget _monthSelector() {
    return Row(
      children: [
        Text(
          'Ваши финансы',
          style: TextStyle(
            color: _text, fontSize: 23, fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),
        Spacer(),
        _monthButton(Icons.chevron_left_rounded, () => changeMonth(-1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            monthLabel,
            style: TextStyle(
              color: _text, fontSize: 13, fontWeight: FontWeight.w600,
            ),
          ),
        ),
        _monthButton(Icons.chevron_right_rounded, () => changeMonth(1)),
      ],
    );
  }

  Widget _monthButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 34, height: 34,
        decoration: BoxDecoration(
          color: _surface, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _line),
        ),
        child: Icon(icon, size: 20, color: _muted),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_heroStart, _surface2, _surface],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 25, offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 31, height: 31,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: _gold, size: 17,
                ),
              ),
              SizedBox(width: 10),
              Text(
                'ОБЩИЕ РАСХОДЫ ЗА МЕСЯЦ',
                style: TextStyle(
                  color: _muted, fontSize: 10, letterSpacing: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 15),
          Text(
            money(total),
            style: TextStyle(
              color: _text, fontSize: 36, fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Все расходы вашей общей книги',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          SizedBox(height: 23),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          SizedBox(height: 17),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 430;
              return Row(
                children: [
                  Expanded(
                    child: _personSummary(
                      'Я', byOwner('Я'), Icons.person_outline_rounded,
                    ),
                  ),
                  Container(
                    width: 1, height: 42,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: compact ? 13 : 24),
                      child: _personSummary(
                        'Девушка', byOwner('Девушка'),
                        Icons.favorite_border_rounded,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _personSummary(String name, double value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: _gold, size: 18),
        SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(color: _muted, fontSize: 11)),
              SizedBox(height: 4),
              Text(
                money(value),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _text, fontSize: 16, fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(
    String title, String action, VoidCallback onPressed,
  ) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: _text, fontSize: 16, fontWeight: FontWeight.w700,
          ),
        ),
        Spacer(),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(foregroundColor: _gold),
          child: Text(action, style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  Future<void> editExpense(Expense expense) async {
    await addExpense(editingExpense: expense);
  }

  Future<void> deleteExpense(Expense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Удалить расход?'),
        content: Text('Вы действительно хотите удалить эту запись?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Удалить')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
  setState(() {
    expenses.remove(expense);
  });

  await _saveExpenses();
}
  }
Future<void> deleteIncome(Income income) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Удалить доход?'),
      content: Text('Вы действительно хотите удалить эту запись?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text('Отмена'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text('Удалить'),
        ),
      ],
    ),
  );

  if (confirmed == true && mounted) {
    setState(() {
      incomes.remove(income);
    });

    await _saveIncomes();
  }
}
  Widget _payerOption({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 13, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? _gold.withOpacity(0.13) : _surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: selected ? _gold : _line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? _gold : _muted, size: 19),
            SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: _text,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
Widget _expenseTile(Expense expense) {
    final icon = _categoryIcon(expense.category);
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _line.withValues(alpha: 0.75)),
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _gold, size: 19),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _text, fontSize: 13, fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  '${expense.category}  ·  ${expense.owner}  ·  ${dateLabel(expense.date)}',
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          Text('−${money(expense.amount)}', style: TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w700)),
          PopupMenuButton<String>(icon: Icon(Icons.more_vert, color: _muted, size: 19), color: _surface2, onSelected: (value) { if (value == 'edit') editExpense(expense); if (value == 'delete') deleteExpense(expense); }, itemBuilder: (context) => [PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, color: _gold, size: 18), SizedBox(width: 10), Text('Редактировать', style: TextStyle(color: _text))])), PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: _red, size: 18), SizedBox(width: 10), Text('Удалить', style: TextStyle(color: _red))]))]),
        ],
      ),
    );
  }
Widget _incomeTile(Income income) {
  return Container(
    margin: EdgeInsets.only(bottom: 8),
    padding: EdgeInsets.symmetric(horizontal: 13, vertical: 12),
    decoration: BoxDecoration(
      color: _surface,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: _line.withValues(alpha: 0.75)),
    ),
    child: Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: _green.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.trending_up_rounded,
            color: _green,
            size: 19,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                income.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _text,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Доход  ·  ${income.owner}  ·  ${dateLabel(income.date)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: _muted, fontSize: 10),
              ),
            ],
          ),
        ),
        SizedBox(width: 8),
        Text(
          '+${money(income.amount)}',
          style: TextStyle(
            color: _green,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: _muted, size: 19),
          color: _surface2,
          onSelected: (value) {
            if (value == 'edit') addIncome(editingIncome: income);
            if (value == 'delete') deleteIncome(income);
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, color: _gold, size: 18),
                  SizedBox(width: 10),
                  Text('Редактировать', style: TextStyle(color: _text)),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete_outline, color: _red, size: 18),
                  SizedBox(width: 10),
                  Text('Удалить', style: TextStyle(color: _red)),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
IconData _categoryIcon(String category) {
    switch (category) {
      case 'Продукты':
        return Icons.shopping_basket_outlined;
      case 'Кафе и рестораны':
        return Icons.restaurant_outlined;
      case 'Доставка еды':
        return Icons.delivery_dining_rounded;
      case 'Такси':
        return Icons.local_taxi_outlined;
      case 'Общественный транспорт':
        return Icons.directions_bus_outlined;
      case 'Автомобиль':
        return Icons.directions_car_outlined;
      case 'Топливо':
        return Icons.local_gas_station_outlined;
      case 'Жильё':
      case 'Аренда':
        return Icons.home_outlined;
      case 'Коммунальные услуги':
        return Icons.electrical_services_outlined;
      case 'Интернет и связь':
        return Icons.wifi_rounded;
      case 'Покупки':
        return Icons.shopping_bag_outlined;
      case 'Одежда и обувь':
        return Icons.checkroom_outlined;
      case 'Дом и быт':
        return Icons.chair_outlined;
      case 'Здоровье':
      case 'Аптека':
        return Icons.medical_services_outlined;
      case 'Спорт':
        return Icons.fitness_center_rounded;
      case 'Красота и уход':
        return Icons.spa_outlined;
      case 'Развлечения':
      case 'Кино и мероприятия':
        return Icons.movie_outlined;
      case 'Путешествия':
        return Icons.flight_rounded;
      case 'Подписки':
        return Icons.subscriptions_outlined;
      case 'Образование':
        return Icons.school_outlined;
      case 'Подарки':
        return Icons.card_giftcard_outlined;
      case 'Питомцы':
        return Icons.pets_outlined;
      case 'Переводы':
        return Icons.swap_horiz_rounded;
      case 'Другое':
        return Icons.more_horiz_rounded;
      default:
        return Icons.receipt_long_outlined;
    }
  }
    Widget _operationsPage() {
  final operations = <MapEntry<DateTime, Widget>>[];

  if (operationFilter != 'Доходы') {
    for (final expense in visibleExpenses) {
      operations.add(
        MapEntry(expense.date, _expenseTile(expense)),
      );
    }
  }

  if (operationFilter != 'Расходы') {
    for (final income in visibleIncomes) {
      operations.add(
        MapEntry(income.date, _incomeTile(income)),
      );
    }
  }

  operations.sort(
    (a, b) => b.key.compareTo(a.key),
  );

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _monthSelector(),
      SizedBox(height: 16),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: 'Все', label: Text('Все')),
          ButtonSegment(value: 'Расходы', label: Text('Расходы')),
          ButtonSegment(value: 'Доходы', label: Text('Доходы')),
        ],
        selected: {operationFilter},
        onSelectionChanged: (selection) {
          setState(() {
            operationFilter = selection.first;
          });
        },
      ),
      SizedBox(height: 12),
      Text(
        '${operations.length} операций за выбранный месяц',
        style: TextStyle(color: _muted, fontSize: 12),
      ),
      SizedBox(height: 18),
      if (operations.isEmpty)
        _emptyState(
          operationFilter == 'Доходы'
              ? 'За этот месяц доходов пока нет'
              : operationFilter == 'Расходы'
                  ? 'За этот месяц расходов пока нет'
                  : 'За этот месяц операций пока нет',
        )
      else
        ...operations.map((operation) => operation.value),
    ],
  );
}

  Widget _statisticsPage() {
  final mine = byOwner('Я');
  final partner = byOwner('Девушка');

  final myIncome = visibleIncomes
      .where((e) => e.owner == 'Я')
      .fold(0.0, (sum, e) => sum + e.amount);

  final partnerIncome = visibleIncomes
      .where((e) => e.owner == 'Девушка')
      .fold(0.0, (sum, e) => sum + e.amount);

  final maxExpense = total == 0 ? 1.0 : total;
  final maxIncome = incomeTotal == 0 ? 1.0 : incomeTotal;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _monthSelector(),
      SizedBox(height: 22),

      _statCard(
        'Доходы за месяц',
        money(incomeTotal),
        'Все поступления за выбранный месяц',
        Icons.trending_up,
      ),
      SizedBox(height: 12),

      _statCard(
        'Расходы за месяц',
        money(total),
        'Все расходы за выбранный месяц',
        Icons.trending_down,
      ),
      SizedBox(height: 12),

      _statCard(
        'Общий баланс',
        money(balance),
        balance >= 0
            ? 'Доходы превышают расходы'
            : 'Расходы превышают доходы',
        Icons.account_balance_wallet_outlined,
      ),

      SizedBox(height: 24),
      _sectionHeading('Доходы по участникам', '', () {}),
      _comparisonBar('Я', myIncome, maxIncome, _gold),
      SizedBox(height: 12),
      _comparisonBar('Девушка', partnerIncome, maxIncome, _green),

      SizedBox(height: 24),
      _sectionHeading('Расходы по участникам', '', () {}),
      _comparisonBar('Я', mine, maxExpense, _gold),
      SizedBox(height: 12),
      _comparisonBar('Девушка', partner, maxExpense, _green),

      SizedBox(height: 24),
      _sectionHeading('Расходы по категориям', '', () {}),
      if (visibleExpenses.isEmpty)
        _emptyState(
          'Пока недостаточно данных для статистики',
        )
      else
        ..._categoryTotals().entries.map(
          (entry) => _categoryRow(entry.key, entry.value),
        ),
    ],
  );
}

  Map<String, double> _categoryTotals() {
    final result = <String, double>{};
    for (final expense in visibleExpenses) {
      result[expense.category] =
          (result[expense.category] ?? 0) + expense.amount;
    }
    return result;
  }

  Widget _comparisonBar(
    String label, double value, double maxValue, Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: TextStyle(color: _text, fontSize: 13)),
              Spacer(),
              Text(
                money(value),
                style: TextStyle(
                  color: _text, fontSize: 13, fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: (value / maxValue).clamp(0.0, 1.0),
              minHeight: 7,
              backgroundColor: _line,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryRow(String category, double value) {
    final share = total == 0 ? 0 : value / total * 100;
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Icon(_categoryIcon(category), color: _gold, size: 18),
          SizedBox(width: 11),
          Expanded(
            child: Text(category, style: TextStyle(fontSize: 13)),
          ),
          Text(
            '${share.toStringAsFixed(0)}%',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
          SizedBox(width: 14),
          Text(
            money(value),
            style: TextStyle(
              color: _text, fontSize: 13, fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _monthSelector(),
        SizedBox(height: 22),
        _statCard(
          'Итог за месяц', money(total),
          'Отчёт по общей книге расходов',
          Icons.description_outlined,
        ),
        SizedBox(height: 18),
        Text(
          'Экспорт отчётов',
          style: TextStyle(
            color: _text, fontSize: 16, fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 12),
        _exportTile(
          Icons.table_chart_outlined, 'Таблица Excel',
          'Операции, категории и итоги месяца', 'XLSX',
        ),
        _exportTile(
          Icons.article_outlined, 'Документ Word',
          'Сводка расходов в виде документа', 'DOCX',
        ),
        _exportTile(
          Icons.picture_as_pdf_outlined, 'Документ PDF',
          'Отчёт для просмотра и печати', 'PDF',
        ),
        SizedBox(height: 10),
        Text(
          'Экспорт будет подключён на следующем этапе разработки.',
          style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
        ),
      ],
    );
  }

  Widget _exportTile(
    IconData icon, String title, String subtitle, String format,
  ) {
    return Container(
      margin: EdgeInsets.only(bottom: 9),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _gold, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: _text, fontSize: 13, fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            format,
            style: TextStyle(
              color: _gold, fontSize: 10, fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String title, String value, String subtitle, IconData icon,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Container(
            width: 43, height: 43,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _gold),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: _muted, fontSize: 11)),
                SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    color: _text, fontSize: 23, fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(subtitle, style: TextStyle(color: _muted, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(String message) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined, color: _muted, size: 30,
          ),
          SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _privacyNote() {
    return Container(
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _gold, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Это тестовый прототип. Пока данные хранятся только в памяти приложения и исчезнут после его закрытия. Синхронизация между устройствами будет добавлена отдельно.',
              style: TextStyle(color: _muted, fontSize: 11, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: _muted, fontSize: 9, letterSpacing: 1.5,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
