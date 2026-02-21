import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'categories_screen.dart';
import 'market_screen.dart';
import 'management_screen.dart';
import 'settings_screen.dart';
import 'ai_assistant_screen.dart';
import '../services/speech_service.dart';
import '../services/expense_service.dart';
import '../services/category_service.dart';
import '../models/expense.dart';
import '../utils/nlp_engine.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ValueNotifier<int> _currentIndexNotifier = ValueNotifier<int>(0);
  late SpeechService _speechService;
  bool _wasListening = false;
  late PageController _pageController;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoriesScreen(),
    const ManagementScreen(),
    const MarketScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndexNotifier.value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _speechService = Provider.of<SpeechService>(context, listen: false);
      _speechService.addListener(_onSpeechChange);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _currentIndexNotifier.dispose();
    super.dispose();
  }

  void _onSpeechChange() {
    if (_speechService.error.isNotEmpty &&
        _speechService.error != 'error_no_match') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Voice Error: ${_speechService.error}"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }

    if (_wasListening &&
        !_speechService.isListening &&
        _speechService.lastWords.isNotEmpty) {
      _processText(_speechService.lastWords);
    }
    _wasListening = _speechService.isListening;
  }

  void _processText(String text) {
    final result = NlpEngine.parse(text);
    if (result.amount != null && result.amount! > 0) {
      final categoryService = Provider.of<CategoryService>(
        context,
        listen: false,
      );

      // Try to suggest category if not explicitly mentioned in voice
      String category =
          result.category ??
          categoryService.suggestCategory(result.description ?? '') ??
          'Food';

      final expense = Expense(
        amount: result.amount!,
        category: category,
        description: result.description ?? 'Voice Entry',
        date: result.date ?? DateTime.now(),
      );

      Provider.of<ExpenseService>(context, listen: false).addExpense(expense);

      // Also learn this mapping if it's a specific merchant/desc
      if (result.description != null) {
        categoryService.learnMapping(result.description!, category);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Quick Add: ${expense.description} - ₹${expense.amount.toStringAsFixed(0)}",
          ),
          backgroundColor: Colors.blue.shade800,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Could not understand expense amount."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          _currentIndexNotifier.value = index;
        },
        children: _screens,
      ),
      floatingActionButton: ValueListenableBuilder<int>(
        valueListenable: _currentIndexNotifier,
        builder: (context, index, child) {
          // Show FAB on all screens or just certain ones?
          // Let's show it only on Home and Management for now, or just keep it everywhere.
          return FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AIAssistantScreen(),
                ),
              );
            },
            backgroundColor: Colors.blue.shade800,
            child: const Icon(Icons.auto_awesome, color: Colors.white),
          );
        },
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _currentIndexNotifier,
        builder: (context, index, child) {
          return BottomNavigationBar(
            currentIndex: index,
            onTap: (newIndex) {
              _pageController.animateToPage(
                newIndex,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutQuad,
              );
            },
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.blue.shade800,
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.category_rounded),
                label: 'Categories',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.account_balance_rounded),
                label: 'Management',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.trending_up_rounded),
                label: 'Market',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          );
        },
      ),
    );
  }
}
