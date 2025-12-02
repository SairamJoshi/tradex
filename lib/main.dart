import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_page.dart';
import 'taxes_page.dart';
import 'investpage.dart';
import 'profile_page.dart';
import 'firebase_options.dart';
import 'home_page.dart';
import 'user_details_page.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:webview_flutter/webview_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const TradingApp());
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  Future<bool> _isProfileComplete(User user) async {
    try {
      final docRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      final doc = await docRef.get();

      final data = doc.data();
      if (data == null) return false;

      return (data['name'] ?? '').toString().isNotEmpty &&
          (data['dob'] ?? '').toString().isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TradeX',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = snapshot.data;
          if (user == null) {
            return AuthPage(onAuthenticated: () {});
          }

          return FutureBuilder<bool>(
            future: _isProfileComplete(user),
            builder: (context, profileSnapshot) {
              if (profileSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (profileSnapshot.data == true) {
                return const MainNavigation();
              } else {
                return const UserDetailsPage();
              }
            },
          );
        },
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    HomePage(),
    TradingBotPage(),
    const InvestPage(),
    const TaxesPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TradeX',
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            StreamBuilder<DocumentSnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(user?.uid)
                      .snapshots(),
              builder: (context, snapshot) {
                final name = snapshot.data?.get('name') ?? 'User';
                return Text(
                  'Hey, $name 👋',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
          ),
        ],
      ),
      endDrawer: Drawer(
        backgroundColor: const Color(0xFF1E1E2E),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            StreamBuilder<DocumentSnapshot>(
              stream:
                  FirebaseFirestore.instance
                      .collection('users')
                      .doc(FirebaseAuth.instance.currentUser?.uid)
                      .snapshots(),
              builder: (context, snapshot) {
                final data = snapshot.data?.data() as Map<String, dynamic>?;

                final imageUrl = data?['profileImageUrl'] as String? ?? '';
                final name = data?['name'] ?? 'User';

                return DrawerHeader(
                  decoration: const BoxDecoration(color: Color(0xFF2A2A3D)),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.white24,
                        backgroundImage:
                            imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                        child:
                            imageUrl.isEmpty
                                ? const Icon(
                                  Icons.person,
                                  size: 32,
                                  color: Colors.white70,
                                )
                                : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          name,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // ✅ NEW PROFILE PAGE OPTION
            ListTile(
              leading: const Icon(Icons.person, color: Colors.white),
              title: Text(
                'My Profile',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.help_outline, color: Colors.white),
              title: Text(
                'Help',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.white),
              title: Text(
                'Sign Out',
                style: GoogleFonts.poppins(color: Colors.white),
              ),
              onTap: () async {
                Navigator.pop(context);
                await FirebaseAuth.instance.signOut();
                if (!mounted) return;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => AuthPage(
                          onAuthenticated: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MainNavigation(),
                              ),
                            );
                          },
                        ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black87,
        selectedItemColor: Colors.blueAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.smart_toy), label: 'Bot'),
          BottomNavigationBarItem(
            icon: Icon(Icons.trending_up),
            label: 'Invest',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'Taxes',
          ),
        ],
      ),
    );
  }
}

// -------------------- HOME PAGE --------------------
// ✅ BotLog Model (unchanged)
class BotLog {
  final String botName;
  final String symbol;
  final String action;
  final String emoji;
  final double price;
  final int quantity;
  final double totalValue;
  final double profitLoss;

  BotLog({
    required this.botName,
    required this.symbol,
    required this.action,
    required this.emoji,
    required this.price,
    required this.quantity,
    required this.totalValue,
    required this.profitLoss,
  });
}

class TradingBotPage extends StatefulWidget {
  const TradingBotPage({super.key});

  @override
  _TradingBotPageState createState() => _TradingBotPageState();
}

class _TradingBotPageState extends State<TradingBotPage> {
  final bool _showMoreBots = false;
  List<BotLog> _botLogs = [];
  String? _lastLogTime;

  String selectedSymbol = "AAPL";
  WebViewController? _chartController;

  // ✅ Only 1 Bot Here (as requested)
  List<Map<String, dynamic>> activeBots = [
    {
      'id': 1,
      'name': 'Apple Growth Bot',
      'symbol': 'NSE:RELIANCE',
      'running': false, // default stopped
    },
  ];

  List<Map<String, dynamic>> moreBots = []; // Not used anymore but unchanged

  @override
  void initState() {
    super.initState();
    _loadInitialLogs();
    _loadChart();
    Timer.periodic(Duration(minutes: 5), (_) => _fetchNewLogs());
  }

  void _loadChart() {
    final url =
        "https://s.tradingview.com/widgetembed/?symbol=$selectedSymbol&interval=30&theme=dark&style=1&toolbarbg=222222&withdateranges=1&hidelegend=1&saveimage=0&hideideas=1";

    _chartController =
        WebViewController()
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadRequest(Uri.parse(url));

    setState(() {});
  }

  Future<void> _loadInitialLogs() async {
    try {
      final res = await http.get(
        Uri.parse(
          "https://clementina-unnecessitated-vapouringly.ngrok-free.dev/latest-logs",
        ),
      );
      print("🔍 Initial Response = ${res.body}");

      if (res.statusCode == 200) {
        List data = jsonDecode(res.body);

        List<BotLog> logs = data.map(_convertToBotLog).toList();

        setState(() {
          _botLogs = logs;
        });

        if (data.isNotEmpty) {
          _lastLogTime = data.first["created_at"];
          print("✅ Initial timestamp set: $_lastLogTime");
        }
      }
    } catch (e) {
      print("Initial Load Error: $e");
    }
  }

