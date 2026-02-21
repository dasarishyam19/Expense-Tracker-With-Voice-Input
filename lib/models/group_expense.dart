import 'package:hive/hive.dart';

part 'group_expense.g.dart';

@HiveType(typeId: 4)
class Participant extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  Participant({required this.id, required this.name});
}

@HiveType(typeId: 5)
class GroupExpense extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String description;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final String payerId; // ID of the person who paid

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final Map<String, double> splits; // ParticipantID -> Amount Owed

  @HiveField(6)
  final bool isSettled;

  GroupExpense({
    required this.id,
    required this.description,
    required this.amount,
    required this.payerId,
    required this.date,
    required this.splits,
    this.isSettled = false,
  });
}
