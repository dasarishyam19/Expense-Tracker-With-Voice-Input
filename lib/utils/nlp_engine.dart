class NlpResult {
  final double? amount;
  final String? description;
  final String? category;
  final DateTime? date;
  final String? merchant;

  NlpResult({
    this.amount,
    this.description,
    this.category,
    this.date,
    this.merchant,
  });

  @override
  String toString() {
    return 'NlpResult(amount: $amount, description: $description, category: $category, date: $date, merchant: $merchant)';
  }
}

class NlpEngine {
  static final Map<String, List<String>> _categoryKeywords = {
    'Food': [
      'restaurant',
      'cafe',
      'dinner',
      'lunch',
      'breakfast',
      'pizza',
      'burger',
      'swiggy',
      'zomato',
      'starbucks',
      'biryani',
      'coffee',
      'tea',
    ],
    'Groceries': [
      'supermarket',
      'mart',
      'market',
      'milk',
      'vegetables',
      'fruits',
      'grocery',
      'blinkit',
      'zepto',
      'bigbasket',
      'apple',
      'apples',
      'banana',
      'fruit',
      'fruits',
      'veggies',
      'vegetable',
    ],
    'Travel': [
      'uber',
      'ola',
      'taxi',
      'rickshaw',
      'auto',
      'metro',
      'bus',
      'train',
      'flight',
      'petrol',
      'diesel',
      'fuel',
    ],
    'Bills': [
      'electricity',
      'water',
      'recharge',
      'wifi',
      'internet',
      'rent',
      'gas',
      'insurance',
      'subscription',
      'netflix',
      'amazon prime',
    ],
    'Shopping': [
      'shopping',
      'amazon',
      'flipkart',
      'myntra',
      'clothes',
      'shoes',
      'electronics',
      'mall',
      'zara',
      'h&m',
    ],
    'Health': [
      'hospital',
      'doctor',
      'medicine',
      'pharmacy',
      'gym',
      'workout',
      'yoga',
      'medical',
    ],
    'Education': [
      'books',
      'course',
      'fees',
      'tuition',
      'stationery',
      'udemy',
      'coursera',
    ],
    'Entertainment': [
      'movie',
      'pvr',
      'theatre',
      'game',
      'concert',
      'club',
      'pub',
      'party',
    ],
  };

  static NlpResult parse(String input) {
    if (input.isEmpty) return NlpResult();

    String lowerInput = input.toLowerCase();
    double? amount = _extractAmount(lowerInput);
    DateTime? date = _extractDate(lowerInput);
    String? merchant = _extractMerchant(lowerInput);
    String? category = _detectCategory(lowerInput);

    // Clean up description: Remove amount and date keywords
    String description = input;
    if (merchant != null) {
      description = merchant;
    } else {
      // Basic cleanup if no merchant detected
      description = input
          .replaceAll(RegExp(r'\d+'), '')
          .replaceAll(RegExp(r'\bat\b|\bfor\b'), '')
          .trim();
      if (description.length > 30) {
        description = "${description.substring(0, 30)}...";
      }
    }

    return NlpResult(
      amount: amount,
      description: description,
      category: category,
      date: date,
      merchant: merchant,
    );
  }

  static double? _extractAmount(String input) {
    // Matches numbers like 100, 100.50, ₹100, 100 rs
    final RegExp amountRegex = RegExp(
      r'(?:₹|rs\.?|inr)?\s?(\d+(?:\.\d{1,2})?)',
    );
    final match = amountRegex.firstMatch(input);
    if (match != null) {
      return double.tryParse(match.group(1) ?? '');
    }
    return null;
  }

  static DateTime? _extractDate(String input) {
    DateTime now = DateTime.now();
    if (input.contains('yesterday')) {
      return now.subtract(const Duration(days: 1));
    } else if (input.contains('today')) {
      return now;
    } else if (input.contains('day before yesterday')) {
      return now.subtract(const Duration(days: 2));
    }

    // Check for days of week
    List<String> days = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    for (int i = 0; i < days.length; i++) {
      if (input.contains(days[i])) {
        int todayWeekday = now.weekday; // 1 = Monday, 7 = Sunday
        int targetWeekday = i + 1;
        int diff = todayWeekday - targetWeekday;
        if (diff <= 0) diff += 7; // Go to previous week
        return now.subtract(Duration(days: diff));
      }
    }

    return now;
  }

  static String? _extractMerchant(String input) {
    // Look for "at [Merchant]" or "from [Merchant]" or "for [Merchant]" or "[Merchant] for [Amount]"
    final RegExp merchantRegex = RegExp(
      r'(?:at|from|to|for)\s+([a-zA-Z\s]+?)(?:\s+for|\s+at|\s+\d|$)',
    );
    final match = merchantRegex.firstMatch(input);
    if (match != null) {
      String name = match.group(1)!.trim();
      // Filter out common small words that aren't merchants
      if (name.length > 2 &&
          !['me', 'him', 'her', 'them', 'it'].contains(name.toLowerCase())) {
        return _capitalize(name);
      }
    }
    return null;
  }

  static String? _detectCategory(String input) {
    for (var entry in _categoryKeywords.entries) {
      for (var keyword in entry.value) {
        if (input.contains(keyword)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s
        .split(' ')
        .map(
          (word) =>
              word.isEmpty ? '' : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ');
  }
}
