import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/market_service.dart';
import 'package:intl/intl.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MarketService>(context, listen: false).fetchMarketData();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final marketService = Provider.of<MarketService>(context);
    final data = marketService.currentData;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Global Market",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => marketService.fetchMarketData(),
          ),
        ],
      ),
      body: marketService.isLoading
          ? const Center(child: CircularProgressIndicator())
          : (data == null
                ? const Center(child: Text("Unable to load market data"))
                : RepaintBoundary(
                    child: RefreshIndicator(
                      onRefresh: () => marketService.fetchMarketData(),
                      child: ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          _buildHeader(),
                          const SizedBox(height: 24),
                          _buildMarketCard(
                            "Gold (24K/1g)",
                            data.goldPrice,
                            Icons.workspace_premium,
                            Colors.orange.shade700,
                            "Metal",
                          ),
                          _buildMarketCard(
                            "Bitcoin (BTC)",
                            data.btcPrice,
                            Icons.currency_bitcoin,
                            Colors.orange,
                            "Crypto",
                          ),
                          _buildMarketCard(
                            "Ethereum (ETH)",
                            data.ethPrice,
                            Icons.diamond_outlined,
                            Colors.blue,
                            "Crypto",
                          ),
                          _buildMarketCard(
                            "Silver (100g)",
                            data.silverPrice,
                            Icons.architecture,
                            Colors.blueGrey,
                            "Metal",
                          ),
                        ],
                      ),
                    ),
                  )),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade900, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Market Overview",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Global rates in Indian Rupees (INR)",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketCard(
    String title,
    double price,
    IconData icon,
    Color color,
    String type,
  ) {
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? Colors.grey.shade900
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withAlpha(20),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  type,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            formatter.format(price),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
