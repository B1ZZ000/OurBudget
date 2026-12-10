import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:material_ui/material_ui.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'windows_notifications.dart';
import 'models/financial_operation.dart';
import 'services/operation_sync_service.dart';
import 'services/operation_storage.dart';
import 'services/operation_queue_sync_service.dart';
import 'services/statistics_service.dart';
import 'utils/category_icons.dart';
import 'utils/formatters.dart';
import 'widgets/expense_tile.dart';
import 'widgets/income_tile.dart';
import 'widgets/expense_dialog.dart';
import 'widgets/income_dialog.dart';
import 'widgets/transfer_dialog.dart';
import 'widgets/transfer_tile.dart';
import 'widgets/side_navigation.dart';
import 'widgets/bottom_navigation.dart';
import 'widgets/top_bar.dart';
import 'widgets/dashboard_page.dart';
import 'widgets/statistics_page.dart';
import 'widgets/reports_page.dart';
import 'widgets/settings_page.dart';
import 'widgets/operations_page.dart';
import 'widgets/planning_page.dart';
import 'widgets/monthly_budget_dialog.dart';
import 'widgets/category_budget_dialog.dart';
import 'widgets/profile_dialog.dart';
import 'widgets/invite_dialog.dart';
import 'repositories/operation_repository.dart';
import 'repositories/monthly_budget_repository.dart';
import 'repositories/profile_repository.dart';
import 'repositories/theme_repository.dart';
import 'repositories/invite_repository.dart';
import 'services/push_notification_service.dart';
import 'theme/app_colors.dart';
import 'auth/auth_gate.dart';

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

Color get _bg => AppColors.bg;
Color get _surface => AppColors.surface;
Color get _surface2 => AppColors.surface2;
Color get _gold => AppColors.gold;
Color get _text => AppColors.text;
Color get _muted => AppColors.muted;
Color get _line => AppColors.line;
Color get _green => AppColors.green;
Color get _red => AppColors.red;

class OurBudgetApp extends StatefulWidget {
  const OurBudgetApp({super.key});

  @override
  State<OurBudgetApp> createState() => _OurBudgetAppState();
}

