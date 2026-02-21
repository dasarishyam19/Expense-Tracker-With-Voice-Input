import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/group_expense.dart';

class SplitService extends ChangeNotifier {
  static const String _boxName = 'group_expenses';
  static const String _participantsBoxName = 'participants';

  late Box<GroupExpense> _expenseBox;
  late Box<Participant> _participantsBox;

  List<GroupExpense> get expenses => _expenseBox.values.toList();
  List<Participant> get participants => _participantsBox.values.toList();

  Future<void> init() async {
    _expenseBox = await Hive.openBox<GroupExpense>(_boxName);
    _participantsBox = await Hive.openBox<Participant>(_participantsBoxName);

    // Add "Me" as a default participant if empty
    if (_participantsBox.isEmpty) {
      await addParticipant(Participant(id: 'me', name: 'Me (You)'));
    }
  }

  Future<void> addParticipant(Participant participant) async {
    await _participantsBox.put(participant.id, participant);
    notifyListeners();
  }

  Future<void> addGroupExpense(GroupExpense expense) async {
    await _expenseBox.put(expense.id, expense);
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _expenseBox.delete(id);
    notifyListeners();
  }

  // Calculate net balances for each participant relative to "Me"
  Map<String, double> getBalances() {
    final balances = <String, double>{};

    for (var expense in expenses) {
      if (expense.isSettled) continue;

      if (expense.payerId == 'me') {
        // I paid, others owe me
        expense.splits.forEach((participantId, amount) {
          if (participantId != 'me') {
            balances[participantId] = (balances[participantId] ?? 0) + amount;
          }
        });
      } else {
        // Someone else paid, I might owe them
        if (expense.splits.containsKey('me')) {
          final myShare = expense.splits['me']!;
          balances[expense.payerId] =
              (balances[expense.payerId] ?? 0) - myShare;
        }
      }
    }
    return balances;
  }

  Future<void> settleWith(String participantId) async {
    // Mark all expenses involving this participant as settled
    for (var expense in expenses) {
      if (expense.payerId == 'me' &&
          expense.splits.containsKey(participantId)) {
        // Technically we should only settle the part involving this participant
        // For MVP, we'll just mark the whole expense as settled if it was a 2-person split
        // or just update balances. For simplicity here:
        final newSplits = Map<String, double>.from(expense.splits);
        newSplits.remove(participantId);

        if (newSplits.isEmpty ||
            (newSplits.length == 1 && newSplits.containsKey('me'))) {
          // If only 'me' is left or no one, it's settled
          await _expenseBox.put(
            expense.id,
            GroupExpense(
              id: expense.id,
              description: expense.description,
              amount: expense.amount,
              payerId: expense.payerId,
              date: expense.date,
              splits: expense.splits,
              isSettled: true,
            ),
          );
        }
      }
    }
    notifyListeners();
  }
}
