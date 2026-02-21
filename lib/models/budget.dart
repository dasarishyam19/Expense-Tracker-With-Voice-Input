import 'package:hive/hive.dart';

part 'budget.g.dart';

@HiveType(typeId: 2)
class Budget extends HiveObject {
  @HiveField(0)
  final String category;

  @HiveField(1)
  final double limit;

  @HiveField(2)
  final bool isEnabled;

  Budget({required this.category, required this.limit, this.isEnabled = true});

  Budget copyWith({String? category, double? limit, bool? isEnabled}) {
    return Budget(
      category: category ?? this.category,
      limit: limit ?? this.limit,
      isEnabled: isEnabled ?? this.isEnabled,
    );
  }
}
