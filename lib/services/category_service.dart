import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category.dart';

class CategoryService extends ChangeNotifier {
  static const String boxName = 'categories';
  static const String mappingBoxName = 'category_mappings';

  late Box<Category> _box;
  late Box<String> _mappingBox;

  List<Category> get categories => _box.values.toList().cast<Category>();

  Future<void> init() async {
    _box = await Hive.openBox<Category>(boxName);
    _mappingBox = await Hive.openBox<String>(mappingBoxName);
    await _seedDefaultCategories();
    notifyListeners();
  }

  Future<void> _seedDefaultCategories() async {
    final defaults = [
      Category(
        name: 'Food',
        icon: 'restaurant',
        colorValue: Colors.deepOrange.toARGB32(),
      ),
      Category(
        name: 'Groceries',
        icon: 'local_grocery_store',
        colorValue: Colors.teal.toARGB32(),
      ),
      Category(
        name: 'Shopping',
        icon: 'shopping_bag',
        colorValue: Colors.cyan.toARGB32(),
      ),
      Category(
        name: 'Travel',
        icon: 'directions_bus',
        colorValue: Colors.blue.toARGB32(),
      ),
      Category(
        name: 'Bills',
        icon: 'receipt',
        colorValue: Colors.amber.toARGB32(),
      ),
      Category(
        name: 'Health',
        icon: 'medical_services',
        colorValue: Colors.redAccent.toARGB32(),
      ),
      Category(
        name: 'Entertainment',
        icon: 'movie',
        colorValue: Colors.deepPurple.toARGB32(),
      ),
      Category(
        name: 'Education',
        icon: 'school',
        colorValue: Colors.indigo.toARGB32(),
      ),
      Category(name: 'Rent', icon: 'home', colorValue: Colors.brown.toARGB32()),
      Category(
        name: 'Personal Care',
        icon: 'self_improvement',
        colorValue: Colors.pink.toARGB32(),
      ),
    ];

    final existingNames = categories.map((c) => c.name.toLowerCase()).toSet();

    for (var cat in defaults) {
      if (!existingNames.contains(cat.name.toLowerCase())) {
        await _box.add(cat);
      }
    }
  }

  // --- Auto-Categorization Logic ---

  /// Learns a new mapping from a description to a category.
  Future<void> learnMapping(String description, String categoryName) async {
    String cleanDesc = _cleanDescription(description);
    if (cleanDesc.length < 3) return;

    await _mappingBox.put(cleanDesc, categoryName);
    notifyListeners();
  }

  /// Suggests a category based on the description using learned patterns.
  String? suggestCategory(String description) {
    String cleanDesc = _cleanDescription(description);

    // 1. Direct match
    if (_mappingBox.containsKey(cleanDesc)) {
      return _mappingBox.get(cleanDesc);
    }

    // 2. Partial match (contains)
    for (var key in _mappingBox.keys) {
      if (cleanDesc.contains(key.toString())) {
        return _mappingBox.get(key);
      }
    }

    return null;
  }

  String _cleanDescription(String desc) {
    return desc
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ')
        .replaceAll(RegExp(r'\bat\b|\bfrom\b|\bfor\b'), '')
        .trim();
  }

  // --- Standard CRUD ---

  Future<void> addCategory(Category category) async {
    await _box.add(category);
    notifyListeners();
  }

  Future<void> deleteCategory(Category category) async {
    await category.delete();
    notifyListeners();
  }

  Category? findByName(String name) {
    try {
      return categories.firstWhere(
        (c) => c.name.toLowerCase() == name.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clearAllCategories() async {
    await _box.clear();
    await _mappingBox.clear();
    await _seedDefaultCategories();
    notifyListeners();
  }
}
