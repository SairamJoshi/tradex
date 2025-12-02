// portfolio_page.dart
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PortfolioPage extends StatefulWidget {
  const PortfolioPage({super.key});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final User? user = FirebaseAuth.instance.currentUser;

  // Theme colors (Neo Dark)
  static const Color _bg = Color(0xFF121212);
  static const Color _card = Color(0xFF1E1E2E);
  static const Color _accentA = Color(0xFF9440FB);
  static const Color _accentB = Colors.blueAccent;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ---------- Top summary stream ----------
  Widget _buildSummaryCard() {
    return StreamBuilder<DocumentSnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('portfolios')
              .doc(user?.uid)
              .snapshots(),
      builder: (context, snap) {
        double totalValue = 0;
        double invested = 0;
        double dayChange = 0;

        if (snap.hasData && snap.data!.exists) {
          final data = snap.data!.data() as Map<String, dynamic>;
          totalValue = (data['totalValue'] ?? 0).toDouble();
          invested = (data['invested'] ?? 0).toDouble();
          dayChange = (data['dayChange'] ?? 0).toDouble();
        }

        final gain = totalValue - invested;
        final gainPercent = invested == 0 ? 0.0 : (gain / invested) * 100;
        final isPositive = gain >= 0;

        return Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [_accentA, _accentB],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: _accentB.withOpacity(0.18),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              // Left: totals
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Total Portfolio Value",
                      style: GoogleFonts.poppins(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${totalValue.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isPositive
                                    ? Colors.green.withOpacity(0.18)
                                    : Colors.red.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isPositive
                                    ? Icons.trending_up
                                    : Icons.trending_down,
                                color:
                                    isPositive
                                        ? Colors.greenAccent
                                        : Colors.redAccent,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${isPositive ? '+' : ''}\$${gain.toStringAsFixed(2)}',
                                style: GoogleFonts.poppins(
                                  color:
                                      isPositive
                                          ? Colors.greenAccent
                                          : Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${gainPercent.isFinite ? gainPercent.toStringAsFixed(2) : "0.00"}%',
                          style: GoogleFonts.poppins(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Right: small sparkline / day change
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Today's Change",
                    style: GoogleFonts.poppins(color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: _card,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${dayChange >= 0 ? '+' : ''}\$${dayChange.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(
                            color:
                                dayChange >= 0
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "vs yesterday",
                          style: GoogleFonts.poppins(
                            color: Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------- Performance chart (sample interactive) ----------
  Widget _buildPerformanceChart() {
    // sample spots; in real app you can stream from firestore
    final spots = [
      FlSpot(0, 3),
      FlSpot(1, 3.6),
      FlSpot(2, 3.4),
      FlSpot(3, 4.2),
      FlSpot(4, 4.8),
      FlSpot(5, 5.4),
      FlSpot(6, 5.0),
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Performance",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              _periodSelector(),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 6,
                minY: 2.5,
                maxY: 6,
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    gradient: const LinearGradient(
                      colors: [_accentB, _accentA],
                    ),
                    spots: spots,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          _accentB.withOpacity(0.3),
                          _accentA.withOpacity(0.12),
                        ],
                      ),
                    ),
                    barWidth: 3,
                  ),
                ],
                gridData: FlGridData(
                  show: true,
                  getDrawingHorizontalLine:
                      (_) => FlLine(color: Colors.white10),
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, meta) {
                        const style = TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        );
                        final labels = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        final idx = v.toInt();
                        if (idx >= 0 && idx < labels.length)
                          return Text(labels[idx], style: style);
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (v, meta) {
                        return Text(
                          '\$${v.toInt()}k',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodSelector() {
    return Container(
      decoration: BoxDecoration(
        color: _bg.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          _periodChip("1W", active: true),
          const SizedBox(width: 6),
          _periodChip("1M"),
          const SizedBox(width: 6),
          _periodChip("1Y"),
        ],
      ),
    );
  }

  Widget _periodChip(String text, {bool active = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? _accentA.withOpacity(0.16) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12),
      ),
    );
  }

  // ---------- Tabs ----------
  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          gradient: const LinearGradient(colors: [_accentA, _accentB]),
          borderRadius: BorderRadius.circular(8),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white60,
        tabs: const [
          Tab(text: 'Holdings'),
          Tab(text: 'Orders'),
          Tab(text: 'History'),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    return SliverFillRemaining(
      child: TabBarView(
        controller: _tabController,
        children: [_buildHoldingsTab(), _buildOrdersTab(), _buildHistoryTab()],
      ),
    );
  }

  // ---------- Holdings Tab ----------
  Widget _buildHoldingsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('portfolios')
              .doc(user?.uid)
              .collection('holdings')
              .orderBy('value', descending: true)
              .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty)
          return _emptyState(
            'No holdings yet',
            'Tap "Add Position" to create one.',
          );

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, idx) {
            final doc = docs[idx];
            final data = doc.data() as Map<String, dynamic>;
            return _holdingCard(doc.id, data);
          },
        );
      },
    );
  }

  Widget _holdingCard(String docId, Map<String, dynamic> h) {
    final symbol = (h['symbol'] ?? 'N/A').toString();
    final quantity = (h['quantity'] ?? 0).toDouble();
    final avg = (h['avgPrice'] ?? 0).toDouble();
    final price = (h['currentPrice'] ?? 0).toDouble();
    final value = quantity * price;
    final pnl = (price - avg) * quantity;
    final pnlPct = avg > 0 ? (price - avg) / avg * 100 : 0;
    final positive = pnl >= 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _accentB.withOpacity(0.2),
                      _accentA.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    symbol.substring(0, min(3, symbol.length)).toUpperCase(),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      symbol,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${quantity.toStringAsFixed(2)} shares • Avg \$${avg.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '\$${value.toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          positive
                              ? Colors.green.withOpacity(0.16)
                              : Colors.red.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${positive ? '+' : ''}${pnlPct.toStringAsFixed(2)}%',
                      style: GoogleFonts.poppins(
                        color: positive ? Colors.greenAccent : Colors.redAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _infoCol('Current', '\$${price.toStringAsFixed(2)}'),
              ),
              Expanded(
                child: _infoCol(
                  'P/L',
                  '${positive ? '+' : ''}\$${pnl.toStringAsFixed(2)}',
                  valueColor: positive ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
              IconButton(
                onPressed: () => _showEditHoldingDialog(docId, h),
                icon: const Icon(Icons.edit, color: Colors.white70),
                tooltip: 'Edit holding',
              ),
              IconButton(
                onPressed: () => _confirmDeleteHolding(docId),
                icon: const Icon(Icons.delete_outline, color: Colors.white70),
                tooltip: 'Delete holding',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoCol(String label, String value, {Color? valueColor}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: valueColor ?? Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Future<void> _showEditHoldingDialog(
    String docId,
    Map<String, dynamic> data,
  ) async {
    final qtyC = TextEditingController(
      text: (data['quantity'] ?? 0).toString(),
    );
    final priceC = TextEditingController(
      text: (data['currentPrice'] ?? 0).toString(),
    );

    await showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: _card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: Text(
              'Edit Holding',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: qtyC,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Quantity',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
                TextField(
                  controller: priceC,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Current Price',
                    labelStyle: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  final newQty = double.tryParse(qtyC.text) ?? 0;
                  final newPrice = double.tryParse(priceC.text) ?? 0;
                  final ref = FirebaseFirestore.instance
                      .collection('portfolios')
                      .doc(user?.uid)
                      .collection('holdings')
                      .doc(docId);
                  await ref.update({
                    'quantity': newQty,
                    'currentPrice': newPrice,
                    'value': newQty * newPrice,
                  });
                  if (mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Holding updated'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: _accentB),
                child: Text('Save', style: GoogleFonts.poppins()),
              ),
            ],
          ),
    );
  }

  Future<void> _confirmDeleteHolding(String docId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: _card,
            title: Text(
              'Delete Holding',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
            content: Text(
              'Delete this holding permanently?',
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                ),
                child: Text('Delete', style: GoogleFonts.poppins()),
              ),
            ],
          ),
    );
    if (ok == true) {
      await FirebaseFirestore.instance
          .collection('portfolios')
          .doc(user?.uid)
          .collection('holdings')
          .doc(docId)
          .delete();
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Holding deleted'),
            backgroundColor: Colors.redAccent,
          ),
        );
    }
  }

  // ---------- Orders Tab ----------
  Widget _buildOrdersTab() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('portfolios')
              .doc(user?.uid)
              .collection('orders')
              .orderBy('timestamp', descending: true)
              .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting)
          return const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          );
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty)
          return _emptyState('No orders', 'Orders you place will appear here');
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, idx) {
            final d = docs[idx].data() as Map<String, dynamic>;
            return _orderCard(d);
          },
        );
      },
    );
  }

  Widget _orderCard(Map<String, dynamic> o) {
    final sym = o['symbol'] ?? 'N/A';
    final type = (o['type'] ?? 'BUY').toString();
    final qty = (o['quantity'] ?? 0).toDouble();
    final price = (o['price'] ?? 0).toDouble();
    final status = (o['status'] ?? 'PENDING').toString();
    final ts = o['timestamp'] as Timestamp?;
    final color =
        status == 'EXECUTED'
            ? Colors.greenAccent
            : (status == 'CANCELLED' ? Colors.redAccent : Colors.orangeAccent);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$type • ${sym.toString().toUpperCase()}',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${qty.toStringAsFixed(2)} @ \$${price.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(color: Colors.white60),
              ),
              if (ts != null)
                Text(
                  _formatDate(ts),
                  style: GoogleFonts.poppins(
                    color: Colors.white38,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(status, style: GoogleFonts.poppins(color: color)),
          ),
        ],
      ),
    );
  }

  // ---------- History Tab ----------
  Widget _buildHistoryTab() {
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('portfolios')
              .doc(user?.uid)
              .collection('transactions')
              .orderBy('timestamp', descending: true)
              .snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting)
          return const Center(
            child: CircularProgressIndicator(color: Colors.blueAccent),
          );
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty)
          return _emptyState(
            'No history',
            'Your transaction history will appear here',
          );
        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: docs.length,
          itemBuilder: (context, idx) {
            final t = docs[idx].data() as Map<String, dynamic>;
            return _transactionCard(t);
          },
        );
      },
    );
  }

  Widget _transactionCard(Map<String, dynamic> tx) {
    final sym = tx['symbol'] ?? 'N/A';
    final type = (tx['type'] ?? 'BUY').toString();
    final qty = (tx['quantity'] ?? 0).toDouble();
    final price = (tx['price'] ?? 0).toDouble();
    final ts = tx['timestamp'] as Timestamp?;
    final isBuy = type.toUpperCase() == 'BUY';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color:
                      isBuy
                          ? Colors.green.withOpacity(0.14)
                          : Colors.red.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isBuy ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isBuy ? Colors.greenAccent : Colors.redAccent,
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$type • $sym',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (ts != null)
                    Text(
                      _formatDate(ts),
                      style: GoogleFonts.poppins(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '\$${(qty * price).toStringAsFixed(2)}',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${qty.toStringAsFixed(2)} @ \$${price.toStringAsFixed(2)}',
                style: GoogleFonts.poppins(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Add Position (bottom sheet) ----------
  void _showAddPositionDialog() {
    final symbolC = TextEditingController();
    final quantityC = TextEditingController();
    final priceC = TextEditingController();
    String orderType = 'BUY';

    showModalBottomSheet(
      context: context,
      backgroundColor: _card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModal) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Add New Position',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _opButton(
                              'BUY',
                              orderType == 'BUY',
                              () => setModal(() => orderType = 'BUY'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _opButton(
                              'SELL',
                              orderType == 'SELL',
                              () => setModal(() => orderType = 'SELL'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _inputField(symbolC, 'Symbol', Icons.currency_exchange),
                      const SizedBox(height: 10),
                      _inputField(
                        quantityC,
                        'Quantity',
                        Icons.numbers,
                        keyboard: TextInputType.number,
                      ),
                      const SizedBox(height: 10),
                      _inputField(
                        priceC,
                        'Price',
                        Icons.attach_money,
                        keyboard: TextInputType.number,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final symbol = symbolC.text.trim().toUpperCase();
                            final qty = double.tryParse(quantityC.text) ?? 0;
                            final price = double.tryParse(priceC.text) ?? 0;
                            if (symbol.isEmpty || qty <= 0 || price <= 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please fill valid values'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                              return;
                            }

                            final ordersRef = FirebaseFirestore.instance
                                .collection('portfolios')
                                .doc(user?.uid)
                                .collection('orders');
                            final txRef = FirebaseFirestore.instance
                                .collection('portfolios')
                                .doc(user?.uid)
                                .collection('transactions');
                            final holdingsRef = FirebaseFirestore.instance
                                .collection('portfolios')
                                .doc(user?.uid)
                                .collection('holdings');

                            // add order & transaction
                            await ordersRef.add({
                              'symbol': symbol,
                              'type': orderType,
                              'quantity': qty,
                              'price': price,
                              'status': 'EXECUTED',
                              'timestamp': Timestamp.now(),
                            });
                            await txRef.add({
                              'symbol': symbol,
                              'type': orderType,
                              'quantity': qty,
                              'price': price,
                              'timestamp': Timestamp.now(),
                            });

                            // update holdings
                            final existing =
                                await holdingsRef
                                    .where('symbol', isEqualTo: symbol)
                                    .limit(1)
                                    .get();
                            if (existing.docs.isEmpty) {
                              await holdingsRef.add({
                                'symbol': symbol,
                                'quantity': orderType == 'BUY' ? qty : -qty,
                                'avgPrice': price,
                                'currentPrice': price,
                                'value': qty * price,
                              });
                            } else {
                              final doc = existing.docs.first;
                              final data = doc.data();
                              final curQty = (data['quantity'] ?? 0).toDouble();
                              final curAvg = (data['avgPrice'] ?? 0).toDouble();
                              if (orderType == 'BUY') {
                                final newQty = curQty + qty;
                                final newAvg =
                                    (curQty * curAvg + qty * price) /
                                    (newQty == 0 ? 1 : newQty);
                                await doc.reference.update({
                                  'quantity': newQty,
                                  'avgPrice': newAvg,
                                  'currentPrice': price,
                                  'value': newQty * price,
                                });
                              } else {
                                final newQty = curQty - qty;
                                await doc.reference.update({
                                  'quantity': newQty,
                                  'currentPrice': price,
                                  'value': newQty * price,
                                });
                              }
                            }

                            // update portfolio totals (optional)
                            final portfolioDoc = FirebaseFirestore.instance
                                .collection('portfolios')
                                .doc(user?.uid);
                            final snap = await portfolioDoc.get();
                            if (snap.exists) {
                              final data = snap.data()!;
                              final prevInvested =
                                  (data['invested'] ?? 0).toDouble();
                              final prevTotal =
                                  (data['totalValue'] ?? 0).toDouble();
                              final newInvested =
                                  prevInvested +
                                  (orderType == 'BUY' ? (qty * price) : 0);
                              final newTotal =
                                  prevTotal +
                                  (orderType == 'BUY'
                                      ? (qty * price)
                                      : 0); // simplistic
                              await portfolioDoc.update({
                                'invested': newInvested,
                                'totalValue': newTotal,
                              });
                            } else {
                              await portfolioDoc.set({
                                'invested':
                                    (orderType == 'BUY' ? (qty * price) : 0),
                                'totalValue': (qty * price),
                                'dayChange': 0,
                              });
                            }

                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '$orderType $symbol • ${qty.toStringAsFixed(2)} @ \$${price.toStringAsFixed(2)}',
                                  ),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _accentB,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Place Order',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _opButton(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? _accentA.withOpacity(0.16) : Colors.white12,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(
    TextEditingController c,
    String label,
    IconData icon, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: c,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: Colors.white60),
        filled: true,
        fillColor: Colors.white.withOpacity(0.02),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  // ---------- Utilities ----------
  Widget _emptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white12,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inbox_outlined,
                size: 50,
                color: Colors.white.withOpacity(0.3),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(color: Colors.white60),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(Timestamp t) {
    final d = t.toDate();
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(Timestamp t) {
    final d = t.toDate();
    final now = DateTime.now();
    final diff = now.difference(d);
    if (diff.inDays == 0) return 'Today ${_formatTime(t)}';
    if (diff.inDays == 1) return 'Yesterday ${_formatTime(t)}';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${d.day}/${d.month}/${d.year}';
  }

  // ---------- AI INSIGHTS (local sample) ----------
  Widget _aiInsightsCard() {
    // Simple sample insight: diversification suggestion based on holdings distribution
    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('portfolios')
              .doc(user?.uid)
              .collection('holdings')
              .snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];
        final assetCount = docs.length;
        String insight;
        if (assetCount == 0) {
          insight = 'Start building your portfolio — add your first holding.';
        } else if (assetCount < 3)
          insight = 'Consider adding more assets to diversify risk.';
        else
          insight =
              'Nice — your portfolio looks diversified. Review rebalancing every quarter.';

        // random sample tip
        final tips = [
          'Consider increasing SIP contributions to mutual funds.',
          'Watch high-volatility assets and set stop-losses.',
          'Rebalance if any single asset >40% of portfolio.',
          'Take profits on assets that grew >30% in last 6 months.',
        ];
        final randomTip = tips[Random().nextInt(tips.length)];

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _accentB.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.lightbulb_outline,
                  color: Colors.amberAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Insights',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      insight,
                      style: GoogleFonts.poppins(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      randomTip,
                      style: GoogleFonts.poppins(
                        color: Colors.white60,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------- Scaffold ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPositionDialog,
        backgroundColor: _accentB,
        icon: const Icon(Icons.add),
        label: Text(
          'Add Position',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 140,
            backgroundColor: _bg,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_accentA.withOpacity(0.16), _bg],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 18),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'Portfolio',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Algorithmic Trading System',
                              style: GoogleFonts.poppins(color: Colors.white60),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white12,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.notifications_outlined,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // CONTENT
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildSummaryCard(),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0),
                  child: _buildPerformanceChart(),
                ),
                const SizedBox(height: 10),
                _buildTabBar(),
                const SizedBox(height: 8),
                _aiInsightsCard(),
                const SizedBox(height: 6),
              ],
            ),
          ),

          // Tabs content
          _buildTabContent(),
        ],
      ),
    );
  }
}
