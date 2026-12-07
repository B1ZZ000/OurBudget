import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:uuid/uuid.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'windows_notifications.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: 'https://bvpthojpanetmstreeea.supabase.co',
    publishableKey: 'sb_publishable_19DsFEHfCO7dttxdqLb0pw_C3ugk_P0',
  );

  await WindowsNotifications.initialize();

  runApp(const OurBudgetApp());
}

Color _bg = const Color(0xFF090F1D);
Color _surface = const Color(0xFF111B2D);
Color _surface2 = const Color(0xFF17243A);
Color _gold = const Color(0xFFD8B36A);
Color _goldSoft = const Color(0xFF9D7C43);
Color _text = const Color(0xFFF3F1EC);
Color _muted = const Color(0xFF8D9AAF);
Color _line = const Color(0xFF26344A);
Color _green = const Color(0xFF79B89B);
Color _red = const Color(0xFFD98787);
Color _heroStart = const Color(0xFF1C1D21);

const List<String> _expenseCategories = [
  'Продукты',
  'Кафе и рестораны',
  'Доставка еды',
  'Такси',
  'Общественный транспорт',
  'Автомобиль',
  'Топливо',
  'Жильё',
  'Аренда',
  'Коммунальные услуги',
  'Интернет и связь',
  'Покупки',
  'Одежда и обувь',
  'Дом и быт',
  'Здоровье',
  'Аптека',
  'Спорт',
  'Красота и уход',
  'Развлечения',
  'Кино и мероприятия',
  'Путешествия',
  'Подписки',
  'Образование',
  'Подарки',
  'Питомцы',
  'Переводы',
  'Другое'
];

class OurBudgetApp extends StatefulWidget {
  const OurBudgetApp({super.key});

  @override
  State<OurBudgetApp> createState() => _OurBudgetAppState();
}

