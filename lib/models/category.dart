import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'category.g.dart';

@HiveType(typeId: 1)
class Category extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String icon; // Icon name as string

  @HiveField(3)
  final int colorValue; // Color value as int

  Category({
    String? id,
    required this.name,
    required this.icon,
    required this.colorValue,
  }) : id = id ?? const Uuid().v4();
}
