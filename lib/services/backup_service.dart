import 'dart:io';
import 'package:flutter/foundation.dart' hide Category;
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../models/expense.dart';
import '../models/category.dart' as model;
import '../models/budget.dart';

class BackupService {
  static const String csvHeader =
      'Type,ID_Name,Amount_Limit,Category,Description_Icon,Date_Color,Enabled\n';

  static Future<String?> exportData() async {
    try {
      final expenseBox = Hive.box<Expense>('expenses');
      final categoryBox = Hive.box<model.Category>('categories');
      final budgetBox = Hive.box<Budget>('budgets');

      StringBuffer csvBuffer = StringBuffer();
      csvBuffer.write(csvHeader);

      // Export Expenses
      for (var e in expenseBox.values) {
        csvBuffer.writeln(
          'EXPENSE,"${e.id}",${e.amount},"${e.category}","${e.description}","${e.date.toIso8601String()}",',
        );
      }

      // Export Categories
      for (var c in categoryBox.values) {
        csvBuffer.writeln(
          'CATEGORY,"${c.name}",,,"${c.icon}","${c.colorValue}",',
        );
      }

      // Export Budgets
      for (var b in budgetBox.values) {
        csvBuffer.writeln(
          'BUDGET,,${b.limit},"${b.category}",,,${b.isEnabled}',
        );
      }

      final directory = await getTemporaryDirectory();
      final fileName =
          'expense_tracker_backup_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.csv';
      final file = File('${directory.path}/$fileName');

      await file.writeAsString(csvBuffer.toString());

      await Share.shareXFiles([
        XFile(file.path),
      ], text: 'My Expense Tracker CSV Backup');

      return file.path;
    } catch (e) {
      debugPrint("CSV Backup Error: $e");
      return null;
    }
  }

  static Future<bool> importData() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );

      if (result != null) {
        File file = File(result.files.single.path!);
        List<String> lines = await file.readAsLines();

        if (lines.isEmpty || lines[0] != csvHeader.trim()) {
          throw Exception("Invalid or empty CSV backup file");
        }

        final expenseBox = Hive.box<Expense>('expenses');
        final categoryBox = Hive.box<model.Category>('categories');
        final budgetBox = Hive.box<Budget>('budgets');

        await expenseBox.clear();
        await categoryBox.clear();
        await budgetBox.clear();

        // Skip header
        for (int i = 1; i < lines.length; i++) {
          if (lines[i].trim().isEmpty) continue;

          // Simple CSV splitter (might need enhancement for quoted commas)
          List<String> parts = lines[i].split(',').map((p) {
            String clean = p.trim();
            if (clean.startsWith('"') && clean.endsWith('"')) {
              clean = clean.substring(1, clean.length - 1);
            }
            return clean;
          }).toList();

          String type = parts[0];

          if (type == 'EXPENSE') {
            await expenseBox.add(
              Expense(
                id: parts[1],
                amount: double.parse(parts[2]),
                category: parts[3],
                description: parts[4],
                date: DateTime.parse(parts[5]),
              ),
            );
          } else if (type == 'CATEGORY') {
            await categoryBox.add(
              model.Category(
                name: parts[1],
                icon: parts[4],
                colorValue: int.parse(parts[5]),
              ),
            );
          } else if (type == 'BUDGET') {
            await budgetBox.add(
              Budget(
                category: parts[3],
                limit: double.parse(parts[2]),
                isEnabled: parts[6].toLowerCase() == 'true',
              ),
            );
          }
        }

        return true;
      }
      return false;
    } catch (e) {
      debugPrint("CSV Import Error: $e");
      return false;
    }
  }
}