class _OurBudgetAppState extends State<OurBudgetApp>
    with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.dark;

  bool get _isDark =>
      _themeMode == ThemeMode.dark ||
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
    await prefs.setString(
        'ourbudget_theme',
        switch (mode) {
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
          color: _text,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
        titleLarge: TextStyle(
          color: _text,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: TextStyle(color: _text, fontSize: 14),
        bodySmall: TextStyle(color: _muted, fontSize: 12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _bg,
        labelStyle: TextStyle(color: _muted),
        hintStyle: TextStyle(color: _muted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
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
        title: const Text('Оформление'),
        children: [
          _themeOption(context, 'Obsidian', 'Тёмная тема', ThemeMode.dark),
          _themeOption(context, 'Ivory', 'Светлая тема', ThemeMode.light),
          _themeOption(context, 'Как на устройстве',
              'Автоматическое переключение', ThemeMode.system),
        ],
      ),
    );
    if (selected != null) await _setTheme(selected);
  }

  Widget _themeOption(
    BuildContext context,
    String title,
    String subtitle,
    ThemeMode mode,
  ) {
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, mode),
      child: Row(
        children: [
          Icon(
            _themeMode == mode
                ? Icons.radio_button_checked
                : Icons.radio_button_off,
            color: _themeMode == mode ? _gold : _muted,
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 3),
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
                      _isLogin ? 'Войдите в свой аккаунт' : 'Создайте аккаунт',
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
    String? id,
    required this.title,
    required this.category,
    required this.amount,
    required this.owner,
    this.ownerId,
    required this.date,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final String category;
  final double amount;
  final String owner;
  final String? ownerId;
  final DateTime date;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'amount': amount,
        'owner': owner,
        'ownerId': ownerId,
        'date': date.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String?,
        title: json['title'] as String,
        category: json['category'] as String,
        amount: (json['amount'] as num).toDouble(),
        owner: json['owner'] as String,
        ownerId: json['ownerId'] as String?,
        date: DateTime.parse(json['date'] as String),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

class Income {
  Income({
    String? id,
    required this.title,
    required this.amount,
    required this.owner,
    this.ownerId,
    required this.date,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String title;
  final double amount;
  final String owner;
  final String? ownerId;
  final DateTime date;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'owner': owner,
        'ownerId': ownerId,
        'date': date.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Income.fromJson(Map<String, dynamic> json) => Income(
        id: json['id'] as String?,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        owner: json['owner'] as String,
        ownerId: json['ownerId'] as String?,
        date: DateTime.parse(json['date'] as String),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
      );
}

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.onThemePressed,
    required this.householdId,
  });

  final VoidCallback onThemePressed;
  final String householdId;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  bool _isLoadingOperations = false;
  bool _reloadOperationsRequested = false;
  final ScrollController _pageScrollController = ScrollController();
  RealtimeChannel? _operationsChannel;
  RealtimeChannel? _operationNotificationsChannel;
  RealtimeChannel? _monthlyBudgetChannel;
  StreamSubscription<String>? _tokenRefreshSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  List<Map<String, dynamic>> householdProfiles = [];

  // Состояние месячного планирования.
  String? _monthlyBudgetId;
  double _plannedMonthlyBudget = 0;
  Map<String, double> _plannedCategoryBudgets = {};
  bool _isLoadingMonthlyBudget = false;
  bool _isRefreshingMonthlyBudget = false;
  bool _monthlyBudgetRefreshPending = false;
  String _reportOwnerFilter = 'Все';

  Future<void> _loadHouseholdProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'ourbudget_profiles_${widget.householdId}';

    // Сначала загружаем сохранённые профили.
    final savedProfiles = prefs.getString(cacheKey);

    if (savedProfiles != null) {
      try {
        final profiles = List<Map<String, dynamic>>.from(
          jsonDecode(savedProfiles),
        );

        if (!mounted) return;

        setState(() {
          householdProfiles = profiles;
        });
      } catch (error) {
        debugPrint('Ошибка чтения локальных профилей: $error');
      }
    }

    // Затем пробуем получить свежие профили из Supabase.
    try {
      final response = await Supabase.instance.client.rpc(
        'get_household_profiles',
        params: {
          '_household_id': widget.householdId,
        },
      );

      final profiles = List<Map<String, dynamic>>.from(response);

      await prefs.setString(cacheKey, jsonEncode(profiles));

      if (!mounted) return;

      setState(() {
        householdProfiles = profiles;
      });
    } catch (error) {
      debugPrint('Ошибка загрузки профилей: $error');
    }
  }

  Future<void> _loadMonthlyBudget({bool showLoading = true}) async {
    if (_isRefreshingMonthlyBudget) {
      _monthlyBudgetRefreshPending = true;
      return;
    }

    _isRefreshingMonthlyBudget = true;

    final selectedMonth = month;
    final monthDate = DateTime(
      selectedMonth.year,
      selectedMonth.month,
    ).toIso8601String().substring(0, 10);

    if (showLoading && mounted) {
      setState(() {
        _isLoadingMonthlyBudget = true;
      });
    }

    try {
      final budget = await Supabase.instance.client
          .from('monthly_budgets')
          .select('id, amount')
          .eq('household_id', widget.householdId)
          .eq('month', monthDate)
          .maybeSingle();

      if (!mounted ||
          month.year != selectedMonth.year ||
          month.month != selectedMonth.month) {
        return;
      }

      if (budget == null) {
        setState(() {
          _monthlyBudgetId = null;
          _plannedMonthlyBudget = 0;
          _plannedCategoryBudgets = {};
        });
        return;
      }

      final categoryRows = await Supabase.instance.client
          .from('monthly_budget_categories')
          .select('category, amount')
          .eq('budget_id', budget['id'])
          .eq('household_id', widget.householdId);

      if (!mounted ||
          month.year != selectedMonth.year ||
          month.month != selectedMonth.month) {
        return;
      }

      final categoryBudgets = <String, double>{};

      for (final row in categoryRows) {
        categoryBudgets[row['category'] as String] =
            (row['amount'] as num).toDouble();
      }

      setState(() {
        _monthlyBudgetId = budget['id'] as String;
        _plannedMonthlyBudget = (budget['amount'] as num).toDouble();
        _plannedCategoryBudgets = categoryBudgets;
      });
    } catch (error) {
      debugPrint('Ошибка загрузки месячного бюджета: $error');
    } finally {
      if (showLoading &&
          mounted &&
          month.year == selectedMonth.year &&
          month.month == selectedMonth.month) {
        setState(() {
          _isLoadingMonthlyBudget = false;
        });
      }

      _isRefreshingMonthlyBudget = false;

      if (_monthlyBudgetRefreshPending && mounted) {
        _monthlyBudgetRefreshPending = false;
        _loadMonthlyBudget(showLoading: false);
      }
    }
  }

  Future<void> _registerDeviceForPushNotifications() async {
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;

      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus != AuthorizationStatus.authorized &&
          settings.authorizationStatus != AuthorizationStatus.provisional) {
        debugPrint('Разрешение на уведомления не получено');
        return;
      }

      _tokenRefreshSubscription = messaging.onRegistered.listen(
        _saveInstallationId,
        onError: (Object error) {
          debugPrint('Ошибка получения Firebase Installation ID: $error');
        },
      );

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final apnsToken = await messaging.getAPNSToken();

        if (apnsToken == null) {
          debugPrint('APNs-токен пока недоступен');
          return;
        }
      }

      await messaging.register();
    } catch (error) {
      debugPrint('Ошибка регистрации уведомлений: $error');
    }
  }

  Future<void> _saveInstallationId(String installationId) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) return;

      await Supabase.instance.client.from('device_tokens').upsert({
        'user_id': user.id,
        'household_id': widget.householdId,
        'firebase_installation_id': installationId,
        'platform':
            defaultTargetPlatform == TargetPlatform.android ? 'android' : 'ios',
        'updated_at': DateTime.now().toUtc().toIso8601String(),
        'last_seen_at': DateTime.now().toUtc().toIso8601String(),
      }, onConflict: 'firebase_installation_id');
    } catch (error) {
      debugPrint('Ошибка сохранения идентификатора устройства: $error');
    }
  }

  Future<void> _handleNotificationTap(RemoteMessage message) async {
    final data = message.data;

    final operationId = data['operation_id'];
    final operationType = data['operation_type'];
    final action = data['action'];

    if (operationId == null ||
        (operationType != 'expense' && operationType != 'income')) {
      debugPrint('В уведомлении отсутствуют корректные данные операции');
      return;
    }

    await _loadOperations();

    while (_isLoadingOperations) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }

    if (!mounted) return;

    DateTime? operationDate;

    if (operationType == 'expense') {
      for (final expense in expenses) {
        if (expense.id == operationId) {
          operationDate = expense.date;
          break;
        }
      }
    } else {
      for (final income in incomes) {
        if (income.id == operationId) {
          operationDate = income.date;
          break;
        }
      }
    }

    setState(() {
      tab = 1;
      operationFilter = operationType == 'expense' ? 'Расходы' : 'Доходы';

      if (operationDate != null) {
        month = DateTime(operationDate.year, operationDate.month);
        _highlightedOperationId = operationId;
        _highlightedOperationType = operationType;
        _highlightedOperationKey = GlobalKey();
      } else {
        _highlightedOperationId = null;
        _highlightedOperationType = null;
      }
    });

    if (operationDate != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        final targetContext = _highlightedOperationKey?.currentContext;

        if (targetContext != null) {
          Scrollable.ensureVisible(
            targetContext,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeInOut,
            alignment: 0.25,
          );
        }
      });
    }

    if (operationDate == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            action == 'deleted'
                ? 'Эта операция уже удалена'
                : 'Не удалось найти эту операцию',
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      (results) {
        if (results.any((result) => result != ConnectivityResult.none)) {
          debugPrint('СЕТЬ ВОССТАНОВЛЕНА — ЗАПУСК СИНХРОНИЗАЦИИ');
          _loadOperations();
        }
      },
      onError: (error) {
        debugPrint('Ошибка отслеживания сети: $error');
      },
    );

    _registerDeviceForPushNotifications();

    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        _handleNotificationTap(message);
      }
    });

    _operationsChannel = Supabase.instance.client
        .channel('operations-household-${widget.householdId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'operations',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'household_id',
            value: widget.householdId,
          ),
          callback: (payload) {
            _loadOperations();
          },
        )
        .subscribe();

    _monthlyBudgetChannel = Supabase.instance.client
        .channel('monthly-budget-household-${widget.householdId}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'monthly_budgets',
          callback: (payload) {
            _loadMonthlyBudget(showLoading: false);
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'monthly_budget_categories',
          callback: (payload) {
            _loadMonthlyBudget(showLoading: false);
          },
        )
        .subscribe();

    if (defaultTargetPlatform == TargetPlatform.windows) {
      _operationNotificationsChannel = Supabase.instance.client
          .channel('operation-notifications-${widget.householdId}')
          .onPostgresChanges(
            event: PostgresChangeEvent.insert,
            schema: 'public',
            table: 'operation_notification_events',
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'household_id',
              value: widget.householdId,
            ),
            callback: (payload) {
              debugPrint(
                'Realtime: получено событие operation_notification_events: '
                '${payload.newRecord}',
              );

              final event = payload.newRecord;
              final actorId = event['actor_id']?.toString();

              if (actorId == null ||
                  actorId == Supabase.instance.client.auth.currentUser?.id) {
                return;
              }

              final action = event['action']?.toString() ?? '';
              final type = event['operation_type']?.toString() ?? '';
              final title = event['title']?.toString() ?? 'Операция';
              final amount = event['amount']?.toString() ?? '0';

              final actionLabels = {
                'created': 'добавил',
                'updated': 'изменил',
                'deleted': 'удалил',
              };

              final typeLabels = {
                'expense': 'расход',
                'income': 'доход',
              };

              final actionLabel = actionLabels[action] ?? 'изменил';
              final typeLabel = typeLabels[type] ?? 'операцию';

              WindowsNotifications.show(
                id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
                title: 'Изменение бюджета: $typeLabel',
                body: '$actionLabel $typeLabel: $title — $amount ₽',
              );
            },
          )
          .subscribe((status, error) {
        debugPrint('Realtime уведомлений: $status');

        if (error != null) {
          debugPrint('Ошибка Realtime уведомлений: $error');
        }
      });
    }

    _loadHouseholdProfiles().then((_) {
      _loadOperations();
      _loadMonthlyBudget();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      debugPrint('ПРИЛОЖЕНИЕ ВОЗВРАЩЕНО НА ЭКРАН — ОБНОВЛЯЕМ ОПЕРАЦИИ');
      _loadOperations();
    }
  }

  Map<String, dynamic> _operationToRow({
    required String id,
    required String type,
    required String title,
    required String? category,
    required double amount,
    required String owner,
    String? ownerId,
    required DateTime date,
    required DateTime updatedAt,
  }) {
    return {
      'id': id,
      'household_id': widget.householdId,
      'created_by': Supabase.instance.client.auth.currentUser!.id,
      'type': type,
      'title': title,
      'category': category,
      'amount': amount,
      'owner': owner,
      if (ownerId != null) 'owner_id': ownerId,
      'operation_date': date.toIso8601String().split('T').first,
      'updated_at': updatedAt.toUtc().toIso8601String(),
    };
  }

  Future<void> _upsertOperation(Map<String, dynamic> row) async {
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
      },
    );
  }

  String get _deletedOperationsKey =>
      'ourbudget_deleted_operations_${widget.householdId}';

  Future<Map<String, String>> _loadDeletedOperations(
      SharedPreferences prefs) async {
    final saved = prefs.getString(_deletedOperationsKey);

    if (saved == null) return {};

    try {
      return Map<String, String>.from(jsonDecode(saved) as Map);
    } catch (error) {
      debugPrint('Ошибка чтения удалённых операций: $error');
      return {};
    }
  }

  Future<void> _saveDeletedOperations(
      Map<String, String> deletedOperations) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _deletedOperationsKey,
      jsonEncode(deletedOperations),
    );
  }

  Future<Set<String>> _loadPendingOperations(SharedPreferences prefs) async {
    final saved = prefs.getString(
      'ourbudget_pending_operations_${widget.householdId}',
    );

    if (saved == null) return {};

    try {
      return Set<String>.from(jsonDecode(saved) as List);
    } catch (error) {
      debugPrint('Ошибка чтения очереди операций: $error');
      return {};
    }
  }

  Future<void> _savePendingOperations(Set<String> pendingOperations) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'ourbudget_pending_operations_${widget.householdId}',
      jsonEncode(pendingOperations.toList()),
    );
  }

  Future<void> _syncPendingOperations(
    SharedPreferences prefs,
    List<Expense> loadedExpenses,
    List<Income> loadedIncomes,
    Map<String, String> deletedOperations,
  ) async {
    final pendingOperations = await _loadPendingOperations(prefs);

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

          await _upsertOperation(_operationToRow(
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

          await _upsertOperation(_operationToRow(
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

    await _savePendingOperations(pendingOperations);
  }

  Future<bool> _deleteOperation(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final deletedOperations = await _loadDeletedOperations(prefs);

    final deletedAt = DateTime.now().toUtc().toIso8601String();

    deletedOperations[id] = deletedAt;

    await _saveDeletedOperations(deletedOperations);

    try {
      await Supabase.instance.client
          .from('operations')
          .update({'deleted_at': deletedAt})
          .eq('id', id)
          .eq('household_id', widget.householdId);
    } catch (error) {
      debugPrint('Удаление сохранено локально, синхронизация позже: $error');
    }

    return true;
  }

  Future<void> _loadOperations() async {
    if (_isLoadingOperations) {
      _reloadOperationsRequested = true;
      return;
    }

    _isLoadingOperations = true;

    try {
      final prefs = await SharedPreferences.getInstance();

      List<Expense> loadedExpenses = [];
      List<Income> loadedIncomes = [];

      final savedExpenses =
          prefs.getString('ourbudget_expenses_${widget.householdId}');
      final savedIncomes =
          prefs.getString('ourbudget_incomes_${widget.householdId}');

      try {
        if (savedExpenses != null) {
          loadedExpenses = (jsonDecode(savedExpenses) as List)
              .map((item) => Expense.fromJson(item as Map<String, dynamic>))
              .toList();
        }

        if (savedIncomes != null) {
          loadedIncomes = (jsonDecode(savedIncomes) as List)
              .map((item) => Income.fromJson(item as Map<String, dynamic>))
              .toList();
        }
      } catch (error) {
        debugPrint('Ошибка чтения локальных операций: $error');
      }

      // Обновляем имена владельцев в локальном кэше по ownerId.
      loadedExpenses = loadedExpenses.map((expense) {
        final actualName = participantName(
          expense.ownerId,
          expense.owner,
        );

        return Expense(
          id: expense.id,
          title: expense.title,
          category: expense.category,
          amount: expense.amount,
          owner: actualName,
          ownerId: expense.ownerId,
          date: expense.date,
          updatedAt: expense.updatedAt,
        );
      }).toList();

      loadedIncomes = loadedIncomes.map((income) {
        final actualName = participantName(
          income.ownerId,
          income.owner,
        );

        return Income(
          id: income.id,
          title: income.title,
          amount: income.amount,
          owner: actualName,
          ownerId: income.ownerId,
          date: income.date,
          updatedAt: income.updatedAt,
        );
      }).toList();

      // Сразу показываем локальные операции, не ожидая Supabase.
      if (!mounted) return;

      setState(() {
        expenses
          ..clear()
          ..addAll(loadedExpenses);

        incomes
          ..clear()
          ..addAll(loadedIncomes);
      });

      try {
        final deletedOperations = await _loadDeletedOperations(prefs);

        await _syncPendingOperations(
          prefs,
          loadedExpenses,
          loadedIncomes,
          deletedOperations,
        );

        final response = await Supabase.instance.client
            .from('operations')
            .select()
            .eq('household_id', widget.householdId);

        final rows = List<Map<String, dynamic>>.from(response);

        for (final entry in deletedOperations.entries) {
          try {
            final matchingRows = rows.where(
              (row) => row['id'] == entry.key,
            );

            if (matchingRows.isEmpty) {
              continue;
            }

            final serverDeletedAt = matchingRows.first['deleted_at'];

            if (serverDeletedAt != null) {
              continue;
            }

            await Supabase.instance.client
                .from('operations')
                .update({'deleted_at': entry.value})
                .eq('id', entry.key)
                .eq('household_id', widget.householdId);
          } catch (error) {
            debugPrint('Ошибка повторной синхронизации удаления: $error');
          }
        }

        final mergedExpenses = <String, Expense>{};
        final mergedIncomes = <String, Income>{};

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
          }
        }

        final pendingOperations = await _loadPendingOperations(prefs);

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

        await _saveDeletedOperations(deletedOperations);

        loadedExpenses = mergedExpenses.values.toList();
        loadedIncomes = mergedIncomes.values.toList();
      } catch (error) {
        debugPrint('Ошибка синхронизации с Supabase: $error');
      }

      await prefs.setString(
        'ourbudget_expenses_${widget.householdId}',
        jsonEncode(loadedExpenses.map((e) => e.toJson()).toList()),
      );

      await prefs.setString(
        'ourbudget_incomes_${widget.householdId}',
        jsonEncode(loadedIncomes.map((e) => e.toJson()).toList()),
      );

      if (!mounted) return;

      setState(() {
        expenses
          ..clear()
          ..addAll(loadedExpenses);

        incomes
          ..clear()
          ..addAll(loadedIncomes);
      });
    } finally {
      _isLoadingOperations = false;

      if (_reloadOperationsRequested && mounted) {
        _reloadOperationsRequested = false;
        _loadOperations();
      }
    }
  }

  Future<void> _saveExpenses({Expense? changedExpense}) async {
    final prefs = await SharedPreferences.getInstance();
    final deletedOperations = await _loadDeletedOperations(prefs);

    await prefs.setString(
      'ourbudget_expenses_${widget.householdId}',
      jsonEncode(expenses.map((expense) => expense.toJson()).toList()),
    );

    if (changedExpense == null ||
        deletedOperations.containsKey(changedExpense.id)) {
      return;
    }

    final pendingOperations = await _loadPendingOperations(prefs);
    pendingOperations.add(changedExpense.id);
    await _savePendingOperations(pendingOperations);

    try {
      await _upsertOperation(_operationToRow(
        id: changedExpense.id,
        type: 'expense',
        title: changedExpense.title,
        category: changedExpense.category,
        amount: changedExpense.amount,
        owner: changedExpense.owner,
        ownerId: changedExpense.ownerId,
        date: changedExpense.date,
        updatedAt: changedExpense.updatedAt,
      ));

      pendingOperations.remove(changedExpense.id);
      await _savePendingOperations(pendingOperations);

      await _loadOperations();
    } catch (error) {
      debugPrint('Ошибка отправки расхода в Supabase: $error');
    }
  }

  Future<void> _saveIncomes({Income? changedIncome}) async {
    final prefs = await SharedPreferences.getInstance();
    final deletedOperations = await _loadDeletedOperations(prefs);

    await prefs.setString(
      'ourbudget_incomes_${widget.householdId}',
      jsonEncode(incomes.map((income) => income.toJson()).toList()),
    );

    if (changedIncome == null ||
        deletedOperations.containsKey(changedIncome.id)) {
      return;
    }

    final pendingOperations = await _loadPendingOperations(prefs);
    pendingOperations.add(changedIncome.id);
    await _savePendingOperations(pendingOperations);

    try {
      await _upsertOperation(_operationToRow(
        id: changedIncome.id,
        type: 'income',
        title: changedIncome.title,
        category: null,
        amount: changedIncome.amount,
        owner: changedIncome.owner,
        ownerId: changedIncome.ownerId,
        date: changedIncome.date,
        updatedAt: changedIncome.updatedAt,
      ));

      pendingOperations.remove(changedIncome.id);
      await _savePendingOperations(pendingOperations);

      await _loadOperations();
    } catch (error) {
      debugPrint('Ошибка отправки дохода в Supabase: $error');
    }
  }

  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  int tab = 0;
  String operationFilter = 'Все';

  String? _highlightedOperationId;
  String? _highlightedOperationType;
  GlobalKey? _highlightedOperationKey;

  final List<Expense> expenses = [];
  final List<Income> incomes = [];

  static final _monthNames = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];

  String get monthLabel => '${_monthNames[month.month - 1]} ${month.year}';

  List<Expense> get visibleExpenses {
    final result = expenses
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  List<Income> get visibleIncomes {
    final result = incomes
        .where((e) => e.date.year == month.year && e.date.month == month.month)
        .toList();
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  double get total => visibleExpenses.fold(0, (sum, e) => sum + e.amount);

  double get incomeTotal => visibleIncomes.fold(0, (sum, e) => sum + e.amount);

  double get balance => incomeTotal - total;

  double byOwner(String? ownerId) => visibleExpenses
      .where((e) => e.ownerId == ownerId)
      .fold(0, (sum, e) => sum + e.amount);

  double incomeByOwner(String? ownerId) => visibleIncomes
      .where((e) => e.ownerId == ownerId)
      .fold(0, (sum, e) => sum + e.amount);

  String money(num value) {
    final parts = value.toStringAsFixed(2).split('.');
    final whole = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]} ',
    );

    return '$whole,${parts[1]} ₽';
  }

  String dateLabel(DateTime date) => '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.${date.year}';

  void changeMonth(int delta) {
    setState(() {
      month = DateTime(month.year, month.month + delta);
      _monthlyBudgetId = null;
      _plannedMonthlyBudget = 0;
      _plannedCategoryBudgets = {};
    });

    _loadMonthlyBudget();
  }

  Future<void> addExpense({Expense? editingExpense}) async {
    final titleController =
        TextEditingController(text: editingExpense?.title ?? '');
    final amountController =
        TextEditingController(text: editingExpense?.amount.toString() ?? '');
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    String? ownerId = editingExpense?.ownerId ??
        (editingExpense == null ? currentUserId : null);

    final selectedProfiles = householdProfiles
        .where((profile) => profile['user_id'] == ownerId)
        .toList();

    String owner = selectedProfiles.isNotEmpty
        ? selectedProfiles.first['display_name'] as String
        : editingExpense?.owner ?? 'Участник';
    String category = editingExpense?.category ?? 'Другое';
    DateTime date = editingExpense?.date ?? DateTime.now();

    const categories = _expenseCategories;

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
            (editingExpense == null
                ? 'Новый расход'
                : 'Редактирование расхода'),
            style: const TextStyle(fontWeight: FontWeight.w700),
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
                    decoration: const InputDecoration(
                      labelText: 'На что потратили',
                      prefixIcon: Icon(Icons.edit_outlined),
                    ),
                  ),
                  const SizedBox(height: 13),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Сумма',
                      suffixText: '₽',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                  ),
                  const SizedBox(height: 13),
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
                  const SizedBox(height: 9),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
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
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? _gold.withValues(alpha: 0.13)
                                : _surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: selected ? _gold : _line),
                          ),
                          child: Row(
                            children: [
                              Icon(_categoryIcon(item),
                                  color: selected ? _gold : _muted, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  item,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      color: _text,
                                      fontSize: 12,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Кто оплатил',
                        style: TextStyle(
                            color: _muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: householdProfiles.map((profile) {
                      final profileId = profile['user_id'] as String;
                      final profileName = profile['display_name'] as String;

                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _payerOption(
                            label: profileName,
                            icon: Icons.person_outline_rounded,
                            selected: ownerId == profileId,
                            onTap: () => refreshDialog(() {
                              ownerId = profileId;
                              owner = profileName;
                            }),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(height: 8),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.calendar_today_outlined,
                      color: _gold,
                    ),
                    title: const Text('Дата покупки'),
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
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _bg,
              ),
              onPressed: () {
                final value = double.tryParse(
                  amountController.text
                      .trim()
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
                  Expense(
                    id: editingExpense?.id,
                    title: titleController.text.trim(),
                    category: category,
                    amount: value,
                    owner: owner,
                    ownerId: ownerId,
                    date: date,
                    updatedAt: DateTime.now(),
                  ),
                );
              },
              child: Text(
                  editingExpense == null ? 'Добавить' : 'Сохранить изменения'),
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

      await _saveExpenses(changedExpense: result);
    }
  }

  Future<void> addIncome({Income? editingIncome}) async {
    final titleController = TextEditingController(
      text: editingIncome?.title ?? '',
    );
    final amountController = TextEditingController(
      text: editingIncome?.amount.toString() ?? '',
    );

    final currentUserId = Supabase.instance.client.auth.currentUser?.id;
    String? ownerId = editingIncome?.ownerId ??
        (editingIncome == null ? currentUserId : null);

    final selectedProfiles = householdProfiles
        .where((profile) => profile['user_id'] == ownerId)
        .toList();

    String owner = selectedProfiles.isNotEmpty
        ? selectedProfiles.first['display_name'] as String
        : editingIncome?.owner ?? 'Участник';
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
            editingIncome == null ? 'Новый доход' : 'Редактирование дохода',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 420,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Источник дохода',
                    prefixIcon: Icon(Icons.edit_outlined),
                  ),
                ),
                const SizedBox(height: 13),
                TextField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Сумма',
                    suffixText: '₽',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 8),
                Row(
                  children: householdProfiles.map((profile) {
                    final profileId = profile['user_id'] as String;
                    final profileName = profile['display_name'] as String;

                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _payerOption(
                          label: profileName,
                          icon: Icons.person_outline_rounded,
                          selected: ownerId == profileId,
                          onTap: () => refreshDialog(() {
                            ownerId = profileId;
                            owner = profileName;
                          }),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.calendar_today_outlined,
                    color: _gold,
                  ),
                  title: const Text('Дата получения'),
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
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _gold,
                foregroundColor: _bg,
              ),
              onPressed: () {
                final value = double.tryParse(
                  amountController.text
                      .trim()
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
                    id: editingIncome?.id,
                    title: titleController.text.trim(),
                    amount: value,
                    owner: owner,
                    ownerId: ownerId,
                    date: date,
                    updatedAt: DateTime.now(),
                  ),
                );
              },
              child: Text(
                editingIncome == null ? 'Добавить' : 'Сохранить изменения',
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
        final index =
            editingIncome == null ? -1 : incomes.indexOf(editingIncome);

        if (index >= 0) {
          incomes[index] = result;
        } else {
          incomes.insert(0, result);
        }
      });

      await _saveIncomes(changedIncome: result);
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
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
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
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(22),
                            ),
                          ),
                          builder: (context) => SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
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
                      icon: const Icon(Icons.add_rounded),
                      label: const Text(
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
      padding: const EdgeInsets.fromLTRB(18, 24, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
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
                  color: _bg,
                  size: 21,
                ),
              ),
              const SizedBox(width: 11),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OurBudget',
                    style: TextStyle(
                      color: _text,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
                  ),
                  Text(
                    'ОБЩИЙ БЮДЖЕТ',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 9,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 42),
          const _SectionLabel('МЕНЮ'),
          const SizedBox(height: 12),
          _navItem(0, Icons.grid_view_rounded, 'Главная'),
          _navItem(1, Icons.receipt_long_rounded, 'Операции'),
          _navItem(2, Icons.account_balance_wallet_outlined, 'Планирование'),
          _navItem(3, Icons.insert_chart_outlined_rounded, 'Статистика'),
          _navItem(4, Icons.description_outlined, 'Отчёты'),
          _navItem(5, Icons.settings_outlined, 'Настройки'),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _bg,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: _line),
            ),
            child: Row(
              children: [
                Icon(Icons.lock_outline, color: _gold, size: 18),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'Ваш общий бюджет\nв одном месте',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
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
      padding: const EdgeInsets.only(bottom: 5),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          decoration: BoxDecoration(
            color:
                selected ? _gold.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  selected ? _gold.withValues(alpha: 0.22) : Colors.transparent,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: selected ? _gold : _muted),
              const SizedBox(width: 12),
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
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: _gold,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'OurBudget',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ] else ...[
            Text(
              [
                'Обзор бюджета',
                'История операций',
                'Планирование',
                'Статистика',
                'Отчёты',
                'Настройки'
              ][tab],
              style: TextStyle(
                color: _text,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const Spacer(),
          if (desktop) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _line),
              ),
              child: Row(
                children: [
                  Icon(Icons.people_alt_outlined, color: _gold, size: 16),
                  const SizedBox(width: 7),
                  Text(
                    'Общий бюджет',
                    style: TextStyle(color: _muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            IconButton(
              tooltip: 'Пригласить участника',
              onPressed: _createInvite,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(
                minWidth: 38,
                minHeight: 38,
              ),
              icon: Icon(
                Icons.person_add_alt_1_rounded,
                color: _gold,
                size: 20,
              ),
            ),
          ],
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
              const PopupMenuItem<String>(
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
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_outlined),
          selectedIcon: Icon(Icons.grid_view),
          label: 'Главная',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Операции',
        ),
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          label: 'Планирование',
        ),
        NavigationDestination(
          icon: Icon(Icons.insert_chart_outlined),
          label: 'Статистика',
        ),
        NavigationDestination(
          icon: Icon(Icons.description_outlined),
          label: 'Отчёты',
        ),
        NavigationDestination(
          icon: Icon(Icons.settings_outlined),
          label: 'Настройки',
        ),
      ],
    );
  }

  Widget _pageContent(bool desktop) {
    final horizontal = desktop ? 34.0 : 18.0;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: ListView(
          controller: _pageScrollController,
          padding: EdgeInsets.fromLTRB(horizontal, 25, horizontal, 110),
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 150),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.015, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(tab),
                child: tab == 0
                    ? _dashboard(desktop)
                    : tab == 1
                        ? _operationsPage()
                        : tab == 2
                            ? _planningPage()
                            : tab == 3
                                ? _statisticsPage()
                                : tab == 4
                                    ? _reportsPage()
                                    : _settingsPage(),
              ),
            ),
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
        const SizedBox(height: 22),
        _heroCard(),
        const SizedBox(height: 22),
        _sectionHeading('Последние операции', 'Все операции', () {
          setState(() => tab = 1);
        }),
        const SizedBox(height: 12),
        if (visibleExpenses.isEmpty)
          _emptyState('За этот месяц расходов пока нет')
        else
          ...visibleExpenses.take(5).map(_expenseTile),
        const SizedBox(height: 18),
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
            color: _text,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.7,
          ),
        ),
        const Spacer(),
        _monthButton(Icons.chevron_left_rounded, () => changeMonth(-1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            monthLabel,
            style: TextStyle(
              color: _text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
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
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _line),
        ),
        child: Icon(icon, size: 20, color: _muted),
      ),
    );
  }

  Widget _heroCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [_heroStart, _surface2, _surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _gold.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: _gold,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'ОБЩИЕ РАСХОДЫ ЗА МЕСЯЦ',
                style: TextStyle(
                  color: _muted,
                  fontSize: 10,
                  letterSpacing: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            money(total),
            style: TextStyle(
              color: _text,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Все расходы вашей общей книги',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const SizedBox(height: 23),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.08)),
          const SizedBox(height: 17),
          LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < 430;
              final firstProfile =
                  householdProfiles.isNotEmpty ? householdProfiles[0] : null;
              final secondProfile =
                  householdProfiles.length > 1 ? householdProfiles[1] : null;
              return Row(
                children: [
                  Expanded(
                    child: _personSummary(
                      firstProfile?['display_name'] as String? ?? 'Участник 1',
                      firstProfile == null
                          ? 0
                          : byOwner(firstProfile['user_id'] as String?),
                      Icons.person_outline_rounded,
                    ),
                  ),
                  Container(
                    width: 1,
                    height: 42,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: compact ? 13 : 24),
                      child: _personSummary(
                        secondProfile?['display_name'] as String? ??
                            'Участник 2',
                        secondProfile == null
                            ? 0
                            : byOwner(secondProfile['user_id'] as String?),
                        Icons.person_outline_rounded,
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
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(color: _muted, fontSize: 11)),
              const SizedBox(height: 4),
              Text(
                money(value),
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: _text,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionHeading(
    String title,
    String action,
    VoidCallback onPressed,
  ) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            color: _text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(foregroundColor: _gold),
          child: Text(action, style: const TextStyle(fontSize: 12)),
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
        title: const Text('Удалить расход?'),
        content: const Text('Вы действительно хотите удалить эту запись?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить')),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      final deleted = await _deleteOperation(expense.id);

      if (!deleted || !mounted) return;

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
        title: const Text('Удалить доход?'),
        content: const Text('Вы действительно хотите удалить эту запись?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final deleted = await _deleteOperation(income.id);

      if (!deleted || !mounted) return;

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
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? _gold.withValues(alpha: 0.13) : _surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: selected ? _gold : _line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? _gold : _muted, size: 19),
            const SizedBox(width: 8),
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

  String participantName(String? id, String fallback) {
    if (id == null) return fallback;

    for (final profile in householdProfiles) {
      if (profile['user_id'] == id) {
        return profile['display_name'] as String;
      }
    }

    return fallback;
  }

  Widget _expenseTile(Expense expense) {
    final icon = _categoryIcon(expense.category);
    final isHighlighted = _highlightedOperationId == expense.id &&
        _highlightedOperationType == 'expense';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      key: isHighlighted ? _highlightedOperationKey : null,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: isHighlighted ? _gold.withValues(alpha: 0.10) : _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isHighlighted ? _gold : _line.withValues(alpha: 0.75),
          width: isHighlighted ? 1.8 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _gold, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _text,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${expense.category}  ·  ${participantName(expense.ownerId, expense.owner)}  ·  ${dateLabel(expense.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text('−${money(expense.amount)}',
              style: TextStyle(
                  color: _text, fontSize: 13, fontWeight: FontWeight.w700)),
          PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: _muted, size: 19),
              color: _surface2,
              onSelected: (value) {
                if (value == 'edit') editExpense(expense);
                if (value == 'delete') deleteExpense(expense);
              },
              itemBuilder: (context) => [
                    PopupMenuItem(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit_outlined, color: _gold, size: 18),
                          const SizedBox(width: 10),
                          Text('Редактировать', style: TextStyle(color: _text))
                        ])),
                    PopupMenuItem(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete_outline, color: _red, size: 18),
                          const SizedBox(width: 10),
                          Text('Удалить', style: TextStyle(color: _red))
                        ]))
                  ]),
        ],
      ),
    );
  }

  Widget _incomeTile(Income income) {
    final isHighlighted = _highlightedOperationId == income.id &&
        _highlightedOperationType == 'income';

    return Container(
      key: isHighlighted ? _highlightedOperationKey : null,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: isHighlighted ? _gold.withValues(alpha: 0.10) : _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isHighlighted ? _gold : _line.withValues(alpha: 0.75),
          width: isHighlighted ? 1.8 : 1,
        ),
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
          const SizedBox(width: 12),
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
                const SizedBox(height: 4),
                Text(
                  'Доход  ·  ${participantName(income.ownerId, income.owner)}  ·  ${dateLabel(income.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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
                    const SizedBox(width: 10),
                    Text('Редактировать', style: TextStyle(color: _text)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: _red, size: 18),
                    const SizedBox(width: 10),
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
        const SizedBox(height: 16),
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
        const SizedBox(height: 12),
        Text(
          '${operations.length} операций за выбранный месяц',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
        const SizedBox(height: 18),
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

  Future<void> _editMonthlyBudget() async {
    final controller = TextEditingController(
      text: _plannedMonthlyBudget > 0
          ? _plannedMonthlyBudget.toStringAsFixed(2)
          : '',
    );

    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _surface2,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: _line),
        ),
        title: const Text(
          'Бюджет на месяц',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: SizedBox(
          width: 360,
          child: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Сумма бюджета',
              suffixText: '₽',
              prefixIcon: Icon(Icons.account_balance_wallet_outlined),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              final normalized = controller.text
                  .trim()
                  .replaceAll(' ', '')
                  .replaceAll(',', '.');
              final amount = double.tryParse(normalized);

              if (amount == null || !amount.isFinite || amount < 0) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Введите корректную сумму'),
                  ),
                );
                return;
              }

              Navigator.pop(dialogContext, amount);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );

    controller.dispose();

    if (result == null || !mounted) return;

    try {
      final monthDate =
          DateTime(month.year, month.month).toIso8601String().substring(0, 10);

      final savedBudget = await Supabase.instance.client
          .from('monthly_budgets')
          .upsert(
            {
              'household_id': widget.householdId,
              'month': monthDate,
              'amount': result,
            },
            onConflict: 'household_id,month',
          )
          .select('id, amount')
          .single();

      if (!mounted) return;

      setState(() {
        _monthlyBudgetId = savedBudget['id'] as String;
        _plannedMonthlyBudget = (savedBudget['amount'] as num).toDouble();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Месячный бюджет сохранён')),
      );
    } catch (error) {
      debugPrint('Ошибка сохранения месячного бюджета: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить бюджет')),
      );
    }
  }

  Future<void> _editCategoryBudget({String? editingCategory}) async {
    if (_monthlyBudgetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сначала установите общий бюджет на месяц'),
        ),
      );
      return;
    }

    final controller = TextEditingController(
      text: editingCategory != null
          ? (_plannedCategoryBudgets[editingCategory] ?? 0).toStringAsFixed(2)
          : '',
    );

    String selectedCategory = editingCategory ?? _expenseCategories.first;

    final result = await showDialog<Map<String, dynamic>>(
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
            editingCategory == null ? 'Новый лимит' : 'Лимит категории',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Категория',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: _expenseCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: editingCategory != null
                      ? null
                      : (value) {
                          if (value != null) {
                            refreshDialog(() {
                              selectedCategory = value;
                            });
                          }
                        },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: controller,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Лимит на месяц',
                    suffixText: '₽',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (editingCategory != null)
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(dialogContext, {
                    'category': selectedCategory,
                    'delete': true,
                  });
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  'Удалить лимит',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                final normalized = controller.text
                    .trim()
                    .replaceAll(' ', '')
                    .replaceAll(',', '.');
                final amount = double.tryParse(normalized);

                if (amount == null || !amount.isFinite || amount <= 0) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Введите сумму больше нуля'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext, {
                  'category': selectedCategory,
                  'amount': amount,
                });
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );

    controller.dispose();

    if (result == null || !mounted) return;

    if (result['delete'] == true) {
      try {
        await Supabase.instance.client
            .from('monthly_budget_categories')
            .delete()
            .eq('budget_id', _monthlyBudgetId!)
            .eq('category', result['category']);

        if (!mounted) return;

        setState(() {
          _plannedCategoryBudgets.remove(
            result['category'] as String,
          );
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Лимит удалён')),
        );
      } catch (error) {
        debugPrint('Ошибка удаления лимита: $error');

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось удалить лимит')),
        );
      }

      return;
    }

    try {
      await Supabase.instance.client.from('monthly_budget_categories').upsert(
        {
          'budget_id': _monthlyBudgetId,
          'household_id': widget.householdId,
          'category': result['category'],
          'amount': result['amount'],
        },
        onConflict: 'budget_id,category',
      );

      if (!mounted) return;

      setState(() {
        _plannedCategoryBudgets[result['category'] as String] =
            result['amount'] as double;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Лимит категории сохранён')),
      );
    } catch (error) {
      debugPrint('Ошибка сохранения лимита категории: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить лимит')),
      );
    }
  }

  Widget _planningPage() {
    final actual = total;
    final remaining = _plannedMonthlyBudget - actual;

    final plannedCategoryTotal = _plannedCategoryBudgets.values.fold<double>(
      0,
      (sum, amount) => sum + amount,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _monthSelector(),
        const SizedBox(height: 20),
        if (_isLoadingMonthlyBudget)
          const Center(child: CircularProgressIndicator())
        else ...[
          _statCard(
            'Бюджет на месяц',
            money(_plannedMonthlyBudget),
            'Общий план расходов семьи',
            Icons.account_balance_wallet_outlined,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed: _editMonthlyBudget,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Изменить бюджет'),
            ),
          ),
          const SizedBox(height: 12),
          _statCard(
            'Фактические расходы',
            money(actual),
            'Все расходы за выбранный месяц',
            Icons.trending_down,
          ),
          const SizedBox(height: 12),
          _statCard(
            remaining >= 0 ? 'Остаток бюджета' : 'Перерасход',
            money(remaining.abs()),
            remaining >= 0
                ? 'Осталось до конца бюджета'
                : 'План превышен на эту сумму',
            remaining >= 0
                ? Icons.savings_outlined
                : Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 24),
          _sectionHeading(
            'Лимиты по категориям',
            '',
            () {},
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: OutlinedButton.icon(
              onPressed:
                  _monthlyBudgetId == null ? null : () => _editCategoryBudget(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Добавить лимит'),
            ),
          ),
          const SizedBox(height: 12),
          if (_plannedCategoryBudgets.isEmpty && visibleExpenses.isEmpty)
            _emptyState('Пока нет лимитов и расходов за этот месяц')
          else ...[
            ..._expenseCategories
                .where(
              (category) =>
                  _plannedCategoryBudgets.containsKey(category) ||
                  visibleExpenses.any((e) => e.category == category),
            )
                .map((category) {
              final planned = _plannedCategoryBudgets[category] ?? 0;
              final spent = visibleExpenses
                  .where((e) => e.category == category)
                  .fold<double>(0, (sum, e) => sum + e.amount);

              final difference = planned - spent;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: planned > 0
                      ? () => _editCategoryBudget(
                            editingCategory: category,
                          )
                      : null,
                  child: _statCard(
                    category,
                    money(spent),
                    planned > 0
                        ? 'Общий лимит: ${money(planned)} · ${difference < 0 ? 'Превышение: ' : 'Остаток: '}'
                        : 'Лимит не установлен',
                    _categoryIcon(category),
                    subtitleValue: planned > 0 ? money(difference.abs()) : null,
                    subtitleValueColor:
                        difference < 0 ? Colors.redAccent : Colors.green,
                  ),
                ),
              );
            }),
          ],
          const SizedBox(height: 20),
          if (plannedCategoryTotal > _plannedMonthlyBudget)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.red,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Лимиты по категориям превышают общий бюджет на ${money(plannedCategoryTotal - _plannedMonthlyBudget)}',
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          _statCard(
            'Нераспределённый бюджет',
            money(_plannedMonthlyBudget - plannedCategoryTotal),
            plannedCategoryTotal > _plannedMonthlyBudget
                ? 'Сумма лимитов превышает общий бюджет'
                : 'Не распределено по категориям',
            Icons.pie_chart_outline_rounded,
          ),
        ],
      ],
    );
  }

  Widget _statisticsPage() {
    final firstProfile =
        householdProfiles.isNotEmpty ? householdProfiles[0] : null;
    final secondProfile =
        householdProfiles.length > 1 ? householdProfiles[1] : null;

    final mine = firstProfile == null
        ? 0.0
        : byOwner(firstProfile['user_id'] as String?);

    final partner = secondProfile == null
        ? 0.0
        : byOwner(secondProfile['user_id'] as String?);

    final myIncome = firstProfile == null
        ? 0.0
        : incomeByOwner(firstProfile['user_id'] as String?);

    final partnerIncome = secondProfile == null
        ? 0.0
        : incomeByOwner(secondProfile['user_id'] as String?);

    final maxExpense = total == 0 ? 1.0 : total;
    final maxIncome = incomeTotal == 0 ? 1.0 : incomeTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _monthSelector(),
        const SizedBox(height: 22),
        _statCard(
          'Доходы за месяц',
          money(incomeTotal),
          'Все поступления за выбранный месяц',
          Icons.trending_up,
        ),
        const SizedBox(height: 12),
        _statCard(
          'Расходы за месяц',
          money(total),
          'Все расходы за выбранный месяц',
          Icons.trending_down,
        ),
        const SizedBox(height: 12),
        _statCard(
          'Общий баланс',
          money(balance),
          balance >= 0
              ? 'Доходы превышают расходы'
              : 'Расходы превышают доходы',
          Icons.account_balance_wallet_outlined,
        ),
        const SizedBox(height: 24),
        _sectionHeading('Доходы по участникам', '', () {}),
        _comparisonBar(
          firstProfile?['display_name'] as String? ?? 'Участник 1',
          myIncome,
          maxIncome,
          _gold,
        ),
        const SizedBox(height: 12),
        _comparisonBar(
          secondProfile?['display_name'] as String? ?? 'Участник 2',
          partnerIncome,
          maxIncome,
          _green,
        ),
        const SizedBox(height: 24),
        _sectionHeading('Расходы по участникам', '', () {}),
        _comparisonBar(
          firstProfile?['display_name'] as String? ?? 'Участник 1',
          mine,
          maxExpense,
          _gold,
        ),
        const SizedBox(height: 12),
        _comparisonBar(
          secondProfile?['display_name'] as String? ?? 'Участник 2',
          partner,
          maxExpense,
          _green,
        ),
        const SizedBox(height: 24),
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
    String label,
    double value,
    double maxValue,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(label, style: TextStyle(color: _text, fontSize: 13)),
              const Spacer(),
              Text(
                money(value),
                style: TextStyle(
                  color: _text,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Icon(_categoryIcon(category), color: _gold, size: 18),
          const SizedBox(width: 11),
          Expanded(
            child: Text(category, style: const TextStyle(fontSize: 13)),
          ),
          Text(
            '${share.toStringAsFixed(0)}%',
            style: TextStyle(color: _muted, fontSize: 11),
          ),
          const SizedBox(width: 14),
          Text(
            money(value),
            style: TextStyle(
              color: _text,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  List<Expense> get _reportExpenses {
    if (_reportOwnerFilter == 'Все') {
      return visibleExpenses;
    }

    return visibleExpenses
        .where((expense) => expense.ownerId == _reportOwnerFilter)
        .toList();
  }

  double get _reportTotal {
    return _reportExpenses.fold<double>(
      0,
      (sum, expense) => sum + expense.amount,
    );
  }

  Map<String, double> get _reportCategoryTotals {
    final result = <String, double>{};

    for (final expense in _reportExpenses) {
      result.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    return result;
  }

  Widget _reportsPage() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _monthSelector(),
        const SizedBox(height: 16),
        Text(
          'Отчёт для',
          style: TextStyle(
            color: _text,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Вся семья'),
              selected: _reportOwnerFilter == 'Все',
              onSelected: (_) {
                setState(() {
                  _reportOwnerFilter = 'Все';
                });
              },
            ),
            ...householdProfiles.map((profile) {
              final participantId = profile['user_id'] as String;
              final participantName = profile['display_name'] as String;

              return ChoiceChip(
                label: Text(participantName),
                selected: _reportOwnerFilter == participantId,
                onSelected: (_) {
                  setState(() {
                    _reportOwnerFilter = participantId;
                  });
                },
              );
            }),
          ],
        ),
        const SizedBox(height: 22),
        _statCard(
          'Итог за месяц',
          money(_reportTotal),
          _reportOwnerFilter == 'Все'
              ? 'Расходы всей семьи'
              : 'Расходы выбранного участника',
          Icons.description_outlined,
        ),
        const SizedBox(height: 24),
        Text(
          'Расходы по категориям',
          style: TextStyle(
            color: _text,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        if (_reportCategoryTotals.isEmpty)
          _emptyState('Нет расходов за выбранный месяц')
        else
          ..._expenseCategories
              .where((category) => _reportCategoryTotals.containsKey(category))
              .map((category) {
            final spent = _reportCategoryTotals[category]!;
            final planned = _plannedCategoryBudgets[category] ?? 0;
            final difference = planned - spent;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _statCard(
                category,
                money(spent),
                planned > 0
                    ? 'Общий лимит: ${money(planned)} · ${difference < 0 ? 'Превышение: ' : 'Остаток: '}'
                    : 'Лимит не установлен',
                _categoryIcon(category),
                subtitleValue: planned > 0 ? money(difference.abs()) : null,
                subtitleValueColor:
                    difference < 0 ? Colors.redAccent : Colors.green,
              ),
            );
          }),
        const SizedBox(height: 18),
      ],
    );
  }

  Future<void> _testPushNotification() async {
    try {
      final response = await Supabase.instance.client.functions.invoke(
        'send-push-notification',
        body: {
          'household_id': widget.householdId,
          'title': 'Проверка уведомлений',
          'body': 'Уведомления OurBudget работают!',
        },
      );

      debugPrint('Результат теста уведомлений: ${response.data}');
    } on FunctionException catch (error) {
      debugPrint('Ошибка отправки уведомления: ${error.details}');
    } catch (error) {
      debugPrint('Ошибка теста уведомлений: $error');
    }
  }

  Widget _settingsPage() {
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    final myProfile = householdProfiles
        .where(
          (profile) => profile['user_id'] == currentUserId,
        )
        .toList();

    final myName = myProfile.isNotEmpty
        ? myProfile.first['display_name'] as String
        : 'Участник';

    final myGender = myProfile.isNotEmpty
        ? myProfile.first['gender'] as String
        : 'Не указан';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Мой профиль',
          style: TextStyle(
            color: _text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        _statCard(
          myName,
          myGender,
          'Ваш профиль в общей книге',
          Icons.person_outline_rounded,
        ),
        const SizedBox(height: 12),
        _settingsButton(
          Icons.edit_outlined,
          'Изменить профиль',
          'Имя и пол',
          _editProfile,
        ),
        const SizedBox(height: 26),
        Text(
          'Участники книги',
          style: TextStyle(
            color: _text,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 14),
        ...householdProfiles.map((profile) {
          final isMe = profile['user_id'] == currentUserId;

          return _settingsButton(
            Icons.person_outline_rounded,
            profile['display_name'] as String,
            isMe ? 'Это вы' : 'Участник общей книги',
            null,
          );
        }),
        const SizedBox(height: 26),
        _settingsButton(
          Icons.notifications_active_outlined,
          'Тест уведомления',
          'Отправить проверочное уведомление участнику',
          () {
            _testPushNotification();
          },
        ),
        const SizedBox(height: 12),
        _settingsButton(
          Icons.computer_outlined,
          'Тест уведомления Windows',
          'Показать уведомление на этом компьютере',
          () {
            unawaited(
              WindowsNotifications.show(
                id: 1001,
                title: 'Проверка OurBudget',
                body: 'Уведомления Windows работают!',
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _settingsButton(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback? onTap,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _line),
      ),
      child: ListTile(
        leading: Icon(icon, color: _gold),
        title: Text(title, style: TextStyle(color: _text)),
        subtitle: Text(subtitle, style: TextStyle(color: _muted)),
        trailing: onTap == null
            ? null
            : Icon(Icons.chevron_right_rounded, color: _muted),
        onTap: onTap,
      ),
    );
  }

  Future<void> _editProfile() async {
    final userId = Supabase.instance.client.auth.currentUser?.id;

    if (userId == null) return;

    final profile = householdProfiles.firstWhere(
      (item) => item['user_id'] == userId,
      orElse: () => {
        'display_name': 'Участник',
        'gender': 'Не указан',
      },
    );

    final nameController = TextEditingController(
      text: profile['display_name'] as String,
    );

    String selectedGender = profile['gender'] as String;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refreshDialog) => AlertDialog(
          title: const Text('Мой профиль'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                maxLength: 30,
                decoration: const InputDecoration(
                  labelText: 'Ваше имя',
                  hintText: 'Введите имя',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedGender,
                decoration: const InputDecoration(
                  labelText: 'Пол',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Мужской',
                    child: Text('Мужской'),
                  ),
                  DropdownMenuItem(
                    value: 'Женский',
                    child: Text('Женский'),
                  ),
                  DropdownMenuItem(
                    value: 'Не указан',
                    child: Text('Не указан'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    refreshDialog(() {
                      selectedGender = value;
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();

                if (name.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Введите ваше имя'),
                    ),
                  );
                  return;
                }

                try {
                  await Supabase.instance.client.from('profiles').update({
                    'display_name': name,
                    'gender': selectedGender,
                    'updated_at': DateTime.now().toUtc().toIso8601String(),
                  }).eq('id', userId);

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  await _loadHouseholdProfiles();

                  if (!mounted) return;

                  ScaffoldMessenger.of(this.context).showSnackBar(
                    const SnackBar(
                      content: Text('Профиль сохранён'),
                    ),
                  );
                } catch (error) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Ошибка сохранения: $error'),
                    ),
                  );
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );

    nameController.dispose();
  }

  Widget _statCard(
    String title,
    String value,
    String subtitle,
    IconData icon, {
    Color? subtitleColor,
    String? subtitleValue,
    Color? subtitleValueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: _gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: _muted, fontSize: 11)),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: TextStyle(
                    color: _text,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                subtitleValue == null
                    ? Text(
                        subtitle,
                        style: TextStyle(
                          color: subtitleColor ?? _muted,
                          fontSize: 12,
                        ),
                      )
                    : Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: subtitle),
                            TextSpan(
                              text: subtitleValue,
                              style: TextStyle(
                                color: subtitleValueColor ?? _muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        style: TextStyle(
                          color: subtitleColor ?? _muted,
                          fontSize: 12,
                        ),
                      ),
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            color: _muted,
            size: 30,
          ),
          const SizedBox(height: 10),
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
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _gold, size: 18),
          const SizedBox(width: 10),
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

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageScrollController.dispose();

    _tokenRefreshSubscription?.cancel();
    _connectivitySubscription?.cancel();

    if (_operationsChannel != null) {
      Supabase.instance.client.removeChannel(_operationsChannel!);
    }

    if (_monthlyBudgetChannel != null) {
      Supabase.instance.client.removeChannel(_monthlyBudgetChannel!);
    }

    if (_operationNotificationsChannel != null) {
      Supabase.instance.client.removeChannel(_operationNotificationsChannel!);
    }

    super.dispose();
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: _muted,
        fontSize: 9,
        letterSpacing: 1.5,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}