class _OurBudgetAppState extends State<OurBudgetApp>
    with WidgetsBindingObserver {
  final ThemeRepository _themeRepository = ThemeRepository();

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
    final saved = await _themeRepository.loadTheme();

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

    await _themeRepository.saveTheme(
      switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.system => 'system',
        ThemeMode.dark => 'dark',
      },
    );
  }

  @override
  void didChangePlatformBrightness() {
    if (_themeMode == ThemeMode.system) {
      setState(() => _applyPalette(_isDark));
    }
  }

  void _applyPalette(bool dark) {
    AppColors.applyPalette(dark);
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
      locale: const Locale('ru', 'RU'),
      supportedLocales: const [
        Locale('ru', 'RU'),
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: AuthGate(
        onThemePressed: _showThemePicker,
        homeBuilder: (context, householdId) => HomePage(
          onThemePressed: () => _showThemePicker(context),
          householdId: householdId,
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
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
  final OperationSyncService _operationSyncService = OperationSyncService();
  late final OperationStorage _operationStorage =
      OperationStorage(widget.householdId);
  late final OperationQueueSyncService _operationQueueSyncService =
      OperationQueueSyncService(
    storage: _operationStorage,
    syncService: _operationSyncService,
    householdId: widget.householdId,
  );

  late final OperationRepository _operationRepository = OperationRepository(
    storage: _operationStorage,
    syncService: _operationSyncService,
    householdId: widget.householdId,
  );

  final MonthlyBudgetRepository _monthlyBudgetRepository =
      MonthlyBudgetRepository();

  final ProfileRepository _profileRepository = ProfileRepository();

  final InviteRepository _inviteRepository = InviteRepository();

  final StatisticsService _statisticsService = StatisticsService();

  bool _isLoadingOperations = false;
  bool _reloadOperationsRequested = false;
  final ScrollController _pageScrollController = ScrollController();
  RealtimeChannel? _operationsChannel;
  RealtimeChannel? _operationNotificationsChannel;
  RealtimeChannel? _monthlyBudgetChannel;
  final PushNotificationService _pushNotificationService =
      PushNotificationService();
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  List<Map<String, dynamic>> householdProfiles = [];

  // Состояние месячного планирования.
  String? _monthlyBudgetId;
  double _plannedMonthlyBudget = 0;
  Map<String, double> _plannedCategoryBudgets = {};
  bool _isRefreshingMonthlyBudget = false;
  bool _monthlyBudgetRefreshPending = false;
  String _reportOwnerFilter = 'Все';

  Future<void> _loadHouseholdProfiles() async {
    // Сначала загружаем сохранённые профили.
    final savedProfiles = await _profileRepository.loadCachedProfiles(
      widget.householdId,
    );

    if (savedProfiles.isNotEmpty) {
      if (!mounted) return;

      setState(() {
        householdProfiles = savedProfiles;
      });
    }

    // Затем пробуем получить свежие профили из Supabase.
    try {
      final profiles = await _profileRepository.fetchHouseholdProfiles(
        widget.householdId,
      );

      if (!mounted) return;

      setState(() {
        householdProfiles = profiles;
      });
    } catch (error) {
      debugPrint('Ошибка загрузки профилей: $error');
    }
  }

  Future<void> _loadMonthlyBudget() async {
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

    try {
      final cachedBudget = await _monthlyBudgetRepository.loadFromCache(
        householdId: widget.householdId,
        month: monthDate,
      );

      if (!mounted ||
          month.year != selectedMonth.year ||
          month.month != selectedMonth.month) {
        return;
      }

      if (cachedBudget != null) {
        setState(() {
          _monthlyBudgetId = cachedBudget.id;
          _plannedMonthlyBudget = cachedBudget.amount;
          _plannedCategoryBudgets = cachedBudget.categoryBudgets;
        });
      }

      final budgetData = await _monthlyBudgetRepository.fetchMonthlyBudget(
        householdId: widget.householdId,
        month: monthDate,
      );

      if (!mounted ||
          month.year != selectedMonth.year ||
          month.month != selectedMonth.month) {
        return;
      }

      if (budgetData == null) {
        setState(() {
          _monthlyBudgetId = null;
          _plannedMonthlyBudget = 0;
          _plannedCategoryBudgets = {};
        });
        return;
      }

      setState(() {
        _monthlyBudgetId = budgetData.id;
        _plannedMonthlyBudget = budgetData.amount;
        _plannedCategoryBudgets = budgetData.categoryBudgets;
      });
    } catch (error) {
      debugPrint('Ошибка загрузки месячного бюджета: $error');
    } finally {
      _isRefreshingMonthlyBudget = false;

      if (_monthlyBudgetRefreshPending && mounted) {
        _monthlyBudgetRefreshPending = false;
        _loadMonthlyBudget();
      }
    }
  }

  Future<void> _handleNotificationTap(RemoteMessage message) async {
    final data = message.data;

    final operationId = data['operation_id'];
    final operationType = data['operation_type'];
    final action = data['action'];

    if (operationId == null ||
        (operationType != 'expense' &&
            operationType != 'income' &&
            operationType != 'transfer')) {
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
    } else if (operationType == 'income') {
      for (final income in incomes) {
        if (income.id == operationId) {
          operationDate = income.date;
          break;
        }
      }
    } else {
      for (final transfer in transfers) {
        if (transfer.id == operationId) {
          operationDate = transfer.date;
          break;
        }
      }
    }

    setState(() {
      tab = 1;
      operationFilter = operationType == 'expense'
          ? 'Расходы'
          : operationType == 'income'
              ? 'Доходы'
              : 'Все';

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

    if (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS) {
      _pushNotificationService.registerDevice(widget.householdId);

      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      FirebaseMessaging.instance.getInitialMessage().then((message) {
        if (message != null) {
          _handleNotificationTap(message);
        }
      });
    }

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
            _loadMonthlyBudget();
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'monthly_budget_categories',
          callback: (payload) {
            _loadMonthlyBudget();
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

      if (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) {
        _pushNotificationService.registerDevice(widget.householdId);
      }
    }
  }

  Future<Map<String, String>> _loadDeletedOperations() async {
    return _operationStorage.loadDeletedOperations();
  }

  Future<void> _saveDeletedOperations(
    Map<String, String> deletedOperations,
  ) async {
    await _operationStorage.saveDeletedOperations(deletedOperations);
  }

  Future<Set<String>> _loadPendingOperations() async {
    return _operationStorage.loadPendingOperations();
  }

  Future<void> _syncPendingOperations(
    List<Expense> loadedExpenses,
    List<Income> loadedIncomes,
    List<Transfer> loadedTransfers,
    Map<String, String> deletedOperations,
  ) async {
    await _operationQueueSyncService.syncPendingOperations(
      loadedExpenses: loadedExpenses,
      loadedIncomes: loadedIncomes,
      loadedTransfers: loadedTransfers,
      deletedOperations: deletedOperations,
    );
  }

  Future<bool> _deleteOperation(String id) async {
    return _operationRepository.deleteOperation(id);
  }

  Future<void> _loadOperations() async {
    if (_isLoadingOperations) {
      _reloadOperationsRequested = true;
      return;
    }

    _isLoadingOperations = true;

    try {
      List<Expense> loadedExpenses = await _operationStorage.loadExpenses();
      List<Income> loadedIncomes = await _operationStorage.loadIncomes();
      List<Transfer> loadedTransfers = await _operationStorage.loadTransfers();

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

      loadedTransfers = loadedTransfers.map((transfer) {
        final actualFromName = participantName(
          transfer.fromOwnerId,
          transfer.fromOwner,
        );
        final actualToName = participantName(
          transfer.toOwnerId,
          transfer.toOwner,
        );

        return Transfer(
          id: transfer.id,
          title: transfer.title,
          amount: transfer.amount,
          fromOwner: actualFromName,
          fromOwnerId: transfer.fromOwnerId,
          toOwner: actualToName,
          toOwnerId: transfer.toOwnerId,
          date: transfer.date,
          updatedAt: transfer.updatedAt,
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

        transfers
          ..clear()
          ..addAll(loadedTransfers);
      });

      try {
        final deletedOperations = await _loadDeletedOperations();

        await _syncPendingOperations(
          loadedExpenses,
          loadedIncomes,
          loadedTransfers,
          deletedOperations,
        );

        final rows = await _operationRepository.fetchOperations();

        await _operationRepository.syncDeletedOperations(
          rows: rows,
          deletedOperations: deletedOperations,
        );

        final pendingOperations = await _loadPendingOperations();

        final mergeResult = await _operationRepository.mergeOperations(
          rows: rows,
          loadedExpenses: loadedExpenses,
          loadedIncomes: loadedIncomes,
          loadedTransfers: loadedTransfers,
          pendingOperations: pendingOperations,
          deletedOperations: deletedOperations,
        );

        await _saveDeletedOperations(mergeResult.deletedOperations);

        loadedExpenses = mergeResult.expenses;
        loadedIncomes = mergeResult.incomes;
        loadedTransfers = mergeResult.transfers;
      } catch (error) {
        debugPrint('Ошибка синхронизации с Supabase: $error');
      }

      await _operationStorage.saveExpenses(loadedExpenses);
      await _operationStorage.saveIncomes(loadedIncomes);
      await _operationStorage.saveTransfers(loadedTransfers);

      if (!mounted) return;

      setState(() {
        expenses
          ..clear()
          ..addAll(loadedExpenses);

        incomes
          ..clear()
          ..addAll(loadedIncomes);

        transfers
          ..clear()
          ..addAll(loadedTransfers);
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
    await _operationStorage.saveExpenses(expenses);

    if (changedExpense == null) return;

    final saved = await _operationRepository.saveOperation(
      id: changedExpense.id,
      type: 'expense',
      title: changedExpense.title,
      category: changedExpense.category,
      amount: changedExpense.amount,
      owner: changedExpense.owner,
      ownerId: changedExpense.ownerId,
      date: changedExpense.date,
      updatedAt: changedExpense.updatedAt,
    );

    if (saved) {
      await _loadOperations();
    }
  }

  Future<void> _saveIncomes({Income? changedIncome}) async {
    await _operationStorage.saveIncomes(incomes);

    if (changedIncome == null) return;

    final saved = await _operationRepository.saveOperation(
      id: changedIncome.id,
      type: 'income',
      title: changedIncome.title,
      category: null,
      amount: changedIncome.amount,
      owner: changedIncome.owner,
      ownerId: changedIncome.ownerId,
      date: changedIncome.date,
      updatedAt: changedIncome.updatedAt,
    );

    if (saved) {
      await _loadOperations();
    }
  }

  Future<void> _saveTransfers({Transfer? changedTransfer}) async {
    await _operationStorage.saveTransfers(transfers);

    if (changedTransfer == null) return;

    final saved = await _operationRepository.saveOperation(
      id: changedTransfer.id,
      type: 'transfer',
      title: changedTransfer.title,
      category: null,
      amount: changedTransfer.amount,
      owner: changedTransfer.fromOwner,
      ownerId: changedTransfer.fromOwnerId,
      transferFromId: changedTransfer.fromOwnerId,
      transferToId: changedTransfer.toOwnerId,
      date: changedTransfer.date,
      updatedAt: changedTransfer.updatedAt,
    );

    if (saved) {
      await _loadOperations();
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
  final List<Transfer> transfers = [];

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
    return _statisticsService.visibleExpenses(expenses, month);
  }

  List<Income> get visibleIncomes {
    return _statisticsService.visibleIncomes(incomes, month);
  }

  double get total => _statisticsService.totalExpenses(visibleExpenses);

  double get incomeTotal => _statisticsService.totalIncome(visibleIncomes);

  double get balance => incomeTotal - total;

  double byOwner(String? ownerId) {
    return _statisticsService.expensesByOwner(visibleExpenses, ownerId);
  }

  double incomeByOwner(String? ownerId) {
    return _statisticsService.incomeByOwner(visibleIncomes, ownerId);
  }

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
    final result = await ExpenseDialog.show(
      context: context,
      editingExpense: editingExpense,
      householdProfiles: householdProfiles,
      currentUserId: Supabase.instance.client.auth.currentUser?.id,
      dateLabel: dateLabel,
    );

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
    final result = await IncomeDialog.show(
      context: context,
      editingIncome: editingIncome,
      householdProfiles: householdProfiles,
      currentUserId: Supabase.instance.client.auth.currentUser?.id,
      dateLabel: dateLabel,
    );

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

  Future<void> addTransfer({Transfer? editingTransfer}) async {
    final result = await TransferDialog.show(
      context: context,
      editingTransfer: editingTransfer,
      householdProfiles: householdProfiles,
      currentUserId: Supabase.instance.client.auth.currentUser?.id,
      dateLabel: dateLabel,
    );

    if (result != null && mounted) {
      setState(() {
        final index =
            editingTransfer == null ? -1 : transfers.indexOf(editingTransfer);

        if (index >= 0) {
          transfers[index] = result;
        } else {
          transfers.insert(0, result);
        }
      });

      await _saveTransfers(changedTransfer: result);
    }
  }

  Future<void> editTransfer(Transfer transfer) async {
    await addTransfer(editingTransfer: transfer);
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
                if (desktop)
                  SideNavigation(
                    selectedIndex: tab,
                    onItemSelected: (index) {
                      setState(() => tab = index);
                    },
                  ),
                Expanded(
                  child: Column(
                    children: [
                      TopBar(
                        desktop: desktop,
                        selectedIndex: tab,
                        onThemePressed: widget.onThemePressed,
                        onInvitePressed: _createInvite,
                        onLogout: () async {
                          await Supabase.instance.client.auth.signOut();
                        },
                      ),
                      Expanded(
                        child: _pageContent(desktop),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: desktop
              ? null
              : BottomNavigation(
                  selectedIndex: tab,
                  onItemSelected: (index) {
                    setState(() => tab = index);
                  },
                ),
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
                                  ListTile(
                                    leading: Icon(
                                      Icons.swap_horiz_rounded,
                                      color: _gold,
                                    ),
                                    title: Text(
                                      'Добавить перевод',
                                      style: TextStyle(color: _text),
                                    ),
                                    onTap: () {
                                      Navigator.pop(context);
                                      addTransfer();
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

  Future<void> _createInvite() async {
    try {
      final code = await _inviteRepository.createInvite(widget.householdId);

      if (!mounted) return;

      await InviteDialog.show(
        context: context,
        code: code.toString(),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось создать приглашение: $error'),
        ),
      );
    }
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
    return DashboardPage(
      monthLabel: monthLabel,
      onPreviousMonth: () => changeMonth(-1),
      onNextMonth: () => changeMonth(1),
      total: total,
      firstName: householdProfiles.isNotEmpty
          ? householdProfiles[0]['display_name'] as String? ?? 'Участник 1'
          : 'Участник 1',
      firstAmount: householdProfiles.isNotEmpty
          ? byOwner(householdProfiles[0]['user_id'] as String?)
          : 0,
      secondName: householdProfiles.length > 1
          ? householdProfiles[1]['display_name'] as String? ?? 'Участник 2'
          : 'Участник 2',
      secondAmount: householdProfiles.length > 1
          ? byOwner(householdProfiles[1]['user_id'] as String?)
          : 0,
      money: money,
      expenses: visibleExpenses,
      highlightedOperationId: _highlightedOperationId,
      highlightedOperationType: _highlightedOperationType,
      highlightedOperationKey: _highlightedOperationKey,
      participantName: participantName,
      dateLabel: dateLabel,
      categoryIcon: categoryIcon,
      onEditExpense: editExpense,
      onDeleteExpense: deleteExpense,
      onViewAll: () {
        setState(() => tab = 1);
      },
    );
  }

  Future<void> editExpense(Expense expense) async {
    await addExpense(editingExpense: expense);
  }

  Future<void> _confirmDeleteOperation({
    required String id,
    required String title,
    required Future<void> Function() onDeleted,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: const Text('Вы действительно хотите удалить эту запись?'),
        actionsAlignment: MainAxisAlignment.spaceBetween,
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

    if (confirmed != true || !mounted) return;

    final deleted = await _deleteOperation(id);

    if (!deleted || !mounted) return;

    await onDeleted();
  }

  Future<void> deleteExpense(Expense expense) async {
    await _confirmDeleteOperation(
      id: expense.id,
      title: 'Удалить расход?',
      onDeleted: () async {
        setState(() {
          expenses.remove(expense);
        });

        await _saveExpenses();
      },
    );
  }

  Future<void> deleteIncome(Income income) async {
    await _confirmDeleteOperation(
      id: income.id,
      title: 'Удалить доход?',
      onDeleted: () async {
        setState(() {
          incomes.remove(income);
        });

        await _saveIncomes();
      },
    );
  }

  Future<void> deleteTransfer(Transfer transfer) async {
    await _confirmDeleteOperation(
      id: transfer.id,
      title: 'Удалить перевод?',
      onDeleted: () async {
        setState(() {
          transfers.remove(transfer);
        });

        await _saveTransfers();
      },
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

  Widget _operationsPage() {
    final expensesByDay = <DateTime, List<Expense>>{};
    final incomesByDay = <DateTime, List<Income>>{};
    final transfersByDay = <DateTime, List<Transfer>>{};

    if (operationFilter != 'Доходы') {
      for (final expense in visibleExpenses) {
        final day = DateTime(
          expense.date.year,
          expense.date.month,
          expense.date.day,
        );

        expensesByDay.putIfAbsent(day, () => []).add(expense);
      }
    }

    if (operationFilter != 'Расходы') {
      for (final income in visibleIncomes) {
        final day = DateTime(
          income.date.year,
          income.date.month,
          income.date.day,
        );

        incomesByDay.putIfAbsent(day, () => []).add(income);
      }
    }

    if (operationFilter == 'Все') {
      for (final transfer in transfers) {
        final day = DateTime(
          transfer.date.year,
          transfer.date.month,
          transfer.date.day,
        );

        transfersByDay.putIfAbsent(day, () => []).add(transfer);
      }
    }

    final days = {
      ...expensesByDay.keys,
      ...incomesByDay.keys,
      ...transfersByDay.keys,
    }.toList()
      ..sort((a, b) => b.compareTo(a));

    final operations = <Widget>[];

    for (final day in days) {
      final dayExpenses = [...(expensesByDay[day] ?? [])]
        ..sort((a, b) => b.amount.compareTo(a.amount));

      final dayIncomes = [...(incomesByDay[day] ?? [])]
        ..sort((a, b) => b.amount.compareTo(a.amount));

      final dayOperations = <Widget>[];

      for (final expense in dayExpenses) {
        dayOperations.add(
          ExpenseTile(
            expense: expense,
            isGrouped: true,
            isHighlighted: _highlightedOperationId == expense.id &&
                _highlightedOperationType == 'expense',
            highlightedKey: _highlightedOperationKey,
            participant: participantName(expense.ownerId, expense.owner),
            date: dateLabel(expense.date),
            amount: money(expense.amount),
            icon: categoryIcon(expense.category),
            onEdit: () => editExpense(expense),
            onDelete: () => deleteExpense(expense),
          ),
        );
      }

      for (final income in dayIncomes) {
        dayOperations.add(
          IncomeTile(
            income: income,
            isGrouped: true,
            isHighlighted: _highlightedOperationId == income.id &&
                _highlightedOperationType == 'income',
            highlightedKey: _highlightedOperationKey,
            participant: participantName(income.ownerId, income.owner),
            date: dateLabel(income.date),
            amount: money(income.amount),
            onEdit: () => addIncome(editingIncome: income),
            onDelete: () => deleteIncome(income),
          ),
        );
      }

      final dayTransfers = [...(transfersByDay[day] ?? [])]
        ..sort((a, b) => b.amount.compareTo(a.amount));

      for (final transfer in dayTransfers) {
        dayOperations.add(
          TransferTile(
            transfer: transfer,
            isGrouped: true,
            isHighlighted: _highlightedOperationId == transfer.id &&
                _highlightedOperationType == 'transfer',
            highlightedKey: _highlightedOperationKey,
            fromParticipant: participantName(
              transfer.fromOwnerId,
              transfer.fromOwner,
            ),
            toParticipant: participantName(
              transfer.toOwnerId,
              transfer.toOwner,
            ),
            date: dateLabel(transfer.date),
            amount: money(transfer.amount),
            onEdit: () => editTransfer(transfer),
            onDelete: () => deleteTransfer(transfer),
          ),
        );
      }

      final separatedDayOperations = <Widget>[];

      for (var i = 0; i < dayOperations.length; i++) {
        separatedDayOperations.add(dayOperations[i]);

        if (i < dayOperations.length - 1) {
          separatedDayOperations.add(
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 13),
              color: AppColors.line.withValues(alpha: 0.55),
            ),
          );
        }
      }

      operations.add(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                dateLabel(day),
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface2,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: separatedDayOperations,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      );
    }

    final operationCount = expensesByDay.values.fold<int>(
          0,
          (total, list) => total + list.length,
        ) +
        incomesByDay.values.fold<int>(
          0,
          (total, list) => total + list.length,
        ) +
        transfersByDay.values.fold<int>(
          0,
          (total, list) => total + list.length,
        );

    return OperationsPage(
      monthLabel: monthLabel,
      onPreviousMonth: () => changeMonth(-1),
      onNextMonth: () => changeMonth(1),
      operationFilter: operationFilter,
      onFilterChanged: (label) {
        setState(() {
          operationFilter = label;
        });
      },
      operations: operations,
      operationCount: operationCount,
    );
  }

  Future<void> _editMonthlyBudget() async {
    final result = await MonthlyBudgetDialog.show(
      context: context,
      currentAmount: _plannedMonthlyBudget,
    );

    if (result == null || !mounted) return;

    try {
      final monthDate =
          DateTime(month.year, month.month).toIso8601String().substring(0, 10);

      final savedBudget = await _monthlyBudgetRepository.saveMonthlyBudget(
        householdId: widget.householdId,
        month: monthDate,
        amount: result,
      );

      if (!mounted) return;

      setState(() {
        _monthlyBudgetId = savedBudget.id;
        _plannedMonthlyBudget = savedBudget.amount;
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

    final result = await CategoryBudgetDialog.show(
      context: context,
      editingCategory: editingCategory,
      currentAmount: editingCategory != null
          ? (_plannedCategoryBudgets[editingCategory] ?? 0)
          : 0,
    );

    if (result == null || !mounted) return;

    if (result['delete'] == true) {
      try {
        await _monthlyBudgetRepository.deleteCategoryBudget(
          budgetId: _monthlyBudgetId!,
          householdId: widget.householdId,
          category: result['category'] as String,
        );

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
      await _monthlyBudgetRepository.saveCategoryBudget(
        budgetId: _monthlyBudgetId!,
        householdId: widget.householdId,
        category: result['category'] as String,
        amount: result['amount'] as double,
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
    final currentExpenses = visibleExpenses;
    final actual = _statisticsService.totalExpenses(currentExpenses);
    final remaining = _plannedMonthlyBudget - actual;

    final plannedCategoryTotal = _plannedCategoryBudgets.values.fold<double>(
      0,
      (sum, amount) => sum + amount,
    );

    final spentByCategory = _statisticsService.categoryTotals(currentExpenses);

    final usedCategories =
        currentExpenses.map((expense) => expense.category).toSet();

    final categories = expenseCategories
        .where(
          (category) =>
              _plannedCategoryBudgets.containsKey(category) ||
              usedCategories.contains(category),
        )
        .toList();

    return PlanningPage(
      monthLabel: monthLabel,
      onPreviousMonth: () => changeMonth(-1),
      onNextMonth: () => changeMonth(1),
      monthlyBudget: _plannedMonthlyBudget,
      actual: actual,
      remaining: remaining,
      plannedCategoryTotal: plannedCategoryTotal,
      plannedCategoryBudgets: _plannedCategoryBudgets,
      spentByCategory: spentByCategory,
      categories: categories,
      canEditCategoryBudget: _monthlyBudgetId != null,
      money: money,
      categoryIcon: categoryIcon,
      onEditMonthlyBudget: _editMonthlyBudget,
      onEditCategoryBudget: (category) {
        _editCategoryBudget(editingCategory: category);
      },
    );
  }

  Widget _statisticsPage() {
    final currentExpenses = visibleExpenses;
    final currentIncomes = visibleIncomes;
    final currentTransfers =
        _statisticsService.visibleTransfers(transfers, month);

    final firstProfile =
        householdProfiles.isNotEmpty ? householdProfiles[0] : null;
    final secondProfile =
        householdProfiles.length > 1 ? householdProfiles[1] : null;

    final mine = firstProfile == null
        ? 0.0
        : _statisticsService.expensesByOwner(
            currentExpenses,
            firstProfile['user_id'] as String?,
          );

    final partner = secondProfile == null
        ? 0.0
        : _statisticsService.expensesByOwner(
            currentExpenses,
            secondProfile['user_id'] as String?,
          );

    final myIncome = firstProfile == null
        ? 0.0
        : _statisticsService.balanceByOwner(
            incomes: currentIncomes,
            transfers: currentTransfers,
            ownerId: firstProfile['user_id'] as String?,
          );

    final partnerIncome = secondProfile == null
        ? 0.0
        : _statisticsService.balanceByOwner(
            incomes: currentIncomes,
            transfers: currentTransfers,
            ownerId: secondProfile['user_id'] as String?,
          );

    final currentTotal = _statisticsService.totalExpenses(currentExpenses);
    final currentIncomeTotal = _statisticsService.totalIncome(currentIncomes);

    return StatisticsPage(
      monthLabel: monthLabel,
      onPreviousMonth: () => changeMonth(-1),
      onNextMonth: () => changeMonth(1),
      total: currentTotal,
      incomeTotal: currentIncomeTotal,
      balance: currentIncomeTotal - currentTotal,
      firstName: firstProfile?['display_name'] as String? ?? 'Участник 1',
      secondName: secondProfile?['display_name'] as String? ?? 'Участник 2',
      myIncome: myIncome,
      partnerIncome: partnerIncome,
      mine: mine,
      partner: partner,
      categoryTotals: _statisticsService.categoryTotals(currentExpenses),
      hasExpenses: currentExpenses.isNotEmpty,
      money: money,
    );
  }

  Widget _reportsPage() {
    final currentExpenses = _statisticsService.filterExpensesByOwner(
      visibleExpenses,
      _reportOwnerFilter == 'Все' ? null : _reportOwnerFilter,
    );

    final reportTotal = _statisticsService.totalExpenses(currentExpenses);

    final reportCategoryTotals =
        _statisticsService.categoryTotals(currentExpenses);

    return ReportsPage(
      monthLabel: monthLabel,
      onPreviousMonth: () => changeMonth(-1),
      onNextMonth: () => changeMonth(1),
      profiles: householdProfiles,
      selectedOwner: _reportOwnerFilter,
      onOwnerChanged: (owner) {
        setState(() {
          _reportOwnerFilter = owner;
        });
      },
      total: reportTotal,
      categoryTotals: reportCategoryTotals,
      plannedCategoryBudgets: _plannedCategoryBudgets,
      categories: expenseCategories,
      money: money,
    );
  }

  Widget _settingsPage() {
    return SettingsPage(
      currentUserId: Supabase.instance.client.auth.currentUser?.id,
      householdProfiles: householdProfiles,
      onEditProfile: _editProfile,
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

    final result = await ProfileDialog.show(
      context: context,
      initialName: profile['display_name'] as String,
      initialGender: profile['gender'] as String,
    );

    if (result == null || !mounted) return;

    try {
      await _profileRepository.updateProfile(
        userId: userId,
        displayName: result['display_name']!,
        gender: result['gender']!,
      );

      if (!mounted) return;

      await _loadHouseholdProfiles();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Профиль сохранён'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка сохранения: $error'),
        ),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pageScrollController.dispose();

    _pushNotificationService.dispose();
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
