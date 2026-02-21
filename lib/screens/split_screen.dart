import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/split_service.dart';
import '../models/group_expense.dart';
import 'add_split_sheet.dart';

class SplitScreenContent extends StatefulWidget {
  const SplitScreenContent({super.key});

  @override
  State<SplitScreenContent> createState() => _SplitScreenContentState();
}

class _SplitScreenContentState extends State<SplitScreenContent>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final splitService = Provider.of<SplitService>(context);
    final balances = splitService.getBalances();
    final participants = splitService.participants;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Split Bills',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.blue.shade900, Colors.blue.shade600],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.people_alt_rounded,
                        size: 48,
                        color: Colors.white70,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Easily manage shared expenses',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBalanceSummary(balances),
                  const SizedBox(height: 24),
                  const Text(
                    'Group Members',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final participant = participants[index];
              if (participant.id == 'me') return const SizedBox.shrink();

              final balance = balances[participant.id] ?? 0.0;
              return _buildParticipantCard(participant, balance);
            }, childCount: participants.length),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Text(
                'Recent Shared Expenses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final expense = splitService.expenses.reversed.toList()[index];
              return _buildExpenseCard(expense);
            }, childCount: splitService.expenses.length),
          ),
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const AddSplitSheet(),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Split Bill'),
        backgroundColor: Colors.blue.shade800,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildBalanceSummary(Map<String, double> balances) {
    double totalOwedToMe = 0;
    double totalIOwe = 0;

    balances.forEach((_, amount) {
      if (amount > 0) totalOwedToMe += amount;
      if (amount < 0) totalIOwe += amount.abs();
    });

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                const Text(
                  'You are owed',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${totalOwedToMe.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          Container(width: 1, height: 40, color: Colors.grey.withOpacity(0.2)),
          Expanded(
            child: Column(
              children: [
                const Text(
                  'You owe',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${totalIOwe.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantCard(Participant participant, double balance) {
    final statusColor = balance > 0
        ? Colors.green
        : (balance < 0 ? Colors.red : Colors.grey);
    final statusText = balance > 0
        ? 'owes you ₹${balance.abs().toStringAsFixed(0)}'
        : (balance < 0
              ? 'you owe ₹${balance.abs().toStringAsFixed(0)}'
              : 'settled');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Text(
            participant.name[0],
            style: TextStyle(color: Colors.blue.shade900),
          ),
        ),
        title: Text(
          participant.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          statusText,
          style: TextStyle(color: statusColor, fontSize: 13),
        ),
        trailing: balance != 0
            ? TextButton(
                onPressed: () {
                  Provider.of<SplitService>(
                    context,
                    listen: false,
                  ).settleWith(participant.id);
                },
                child: const Text('SETTLE'),
              )
            : null,
      ),
    );
  }

  Widget _buildExpenseCard(GroupExpense expense) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        title: Text(
          expense.description,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Paid by ${expense.payerId == 'me' ? 'You' : expense.payerId}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '₹${expense.amount.toStringAsFixed(0)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            if (expense.isSettled)
              const Text(
                'SETTLED',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
