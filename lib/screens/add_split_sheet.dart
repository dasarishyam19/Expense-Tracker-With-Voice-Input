import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../services/split_service.dart';
import '../models/group_expense.dart';

class AddSplitSheet extends StatefulWidget {
  const AddSplitSheet({super.key});

  @override
  State<AddSplitSheet> createState() => _AddSplitSheetState();
}

class _AddSplitSheetState extends State<AddSplitSheet> {
  final _descController = TextEditingController();
  final _amountController = TextEditingController();
  final _nameController = TextEditingController();

  final List<String> _selectedParticipants = ['me'];
  String _payerId = 'me';

  @override
  Widget build(BuildContext context) {
    final splitService = Provider.of<SplitService>(context);
    final participants = splitService.participants;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 24,
        left: 24,
        right: 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Add Shared Expense',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _descController,
              decoration: InputDecoration(
                labelText: 'What was it for?',
                prefixIcon: const Icon(Icons.description_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Amount (₹)',
                prefixIcon: const Icon(Icons.currency_rupee_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Who was there?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ...participants.map((p) {
                  final isSelected = _selectedParticipants.contains(p.id);
                  return FilterChip(
                    label: Text(p.name),
                    selected: isSelected,
                    onSelected: p.id == 'me'
                        ? null
                        : (selected) {
                            setState(() {
                              if (selected) {
                                _selectedParticipants.add(p.id);
                              } else {
                                _selectedParticipants.remove(p.id);
                              }
                            });
                          },
                  );
                }),
                ActionChip(
                  label: const Text('+ Add Person'),
                  onPressed: _showAddPersonDialog,
                  avatar: const Icon(Icons.add, size: 16),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Who paid?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _payerId,
              items: participants
                  .where((p) => _selectedParticipants.contains(p.id))
                  .map((p) {
                    return DropdownMenuItem(value: p.id, child: Text(p.name));
                  })
                  .toList(),
              onChanged: (val) => setState(() => _payerId = val!),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  'SAVE EXPENSE',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _showAddPersonDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Participant'),
        content: TextField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.isNotEmpty) {
                final service = Provider.of<SplitService>(
                  context,
                  listen: false,
                );
                final id = const Uuid().v4();
                service.addParticipant(
                  Participant(id: id, name: _nameController.text),
                );
                setState(() {
                  _selectedParticipants.add(id);
                });
                _nameController.clear();
                Navigator.pop(context);
              }
            },
            child: const Text('ADD'),
          ),
        ],
      ),
    );
  }

  void _saveExpense() {
    final desc = _descController.text;
    final amount = double.tryParse(_amountController.text) ?? 0;

    if (desc.isEmpty || amount <= 0 || _selectedParticipants.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please enter valid details and select at least 2 people.',
          ),
        ),
      );
      return;
    }

    final splitAmount = amount / _selectedParticipants.length;
    final Map<String, double> splits = {};
    for (var id in _selectedParticipants) {
      splits[id] = splitAmount;
    }

    final expense = GroupExpense(
      id: const Uuid().v4(),
      description: desc,
      amount: amount,
      payerId: _payerId,
      date: DateTime.now(),
      splits: splits,
    );

    Provider.of<SplitService>(context, listen: false).addGroupExpense(expense);
    Navigator.pop(context);
  }
}
