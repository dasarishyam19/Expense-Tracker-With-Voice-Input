import 'package:flutter/material.dart';
import 'budget_screen.dart';
import 'split_screen.dart';

class ManagementScreen extends StatefulWidget {
  const ManagementScreen({super.key});

  @override
  State<ManagementScreen> createState() => _ManagementScreenState();
}

class _ManagementScreenState extends State<ManagementScreen>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late TabController _tabController;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.teal.shade700,
          labelColor: Colors.teal.shade900,
          unselectedLabelColor: Colors.grey,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(
              text: "Budgets",
              icon: Icon(Icons.account_balance_wallet_rounded),
            ),
            Tab(text: "Shared Splits", icon: Icon(Icons.group_rounded)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [BudgetScreenContent(), SplitScreenContent()],
      ),
    );
  }
}

// We need to refactor the original screens to be "Content" widgets
// so they can be embedded without their own Scaffolds/AppBars if needed,
// OR we just wrap them as is if they handle it gracefully.
// For now, I'll refactor BudgetScreen and SplitScreen to expose their body.
