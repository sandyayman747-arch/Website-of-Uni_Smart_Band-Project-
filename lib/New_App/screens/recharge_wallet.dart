import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class RechargeWallet extends StatefulWidget {
  final String userEmail;

  const RechargeWallet({super.key, required this.userEmail});

  @override
  State<RechargeWallet> createState() => _RechargeWalletState();
}

class _RechargeWalletState extends State<RechargeWallet> {
  final String allowedEmail = "manar@gmail.com";

  final TextEditingController _idController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  Map<String, String>? identifiedStudent;
  String? aiSuggestion;
  String lastTopUpMessage = "200.00 EGP";

  final List<Map<String, dynamic>> transactions = [
    {'name': 'Ahmed Mohamed', 'id': '1', 'date': '2026-02-09', 'time': '12:00 PM', 'amount': 200.0, 'type': 'Transfer', 'status': 'Completed'},
    {'name': 'Sara Hassan', 'id': '2', 'date': '2026-02-09', 'time': '10:30 AM', 'amount': 45.0, 'type': 'Payment', 'status': 'Completed'},
    {'name': 'Yassin Ali', 'id': '3', 'date': '2026-02-08', 'time': '09:15 AM', 'amount': 150.0, 'type': 'Transfer', 'status': 'Completed'},
  ];

  List<Map<String, dynamic>> filteredTransactions = [];

  @override
  void initState() {
    super.initState();
    filteredTransactions = List.from(transactions);
  }

  void _onSearchChanged(String query) {
    setState(() {
      filteredTransactions = transactions
          .where((tx) =>
      tx['name'].toLowerCase().contains(query.toLowerCase()) ||
          tx['id'].toString().contains(query))
          .toList();
    });
  }

  void _identifyStudent(String id) {
    int? idInt = int.tryParse(id);
    if (idInt != null && idInt >= 1 && idInt <= 10) {
      List<String> studentNames = ["Ahmed Ali", "Mona Hassan", "Youssef Zaki", "Laila Amer", "Omar Farouk", "Huda Karim", "Ziad Mahmoud", "Safa Younis", "Kareem Adel", "Mariam Ezz"];
      String grade = idInt <= 3 ? "Grade 1" : idInt <= 7 ? "Grade 2" : "Grade 3";
      double currentBalance = 1420.00 + (idInt * 10);

      setState(() {
        identifiedStudent = {
          'name': studentNames[idInt - 1],
          'balance': currentBalance.toStringAsFixed(2),
          'grade': grade,
        };
        aiSuggestion = currentBalance < 1500 ? "200" : null;
      });
    } else {
      setState(() => identifiedStudent = null);
    }
  }

