import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:http/http.dart' as http;
import 'portfolio.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final String alpacaKey = "PKPQ7GK9UKPBBUHYOFU5";
  final String alpacaSecret = "xWKDdyfs6gNtAelxDZNTDQcCMybgPyguczAAo3xk";

  late WebSocketChannel channel;

  final double totalValue = 15234.56;
  final double todaysPL = 213.45;
  final double investedAmount = 13000.00;

  List<Map<String, dynamic>> watchlist = [];

  @override
  void initState() {
    super.initState();
    _loadWatchlist();
  }

  Future<void> _loadWatchlist() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final snapshot =
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('watchlist')
            .get();

    final List<Map<String, dynamic>> loaded = [];

    for (var doc in snapshot.docs) {
      loaded.add({
        "name": doc["name"],
        "ticker": doc["ticker"],
        "price": (doc["price"] * 1.0),
        "change": 0.0,
      });
    }

    watchlist = loaded;

    for (var stock in watchlist) {
      final res = await http.get(
        Uri.parse(
          "https://data.alpaca.markets/v2/stocks/${stock["ticker"]}/trades/latest",
        ),
        headers: {
          "APCA-API-KEY-ID": alpacaKey,
          "APCA-API-SECRET-KEY": alpacaSecret,
        },
      );

      if (res.statusCode == 200) {
        final json = jsonDecode(res.body);
        stock["price"] = json["trade"]?["p"] ?? stock["price"];
      }
    }

    setState(() {});

    if (watchlist.isNotEmpty) {
      _connectWebSocket();
    }
  }

  void _connectWebSocket() {
    channel = WebSocketChannel.connect(
      Uri.parse('wss://stream.data.alpaca.markets/v2/iex'),
    );

    channel.sink.add(
      jsonEncode({"action": "auth", "key": alpacaKey, "secret": alpacaSecret}),
    );

    channel.sink.add(
      jsonEncode({
        "action": "subscribe",
        "trades": watchlist.map((e) => e["ticker"]).toList(),
      }),
    );

    channel.stream.listen((message) {
      print("STREAM: $message");
      final data = jsonDecode(message);

      if (data is List && data.isNotEmpty && data[0]["T"] == "t") {
        final symbol = data[0]["S"];
        final price = data[0]["p"];

        setState(() {
          for (var stock in watchlist) {
            if (stock["ticker"] == symbol) {
              stock["change"] =
                  ((price - stock["price"]) / stock["price"]) * 100;
              stock["price"] = price;
            }
          }
        });
      }
    });
  }

  Future<void> _searchAndAddStock() async {
    String symbol = "";
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF1E1E2E),
            title: const Text(
              "Search Stock",
              style: TextStyle(color: Colors.white),
            ),
            content: TextField(
              decoration: const InputDecoration(
                labelText: "Enter Ticker (e.g. AAPL)",
                labelStyle: TextStyle(color: Colors.white70),
              ),
              style: const TextStyle(color: Colors.white),
              onChanged: (value) => symbol = value.toUpperCase(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Cancel",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: () async {
                  if (symbol.isEmpty) return;

                  final res = await http.get(
                    Uri.parse(
                      "https://data.alpaca.markets/v2/stocks/$symbol/trades/latest",
                    ),
                    headers: {
                      "APCA-API-KEY-ID": alpacaKey,
                      "APCA-API-SECRET-KEY": alpacaSecret,
                    },
                  );

                  Navigator.pop(context);

                  if (res.statusCode == 200) {
                    final json = jsonDecode(res.body);
                    final price = json["trade"]?["p"] ?? 0;

                    final uid = FirebaseAuth.instance.currentUser!.uid;

                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        .collection('watchlist')
                        .doc(symbol)
                        .set({
                          "name": symbol,
                          "ticker": symbol,
                          "price": price,
                        });

                    setState(() {
                      watchlist.add({
                        "name": symbol,
                        "ticker": symbol,
                        "price": price,
                        "change": 0.0,
                      });
                    });

                    // ✅ FIX: Start WebSocket if this is the FIRST stock
                    if (watchlist.length == 1) {
                      _connectWebSocket();
                    } else {
                      channel.sink.add(
                        jsonEncode({
                          "action": "subscribe",
                          "trades": [symbol],
                        }),
                      );
                    }
                  }
                },
                child: const Text("Add"),
              ),
            ],
          ),
    );
  }

  void _removeStock(Map<String, dynamic> stock) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('watchlist')
        .doc(stock["ticker"])
        .delete();

    setState(() => watchlist.remove(stock));

    if (watchlist.isNotEmpty) {
      channel.sink.add(
        jsonEncode({
          "action": "unsubscribe",
          "trades": [stock["ticker"]],
        }),
      );
    }
  }

  @override
  void dispose() {
    if (watchlist.isNotEmpty) channel.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPortfolioCard(context),
          const SizedBox(height: 24),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Watchlist",
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.search, color: Colors.blueAccent),
                onPressed: _searchAndAddStock,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Column(
            children:
                watchlist.map((stock) => _buildWatchlistTile(stock)).toList(),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildPortfolioCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PortfolioPage()),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: const Color(0xFF1E1E2E),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Portfolio Summary",
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Total Value", style: _labelStyle()),
                  Text(
                    "\$${totalValue.toStringAsFixed(2)}",
                    style: _valueStyle(),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Today's P&L", style: _labelStyle()),
                  Text(
                    "+\$${todaysPL.toStringAsFixed(2)}",
                    style: _valueStyle(color: Colors.greenAccent),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Invested Amount", style: _labelStyle()),
                  Text(
                    "\$${investedAmount.toStringAsFixed(2)}",
                    style: _valueStyle(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWatchlistTile(Map<String, dynamic> stock) {
    bool isUp = stock["change"] >= 0;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A3D),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isUp ? Colors.green : Colors.red,
            radius: 6,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stock["name"],
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  stock["ticker"],
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "\$${stock["price"].toStringAsFixed(2)}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                "${isUp ? "+" : ""}${stock["change"].toStringAsFixed(2)}%",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: isUp ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
            onPressed: () => _removeStock(stock),
          ),
        ],
      ),
    );
  }

  TextStyle _labelStyle() =>
      GoogleFonts.poppins(fontSize: 14, color: Colors.white70);

  TextStyle _valueStyle({Color color = Colors.white}) => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: color,
  );
}
