import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';
import '../services/category_service.dart';
import '../services/speech_service.dart';
import '../utils/nlp_engine.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  AddExpenseScreenState createState() => AddExpenseScreenState();
}

class AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  late String _category;
  late DateTime _selectedDate;
  bool _isManualCategory = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: widget.expense?.amount.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.expense?.description ?? '',
    );
    _category = widget.expense?.category ?? 'Food';
    _selectedDate = widget.expense?.date ?? DateTime.now();
    _isManualCategory = widget.expense != null;

    _descriptionController.addListener(_onDescriptionChanged);
  }

  @override
  void dispose() {
    _descriptionController.removeListener(_onDescriptionChanged);
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _onDescriptionChanged() {
    if (_isManualCategory) return;

    final categoryService = Provider.of<CategoryService>(
      context,
      listen: false,
    );
    final suggestion = categoryService.suggestCategory(
      _descriptionController.text,
    );

    if (suggestion != null && suggestion != _category) {
      setState(() {
        _category = suggestion;
      });
    }
  }

  void _startVoiceInput() async {
    final speechService = Provider.of<SpeechService>(context, listen: false);

    bool initialized = await speechService.init();
    if (!initialized) return;

    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<SpeechService>(
          builder: (context, speech, _) {
            final nlpResult = NlpEngine.parse(speech.lastWords);

            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    speech.isListening ? "Listening..." : "Smart Review",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      speech.lastWords.isEmpty
                          ? "Say something like 'Biryani at Paradise for 180 yesterday'..."
                          : speech.lastWords,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  if (!speech.isListening && speech.lastWords.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      "Extracted Details:",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildExtractedField(
                      "Amount",
                      "₹${nlpResult.amount ?? '?'}",
                      Icons.currency_rupee,
                    ),
                    _buildExtractedField(
                      "Description",
                      nlpResult.description ?? '?',
                      Icons.description,
                    ),
                    _buildExtractedField(
                      "Category",
                      nlpResult.category ?? '?',
                      Icons.category,
                    ),
                    _buildExtractedField(
                      "Date",
                      DateFormat(
                        'd MMM yyyy',
                      ).format(nlpResult.date ?? DateTime.now()),
                      Icons.calendar_today,
                    ),
                  ],
                  const SizedBox(height: 32),
                  if (speech.isListening)
                    const CircularProgressIndicator()
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text("Cancel"),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: speech.lastWords.isEmpty
                                ? null
                                : () {
                                    Navigator.pop(context);
                                    _applyNlpResult(nlpResult);
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade800,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text("Confirm & Autofill"),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );

    speechService.startListening((words) {
      // Handled by Consumer in dialog
    });
  }

  void _applyNlpResult(NlpResult result) {
    setState(() {
      _isManualCategory = false; // Allow auto-replace if NLP found a better one
      if (result.amount != null) {
        _amountController.text = result.amount.toString();
      }
      if (result.description != null) {
        _descriptionController.text = result.description!;
      }
      if (result.category != null) {
        _category = result.resultCategoryValue(context);
      } else {
        // Try suggestion if NLP didn't find one
        final suggested = Provider.of<CategoryService>(
          context,
          listen: false,
        ).suggestCategory(_descriptionController.text);
        if (suggested != null) _category = suggested;
      }
      if (result.date != null) {
        _selectedDate = result.date!;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Details autofilled from voice!")),
    );
  }

  Widget _buildExtractedField(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blue.shade700),
          const SizedBox(width: 8),
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(
            value,
            style: TextStyle(
              color: Colors.blue.shade900,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveExpense() async {
    if (_formKey.currentState!.validate()) {
      final amount = double.parse(_amountController.text);
      final description = _descriptionController.text;

      final expense = Expense(
        id: widget.expense?.id,
        amount: amount,
        category: _category,
        description: description,
        date: _selectedDate,
      );

      final expenseService = Provider.of<ExpenseService>(
        context,
        listen: false,
      );
      final categoryService = Provider.of<CategoryService>(
        context,
        listen: false,
      );

      // Learn categorization pattern
      await categoryService.learnMapping(description, _category);

      await expenseService.addExpense(expense);

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<CategoryService>(context).categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.expense == null ? 'Add Expense' : 'Edit Expense'),
        actions: [
          IconButton(
            icon: const Icon(Icons.mic),
            onPressed: _startVoiceInput,
            tooltip: "Smart Voice Input",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₹ ',
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Please enter an amount';
                  if (double.tryParse(value) == null)
                    return 'Please enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: categories.any((c) => c.name == _category)
                    ? _category
                    : (categories.isNotEmpty ? categories.first.name : 'Food'),
                decoration: const InputDecoration(labelText: 'Category'),
                items: categories
                    .map(
                      (c) =>
                          DropdownMenuItem(value: c.name, child: Text(c.name)),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _category = value!;
                    _isManualCategory =
                        true; // Don't auto-override user's manual choice
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g. Starbucks Coffee',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty)
                    return 'Please enter a description';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) setState(() => _selectedDate = date);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, color: Colors.blue),
                      const SizedBox(width: 16),
                      Text(
                        'Date: ${DateFormat('EEE, d MMM yyyy').format(_selectedDate)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade800,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'SAVE EXPENSE',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension NlpResultExt on NlpResult {
  String resultCategoryValue(BuildContext context) {
    final categories = Provider.of<CategoryService>(
      context,
      listen: false,
    ).categories;
    if (category != null && categories.any((c) => c.name == category)) {
      return category!;
    }
    return categories.isNotEmpty ? categories.first.name : 'Food';
  }
}