  Future<void> _fetchNewLogs() async {
    if (_lastLogTime == null) return;

    try {
      final url =
          "https://clementina-unnecessitated-vapouringly.ngrok-free.dev/new-logs?after=$_lastLogTime";
      final res = await http.get(Uri.parse(url));

      print("🆕 Fetching New Logs = ${res.body}");

      if (res.statusCode == 200) {
        List newData = jsonDecode(res.body);
        if (newData.isEmpty) return;

        setState(() {
          for (var trade in newData) {
            _botLogs.insert(0, _convertToBotLog(trade));
          }

          _lastLogTime = newData.last["created_at"];

          if (_botLogs.length > 10) {
            _botLogs = _botLogs.sublist(0, 10);
          }
        });
      }
    } catch (e) {
      print("New Logs Fetch Error: $e");
    }
  }

  BotLog _convertToBotLog(dynamic trade) {
    final action = (trade["stock_buy_sell"] ?? "").toUpperCase();
    return BotLog(
      botName: trade["symbol"] ?? "Bot",
      symbol: trade["symbol"] ?? "",
      action: action,
      emoji: action == "BUY" ? "📈" : "📉",
      price: (trade["stock_price"] ?? 0).toDouble(),
      quantity: trade["quantity"] ?? 0,
      totalValue:
          ((trade["stock_price"] ?? 0) * (trade["quantity"] ?? 1)).toDouble(),
      profitLoss:
          (trade["realized_PL"] ?? trade["unrealized_PL"] ?? 0).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A1A1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              SizedBox(height: 24),
              _activeBotsSection(), // ✅ THIS PART NOW SHOWS ONLY ONE BOT
              SizedBox(height: 24),
              _stockChartSection(),
              SizedBox(height: 24),
              _logsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() => Text(
    "Trading Bots",
    style: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.bold,
      color: Colors.white,
    ),
  );

  // ✅ MODIFIED — Shows ONLY ONE BOT + Start/Stop Button
  Widget _activeBotsSection() {
    final bot = activeBots.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Active Bot",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 16),
        _botCard(bot),
      ],
    );
  }

  // ✅ MODIFIED — REMOVED SYMBOL — SIMPLE START/STOP
  Widget _botCard(bot) => Container(
    margin: EdgeInsets.only(bottom: 12),
    padding: EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Color(0xFF2D2D3A),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              bot['name'],
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            SizedBox(height: 4),
            Text(bot['symbol'], style: TextStyle(color: Colors.grey)),
          ],
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor:
                bot['running'] ? Colors.redAccent : Colors.greenAccent,
          ),
          onPressed: () async {
            final url =
                bot['running']
                    ? "https://eidetic-nonsubtilely-dortha.ngrok-free.dev/stop-bot"
                    : "https://eidetic-nonsubtilely-dortha.ngrok-free.dev/start-bot";

            try {
              await http.post(Uri.parse(url));
              setState(() {
                bot['running'] = !bot['running'];
              });
            } catch (e) {
              print("Bot Control Error: $e");
            }
          },
          child: Text(
            bot['running'] ? "Stop Bot" : "Start Bot",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );

  // (No changes below this point)
  // ------------------------------

  Widget _stockChartSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "US Stock Chart",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Color(0xFF2D2D3A),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButton<String>(
            dropdownColor: Color(0xFF2D2D3A),
            value: selectedSymbol,
            icon: Icon(Icons.arrow_drop_down, color: Colors.white),
            items:
                ["AAPL", "TSLA", "AMZN", "GOOGL", "MSFT", "NVDA", "META"]
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s, style: TextStyle(color: Colors.white)),
                      ),
                    )
                    .toList(),
            onChanged: (value) {
              setState(() {
                selectedSymbol = value!;
              });
              _loadChart();
            },
          ),
        ),
        SizedBox(height: 16),
        Container(
          height: 350,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Color(0xFF2D2D3A),
          ),
          child:
              _chartController == null
                  ? Center(child: CircularProgressIndicator())
                  : WebViewWidget(controller: _chartController!),
        ),
      ],
    );
  }

  Widget _logsSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "Bot Activity Logs",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      SizedBox(height: 16),
      Container(
        height: 420,
        decoration: BoxDecoration(
          color: Color(0xFF2D2D3A),
          borderRadius: BorderRadius.circular(12),
        ),
        child:
            _botLogs.isEmpty
                ? Center(
                  child: Text(
                    "No logs yet",
                    style: TextStyle(color: Colors.grey),
                  ),
                )
                : ListView.separated(
                  itemCount: _botLogs.length,
                  separatorBuilder: (_, __) => Divider(color: Colors.grey),
                  itemBuilder: (_, i) => _logTile(_botLogs[i]),
                ),
      ),
    ],
  );

  Widget _logTile(BotLog log) {
    final isProfit = log.profitLoss >= 0;
    return ListTile(
      leading: Text(log.emoji, style: TextStyle(fontSize: 24)),
      title: Text(
        "${log.symbol} - ${log.action}",
        style: TextStyle(color: Colors.white),
      ),
      subtitle: Text(
        "Qty: ${log.quantity} | Price: \$${log.price.toStringAsFixed(2)}",
        style: TextStyle(color: Colors.grey),
      ),
      trailing: Text(
        "${isProfit ? '+' : ''}\$${log.profitLoss.toStringAsFixed(2)}",
        style: TextStyle(
          color: isProfit ? Colors.greenAccent : Colors.redAccent,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
