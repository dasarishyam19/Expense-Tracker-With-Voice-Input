# Voice Expense Tracker - Project Documentation

## Overview
Voice Expense Tracker is a premium Flutter mobile application designed to simplify personal finance management. Its standout feature is its voice-to-expense parsing, allowing users to add transactions simply by speaking. The app also includes market insights, an AI assistant, and robust budgeting tools.

## Key Features

### 🎙️ Voice-Based Expense Entry
- **Speech-to-Text**: High-accuracy voice recognition for adding expenses on the go.
- **NLP Parsing**: Advanced Natural Language Processing (NLP) to extract amounts, categories, and descriptions from voice input (e.g., "Spent 500 rupees on dinner last night").

### 📊 Financial Management
- **Expense Tracking**: View and manage all transactions with a sleek, intuitive UI.
- **Category Management**: Organize expenses into custom categories with icons and color coding.
- **Budgeting**: Set and monitor monthly budgets for different categories with visual progress indicators.
- **Split Expenses**: Manage group expenses and split bills effortlessly.

### 📈 Market Insights
- **Live Rates**: Real-time tracking of Gold (24K/1g), Silver (100g), Bitcoin (BTC), and Ethereum (ETH) prices in INR.
- **Refresh Capability**: Stay updated with the latest market trends with a single tap.

### 🤖 AI Expense Assistant
- **Interactive Chat**: A built-in AI assistant to help with budgeting tips, spending analysis, and general financial advice.
- **Smart Suggestions**: Get help with category organization and saving strategies.

### 🔒 Security & Privacy
- **Biometric Lock**: Secure your financial data with Fingerprint or Face ID.
- **Local Storage**: Data is stored locally on the device using Hive for maximum privacy and offline availability.

---

## Technical Stack

- **Framework**: [Flutter](https://flutter.dev/) (Dart)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **Data Persistence**: [Hive](https://pub.dev/packages/hive) (NOSQL Local Database)
- **UI Architecture**: Component-based with a focus on premium aesthetics and Material 3 design.
- **External APIs**:
  - [CoinGecko](https://www.coingecko.com/): For cryptocurrency rates.
  - [SpeechToText](https://pub.dev/packages/speech_to_text): For voice recognition.
- **Other Key Packages**:
  - `fl_chart`: For financial data visualization.
  - `intl`: For currency and date formatting.
  - `http`: For network requests.

---

## Project Structure

```text
lib/
├── models/         # Data models (Expense, Category, Budget, etc.)
├── screens/        # UI Screens (Home, Market, AI Assistant, etc.)
├── services/       # Business logic & APIs (ExpenseService, AIService, etc.)
├── utils/          # Utilities (NLP Engine, formatting helpers)
└── main.dart       # App entry point and service registration
```

---

## Getting Started

### Prerequisites
- Flutter SDK (^3.11.0)
- Android Studio / VS Code with Flutter extension
- An active Internet connection (for market data and AI updates)

### Setup & Run
1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   ```
2. **Install dependencies**:
   ```bash
   flutter pub get
   ```
3. **Run the app**:
   ```bash
   flutter run
   ```

---

## Future Roadmap
- [ ] Multi-currency support.
- [ ] Export reports (PDF/CSV).
- [ ] Cloud backup integration.
- [ ] Advanced AI spending predictions.