  void _confirmRecharge(bool isAr) {
    double oldBalance = double.tryParse(identifiedStudent!['balance']!) ?? 0.0;
    double addedAmount = double.tryParse(_amountController.text) ?? 0.0;
    double newBalance = oldBalance + addedAmount;
    String studentName = identifiedStudent!['name']!;

    setState(() {
      lastTopUpMessage = "${addedAmount.toStringAsFixed(2)} EGP to $studentName";
      transactions.insert(0, {
        'name': studentName,
        'id': _idController.text,
        'date': '2026-02-09',
        'time': '04:43 PM',
        'amount': addedAmount,
        'type': 'Transfer',
        'status': 'Completed',
        'isNew': true,
      });
      _onSearchChanged(_searchController.text);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isAr ? "✅ عملية شحن ناجحة" : "✅ Recharge Successful", style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(isAr
                ? "تمت إضافة $addedAmount ج.م لـ $studentName. الرصيد الجديد الآن هو $newBalance ج.م"
                : "Added $addedAmount EGP to $studentName. New balance is $newBalance EGP"),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    _idController.clear();
    _amountController.clear();
    setState(() => identifiedStudent = null);
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;
    final isAr = lp.isArabic;

    if (widget.userEmail != allowedEmail) {
      return Scaffold(
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_person, size: 100, color: Colors.redAccent),
              const SizedBox(height: 20),
              Text(
                isAr ? "هذه الصفحة مخصصة للمسؤول فقط" : "Access Restricted to Authorized Staff",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black),
              ),
              const SizedBox(height: 10),
              Text(
                isAr ? "بريدك الإلكتروني غير مسجل للدخول هنا" : "Your account does not have permission.",
                style: const TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      );
    }

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopHeader(isAr, isDark),
              const SizedBox(height: 25),
              _buildStatsCards(isAr, isDark),
              const SizedBox(height: 20),
              _buildLastTopUpBar(isAr, isDark),
              const SizedBox(height: 30),
              _buildRechargeSection(isAr, isDark),
              const SizedBox(height: 30),
              _buildTableSection(isAr, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(bool isAr, bool isDark) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(isAr ? "شحن المحفظة" : "Wallet Recharge", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      Text(isAr ? "إدارة الأرصدة والنشاط المالي" : "Manage funds and view student financial activity", style: const TextStyle(color: Colors.grey, fontSize: 13)),
    ],
  );

  Widget _buildStatsCards(bool isAr, bool isDark) => Row(
    children: [
      _statCard(isAr ? "الرصيد الحالي" : "Current Balance", "1,420.00", Icons.account_balance_wallet, Colors.blue, isDark),
      const SizedBox(width: 20),
      _statCard(isAr ? "إجمالي الشحن" : "Total Recharged", "3,000.00", Icons.add_chart, Colors.green, isDark),
      const SizedBox(width: 20),
      _statCard(isAr ? "إجمالي الإنفاق" : "Total Spent", "1,580.00", Icons.shopping_cart, Colors.orange, isDark),
    ],
  );

  Widget _statCard(String t, String v, IconData i, Color c, bool d) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: d ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Row(children: [
        Icon(i, color: c, size: 28),
        const SizedBox(width: 15),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text("$v EGP", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ])
      ]),
    ),
  );

  Widget _buildLastTopUpBar(bool isAr, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    decoration: BoxDecoration(color: Colors.green.withOpacity(0.05), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.withOpacity(0.1))),
    child: Row(children: [
      const Icon(Icons.flash_on, color: Colors.green, size: 16),
      const SizedBox(width: 10),
      Text(isAr ? "آخر عملية ناجحة: " : "Last successful top-up: ", style: const TextStyle(fontSize: 12, color: Colors.green)),
      Text(lastTopUpMessage, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
    ]),
  );

  Widget _buildRechargeSection(bool isAr, bool isDark) => Container(
    padding: const EdgeInsets.all(25),
    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(15)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(isAr ? "شحن جديد" : "NEW RECHARGE", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
      const SizedBox(height: 20),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: _inputField(isAr ? "ID الطالب" : "Bracelet ID", _idController, Icons.vibration, isDark, onChanged: _identifyStudent)),
        const SizedBox(width: 20),
        Expanded(child: _inputField(isAr ? "المبلغ" : "Amount", _amountController, Icons.money, isDark, isNum: true)),
        const SizedBox(width: 20),
        ElevatedButton(
          onPressed: identifiedStudent == null || _amountController.text.isEmpty ? null : () => _confirmRecharge(isAr),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2D62ED),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 22),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(isAr ? "تأكيد الشحن" : "Confirm Recharge", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      ]),
      if (identifiedStudent != null) _studentInfoTile(isAr, isDark),
    ]),
  );

  Widget _studentInfoTile(bool isAr, bool isDark) => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      const CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.person, color: Colors.white, size: 20)),
      const SizedBox(width: 15),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(identifiedStudent!['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(identifiedStudent!['grade']!, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ]),
      const Spacer(),
      Text("${identifiedStudent!['balance']} EGP", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
    ]),
  );

  Widget _buildTableSection(bool isAr, bool isDark) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(isAr ? "سجل النشاط المالي" : "TRANSFER & ACTIVITY LOG", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey)),
      _searchBox(isAr, isDark),
    ]),
    const SizedBox(height: 15),
    Container(
      width: double.infinity,
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(15)),
      child: DataTable(
        columns: [
          DataColumn(label: Text(isAr ? "الـ ID" : "ID")),
          DataColumn(label: Text(isAr ? "المستلم" : "Recipient")),
          DataColumn(label: Text(isAr ? "التاريخ" : "Date")),
          DataColumn(label: Text(isAr ? "الوقت" : "Time")),
          DataColumn(label: Text(isAr ? "المبلغ" : "Amount")),
          DataColumn(label: Text(isAr ? "الحالة" : "Status")),
        ],
        rows: filteredTransactions.map((tx) => DataRow(cells: [
          DataCell(Text(tx['id'].toString())),
          DataCell(Text(tx['name'], style: const TextStyle(fontWeight: FontWeight.w600))),
          DataCell(Text(tx['date'])),
          DataCell(Text(tx['time'], style: const TextStyle(color: Colors.grey))),
          DataCell(Text("${tx['amount']} EGP", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
          DataCell(_statusBadge(tx['status'])),
        ])).toList(),
      ),
    ),
  ]);

  Widget _statusBadge(String s) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
    child: Text(s, style: const TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
  );

  Widget _inputField(String l, TextEditingController c, IconData i, bool d, {bool isNum = false, Function(String)? onChanged}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l, style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      TextField(
        controller: c, keyboardType: isNum ? TextInputType.number : TextInputType.text,
        onChanged: (v) { setState(() {}); if (onChanged != null) onChanged(v); },
        decoration: InputDecoration(
          prefixIcon: Icon(i, size: 18, color: const Color(0xFF2D62ED)),
          filled: true, fillColor: d ? Colors.white10 : Colors.grey.shade50,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
        ),
      ),
    ],
  );

  Widget _searchBox(bool isAr, bool isDark) => Container(
    width: 250, height: 40,
    decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
    child: TextField(
      controller: _searchController, onChanged: _onSearchChanged,
      decoration: InputDecoration(hintText: isAr ? "بحث بالاسم أو ID..." : "Search...", prefixIcon: const Icon(Icons.search, size: 18), border: InputBorder.none),
    ),
  );
}