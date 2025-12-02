import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';

class TaxesPage extends StatefulWidget {
  const TaxesPage({super.key});

  @override
  State<TaxesPage> createState() => _TaxesPageState();
}

class _TaxesPageState extends State<TaxesPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final ScrollController _scrollController = ScrollController(); // scroll controller
  final GlobalKey _pieChartKey = GlobalKey(); // 👈 pie chart section key

  bool hasInsurance = false;
  bool hasHealthInsurance = false;
  bool hasHomeLoan = false;
  bool hasEducationLoan = false;
  bool donates = false;

  String _result = '';
  double _tax = 0;
  double _deductions = 0;
  double _netIncome = 0;
  double _income = 0;

  double calculateTax(double income, double deductions) {
    double taxableIncome = max(0, income - deductions);
    double tax = 0;

    if (taxableIncome <= 300000) {
      tax = 0;
    } else if (taxableIncome <= 600000) {
      tax = (taxableIncome - 300000) * 0.05;
    } else if (taxableIncome <= 900000) {
      tax = 15000 + (taxableIncome - 600000) * 0.10;
    } else if (taxableIncome <= 1200000) {
      tax = 45000 + (taxableIncome - 900000) * 0.15;
    } else if (taxableIncome <= 1500000) {
      tax = 90000 + (taxableIncome - 1200000) * 0.20;
    } else {
      tax = 150000 + (taxableIncome - 1500000) * 0.30;
    }

    if (taxableIncome <= 700000) tax = 0;

    tax += tax * 0.04;
    return tax;
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    double income = double.parse(_incomeController.text);
    double deductions = 0;
    String suggestions = "";

    if (hasInsurance) {
      deductions += 150000;
      suggestions +=
          "💡 You can claim up to ₹1,50,000 for life insurance, ELSS, or PPF under Section 80C.\n\n";
    }
    if (hasHealthInsurance) {
      deductions += 25000;
      suggestions +=
          "💡 You can save up to ₹25,000 on health insurance premiums under Section 80D.\n\n";
    }
    if (hasHomeLoan) {
      deductions += 200000;
      suggestions +=
          "💡 You can claim up to ₹2,00,000 on home loan interest under Section 24(b).\n\n";
    }
    if (hasEducationLoan) {
      deductions += 50000;
      suggestions +=
          "💡 You can claim the interest paid on your education loan under Section 80E.\n\n";
    }
    if (donates) {
      deductions += 20000;
      suggestions +=
          "💡 Donations to eligible charities can be deducted under Section 80G.\n\n";
    }

    double tax = calculateTax(income, deductions);
    double taxableIncome = max(0, income - deductions);
    double netIncome = income - tax;

    setState(() {
      _income = income;
      _tax = tax;
      _deductions = deductions;
      _netIncome = netIncome;
      _result = '''
💰 Annual Income: ₹${income.toStringAsFixed(2)}
📉 Estimated Deductions: ₹${deductions.toStringAsFixed(2)}
📊 Taxable Income: ₹${taxableIncome.toStringAsFixed(2)}
💸 Estimated Tax Payable: ₹${tax.toStringAsFixed(2)}

–––––––––––––––––––––––
🧠 Smart Suggestions:
$suggestions
–––––––––––––––––––––––

✅ Tip: Investing in tax-saving options and insurance can lower your taxable income and build long-term wealth.
''';
    });

    // 👇 Scroll only to pie chart (not bottom)
    Future.delayed(const Duration(milliseconds: 400), () {
      _scrollToPieChart();
    });
  }

  void _scrollToPieChart() {
    final context = _pieChartKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOutCubic,
        alignment: 0.2, // stops a little above the chart
      );
    }
  }

  List<PieChartSectionData> showingSections() {
    final total = _income;
    if (total <= 0) return [];

    return [
      PieChartSectionData(
        color: Colors.blueAccent,
        value: _tax,
        title: 'Tax',
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        color: Colors.greenAccent,
        value: _deductions,
        title: 'Savings',
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
      PieChartSectionData(
        color: Colors.orangeAccent,
        value: _netIncome - _deductions,
        title: 'Net',
        radius: 60,
        titleStyle:
            const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
      ),
    ];
  }

  Widget buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        legendItem(Colors.blueAccent, "Tax"),
        legendItem(Colors.greenAccent, "Savings"),
        legendItem(Colors.orangeAccent, "Net Income"),
      ],
    );
  }

  Widget legendItem(Color color, String text) {
    return Row(
      children: [
        Container(width: 16, height: 16, color: color),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(color: Colors.white70)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          'Smart Tax Assistant',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Let's estimate your tax in simple steps 💡",
                style: GoogleFonts.poppins(
                  color: Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _incomeController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Your Annual Income (₹)",
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Please enter your income" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Your Age",
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? "Please enter your age" : null,
              ),
              const SizedBox(height: 20),
              Text(
                "Tell us about your finances:",
                style: GoogleFonts.poppins(
                    color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                title: const Text("Do you have life insurance or investments (PPF, ELSS)?",
                    style: TextStyle(color: Colors.white)),
                value: hasInsurance,
                onChanged: (v) => setState(() => hasInsurance = v),
              ),
              SwitchListTile(
                title: const Text("Do you pay for health insurance?",
                    style: TextStyle(color: Colors.white)),
                value: hasHealthInsurance,
                onChanged: (v) => setState(() => hasHealthInsurance = v),
              ),
              SwitchListTile(
                title: const Text("Do you have a home loan?",
                    style: TextStyle(color: Colors.white)),
                value: hasHomeLoan,
                onChanged: (v) => setState(() => hasHomeLoan = v),
              ),
              SwitchListTile(
                title: const Text("Are you repaying an education loan?",
                    style: TextStyle(color: Colors.white)),
                value: hasEducationLoan,
                onChanged: (v) => setState(() => hasEducationLoan = v),
              ),
              SwitchListTile(
                title: const Text("Do you donate to charity?",
                    style: TextStyle(color: Colors.white)),
                value: donates,
                onChanged: (v) => setState(() => donates = v),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  ),
                  onPressed: _calculate,
                  child: Text(
                    "Calculate My Tax",
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              if (_result.isNotEmpty) ...[
                Center(
                  key: _pieChartKey, // 👈 mark this section as scroll target
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        "Your Financial Summary",
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 200,
                        child: PieChart(
                          PieChartData(
                            sections: showingSections(),
                            sectionsSpace: 3,
                            centerSpaceRadius: 40,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      buildLegend(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[900],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _result,
                    style: GoogleFonts.poppins(
                        color: Colors.white, fontSize: 15, height: 1.5),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
