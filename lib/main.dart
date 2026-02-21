import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'services/expense_service.dart';
import 'services/speech_service.dart';
import 'services/category_service.dart';
import 'services/notification_service.dart';
import 'services/background_service.dart';
import 'services/settings_service.dart';
import 'services/budget_service.dart';
import 'services/security_service.dart';
import 'services/market_service.dart';
import 'services/finance_tips_service.dart';
import 'screens/main_screen.dart';
import 'models/expense.dart';
import 'models/category.dart';
import 'models/budget.dart';
import 'models/group_expense.dart';
import 'services/split_service.dart';
import 'services/ai_service.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();

    // Core Data Initialization
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ExpenseAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(CategoryAdapter());
    if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(BudgetAdapter());
    if (!Hive.isAdapterRegistered(4))
      Hive.registerAdapter(ParticipantAdapter());
    if (!Hive.isAdapterRegistered(5))
      Hive.registerAdapter(GroupExpenseAdapter());

    final expenseService = ExpenseService();
    await expenseService.init();

    final categoryService = CategoryService();
    await categoryService.init();

    final settingsService = SettingsService();
    await settingsService.init();

    final budgetService = BudgetService(expenseService);
    await budgetService.init();

    final splitService = SplitService();
    await splitService.init();

    // Start UI immediately
    runApp(
      MyApp(
        expenseService: expenseService,
        categoryService: categoryService,
        settingsService: settingsService,
        budgetService: budgetService,
        splitService: splitService,
      ),
    );

    // Automation Services (Asynchronous)
    _initializeAutomation();
  } catch (e) {
    debugPrint("Fatal initialization error: $e");
    // Fallback attempt to run app
    runApp(
      MaterialApp(
        home: Scaffold(body: Center(child: Text("Error starting app: $e"))),
      ),
    );
  }
}

Future<void> _initializeAutomation() async {
  try {
    await NotificationService.init();
    await BackgroundService.init();
    await BackgroundService.scheduleTasks();
    debugPrint("Automation services initialized.");
  } catch (e) {
    debugPrint("Automation initialization error: $e");
  }
}

class MyApp extends StatelessWidget {
  final ExpenseService expenseService;
  final CategoryService categoryService;
  final SettingsService settingsService;
  final BudgetService budgetService;
  final SplitService splitService;

  const MyApp({
    super.key,
    required this.expenseService,
    required this.categoryService,
    required this.settingsService,
    required this.budgetService,
    required this.splitService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: expenseService),
        ChangeNotifierProvider.value(value: categoryService),
        ChangeNotifierProvider.value(value: settingsService),
        ChangeNotifierProvider.value(value: budgetService),
        ChangeNotifierProvider.value(value: splitService),
        ChangeNotifierProvider(create: (_) => SpeechService()),
        ChangeNotifierProvider(create: (_) => MarketService()),
        ChangeNotifierProvider(create: (_) => FinanceTipsService()),
        ChangeNotifierProvider(create: (_) => AIService()),
      ],
      child: Consumer<SettingsService>(
        builder: (context, settings, child) {
          return MaterialApp(
            title: 'Expense Tracker',
            debugShowCheckedModeBanner: false,
            themeMode: settings.themeMode,
            theme: ThemeData(
              primaryColor: Colors.blue,
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue.shade800,
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              primaryColor: Colors.blue,
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue.shade800,
                brightness: Brightness.dark,
              ),
            ),
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _authenticated = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuth();
    });
  }

  Future<void> _checkAuth() async {
    final settings = Provider.of<SettingsService>(context, listen: false);

    if (settings.biometricEnabled) {
      bool success = await SecurityService.authenticate();
      if (success) {
        setState(() {
          _authenticated = true;
          _checking = false;
        });
      } else {
        // Stay on lock screen? Or allow retry
        setState(() => _checking = false);
      }
    } else {
      setState(() {
        _authenticated = true;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_authenticated) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_person_rounded,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 24),
              const Text(
                "App Locked",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              const Text("Authentication required to access your data"),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _checkAuth,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("UNLOCK NOW"),
              ),
            ],
          ),
        ),
      );
    }

    return const MainScreen();
  }
}
