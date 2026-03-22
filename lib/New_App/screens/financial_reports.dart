import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class FinancialReportsScreen extends StatefulWidget {
  const FinancialReportsScreen({super.key});

  @override
  State<FinancialReportsScreen> createState() => _FinancialReportsScreenState();
}

class _FinancialReportsScreenState extends State<FinancialReportsScreen> {
  String studentDeptFilter = "All";
  String studentLevelFilter = "All Levels";
  String studentStatusFilter = "All";
  String studentGenderFilter = "All";
  String teacherTypeFilter = "All";
  String selectedYear = "2024/2025";
  bool showCharts = false;

  List<String> contactedStudents = [];

  // بيانات الطلاب كاملة بدون أي نقص
  final List<Map<String, dynamic>> studentData = [
    {"id": "S001", "name": "Mazen Ali", "gender": "Male", "dept": "AI", "level": "Level 1", "remain": "5,000", "status": "Partial"},
    {"id": "S002", "name": "Laila Ahmed", "gender": "Female", "dept": "Programming", "level": "Level 2", "remain": "20,000", "status": "Late"},
    {"id": "S003", "name": "Sama Nour", "gender": "Female", "dept": "AI", "level": "Level 3", "remain": "0", "status": "Full"},
    {"id": "S004", "name": "Hanan Sami", "gender": "Female", "dept": "Maintenance", "level": "Level 1", "remain": "15,000", "status": "Late"},
    {"id": "S005", "name": "Nouran Samy", "gender": "Female", "dept": "Maintenance", "level": "Level 2", "remain": "0", "status": "Full"},
    {"id": "S006", "name": "Ahmed Hassan", "gender": "Male", "dept": "Programming", "level": "Level 3", "remain": "15,000", "status": "Partial"},
    {"id": "S007", "name": "Mariam Ezz", "gender": "Female", "dept": "Maintenance", "level": "Level 3", "remain": "18,000", "status": "Late"},
    {"id": "S008", "name": "Omar Khalid", "gender": "Male", "dept": "AI", "level": "Level 2", "remain": "0", "status": "Full"},
    {"id": "S009", "name": "Salma Rayan", "gender": "Female", "dept": "Maintenance", "level": "Level 1", "remain": "25,000", "status": "Late"},
    {"id": "S010", "name": "Youssef Taha", "gender": "Male", "dept": "Programming", "level": "Level 1", "remain": "5,000", "status": "Partial"},
    {"id": "S011", "name": "Fatma Omar", "gender": "Female", "dept": "Maintenance", "level": "Level 2", "remain": "10,000", "status": "Partial"},
    {"id": "S012", "name": "Kareem Adel", "gender": "Male", "dept": "AI", "level": "Level 3", "remain": "30,000", "status": "Late"},
    {"id": "S013", "name": "Samy Mahmoud", "gender": "Male", "dept": "AI", "level": "Level 1", "remain": "0", "status": "Full"},
    {"id": "S014", "name": "Ola Yasser", "gender": "Female", "dept": "Maintenance", "level": "Level 1", "remain": "2,000", "status": "Partial"},
  ];

  // بيانات الرواتب مع خاصية الصرف
  final List<Map<String, dynamic>> payrollData = [
    {"name": "Dr. Ahmed Samy", "type": "Theoretical", "basic": "12,000", "net": "13,200", "isPaid": false},
    {"name": "Eng. Sara Ali", "type": "Practical", "basic": "9,000", "net": "9,900", "isPaid": false},
    {"name": "Dr. Khaled Nour", "type": "Theoretical", "basic": "15,000", "net": "16,500", "isPaid": false},
    {"name": "Eng. Mohamed Omar", "type": "Practical", "basic": "8,500", "net": "9,200", "isPaid": false},
  ];

  Future<void> _generatePdf(bool isAr, String reportType, List<Map<String, dynamic>> data) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.tajawalMedium();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: isAr ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(base: font),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(isAr ? "تقرير: $reportType" : "$reportType Report", style: pw.TextStyle(fontSize: 20)),
                pw.Text(selectedYear),
              ],
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: data.first.keys.where((k) => k != 'isPaid' && k != 'id').toList(),
            data: data.map((item) => item.entries.where((e) => e.key != 'isPaid' && e.key != 'id').map((e) => e.value.toString()).toList()).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.center,
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save(), name: '$reportType.pdf');
  }

  void _showBulkPayoutConfirm(bool isAr) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAr ? "اعتماد صرف الرواتب" : "Confirm Bulk Payout"),
        content: Text(isAr ? "هل تريد اعتماد صرف الرواتب للكل؟" : "Confirm payroll for all?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? "إلغاء" : "Cancel")),
          ElevatedButton(
            onPressed: () {
              setState(() {
                for (var p in payrollData) {
                  if (teacherTypeFilter == "All" || p['type'] == teacherTypeFilter) p['isPaid'] = true;
                }
              });
              Navigator.pop(context);
            },
            child: Text(isAr ? "تأكيد" : "Confirm"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final isAr = lp.isArabic;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(40),
        child: Column(
          crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            _buildMainHeader(isAr, isDark),
            const SizedBox(height: 30),

            Row(
              children: [
                Expanded(child: _buildQuickStats(isAr, isDark)),
                IconButton(
                  onPressed: () => setState(() => showCharts = !showCharts),
                  icon: Icon(showCharts ? Icons.table_chart : Icons.pie_chart, color: Colors.blueAccent),
                )
              ],
            ),

            if (showCharts) _buildSimpleChart(isAr, isDark),

            const SizedBox(height: 50),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle(isAr ? "تحصيل مصروفات الطلاب" : "Student Tuition Ledger", Icons.school, isAr, isDark),
                _buildExportPdfButton(isAr, isAr ? "المصروفات" : "Tuition", studentData),
              ],
            ),
            const SizedBox(height: 15),
            _buildStudentFilterBar(isAr, isDark),
            _buildFullStudentTable(isAr, isDark),

            const SizedBox(height: 50),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle(isAr ? "كشف الرواتب" : "Payroll Ledger", Icons.payments, isAr, isDark),
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _showBulkPayoutConfirm(isAr),
                      icon: const Icon(Icons.check_circle, size: 18, color: Colors.white),
                      label: Text(isAr ? "اعتماد الصرف" : "Bulk Payout", style: const TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                    ),
                    const SizedBox(width: 10),
                    _buildExportPdfButton(isAr, isAr ? "الرواتب" : "Payroll", payrollData),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 15),
            _buildPayrollFilterBar(isAr, isDark),
            _buildFullPayrollTable(isAr, isDark),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // --- جميع الميثودز أدناه كاملة بدون أي حذف ---

  Widget _buildMainHeader(bool isAr, bool isDark) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        Text(isAr ? "التقارير المالية" : "Financial Reports", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        const SizedBox(height: 6),
        Text(isAr ? "إدارة التحصيل والرواتب" : "Tuition & Payroll Management", style: TextStyle(color: isDark ? Colors.white38 : Colors.grey[500])),
      ]),
      _buildYearSelector(isDark),
    ],
  );

  Widget _buildQuickStats(bool isAr, bool isDark) => Row(children: [
    _buildStatCard(isAr ? "الإيرادات" : "Revenue", "2.8M", Colors.teal, isAr, isDark),
    const SizedBox(width: 20),
    _buildStatCard(isAr ? "المتأخرات" : "Arrears", "420K", Colors.red, isAr, isDark),
  ]);

  Widget _buildStatCard(String t, String v, Color c, bool isAr, bool isDark) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
      ),
      child: Column(crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        Text(t, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        Text("$v EGP", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: c)),
      ]),
    ),
  );

  Widget _buildStudentFilterBar(bool isAr, bool isDark) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: isDark ? const Color(0xFF0F172A) : Colors.grey[50], borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)), border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)),
    child: Wrap(
      spacing: 20,
      children: [
        _buildFilterItem(isAr ? "القسم" : "Dept", studentDeptFilter, ["All", "AI", "Programming", "Maintenance"], (v)=>setState(()=>studentDeptFilter=v!), isDark),
        _buildFilterItem(isAr ? "المستوى" : "Level", studentLevelFilter, ["All Levels", "Level 1", "Level 2", "Level 3"], (v)=>setState(()=>studentLevelFilter=v!), isDark),
        _buildFilterItem(isAr ? "الحالة" : "Status", studentStatusFilter, ["All", "Full", "Partial", "Late"], (v)=>setState(()=>studentStatusFilter=v!), isDark),
        _buildFilterItem(isAr ? "النوع" : "Gender", studentGenderFilter, ["All", "Male", "Female"], (v)=>setState(()=>studentGenderFilter=v!), isDark),
      ],
    ),
  );

  Widget _buildFullStudentTable(bool isAr, bool isDark) {
    var filtered = studentData.where((s) {
      if (studentDeptFilter != "All" && s['dept'] != studentDeptFilter) return false;
      if (studentLevelFilter != "All Levels" && s['level'] != studentLevelFilter) return false;
      if (studentStatusFilter != "All" && s['status'] != studentStatusFilter) return false;
      if (studentGenderFilter != "All" && s['gender'] != studentGenderFilter) return false;
      return true;
    }).toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(15), bottomRight: Radius.circular(15)), border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)),
      child: DataTable(
        columns: [
          DataColumn(label: Text(isAr ? "تواصل" : "CONTACT")),
          DataColumn(label: Text(isAr ? "الاسم" : "NAME")),
          DataColumn(label: Text(isAr ? "القسم" : "DEPT")),
          DataColumn(label: Text(isAr ? "المستوى" : "LEVEL")),
          DataColumn(label: Text(isAr ? "المتبقي" : "REMAIN")),
          DataColumn(label: Text(isAr ? "الحالة" : "STATUS")),
        ],
        rows: filtered.map((s) {
          bool isLate = s['status'] == "Late";
          bool isContacted = contactedStudents.contains(s['id']);
          return DataRow(cells: [
            DataCell(isLate ? Checkbox(value: isContacted, activeColor: Colors.blueAccent, onChanged: (v)=>setState(()=> v! ? contactedStudents.add(s['id']) : contactedStudents.remove(s['id']))) : const Icon(Icons.check_circle, color: Colors.green, size: 18)),
            DataCell(Text(s['name'])),
            DataCell(Text(s['dept'])),
            DataCell(Text(s['level'])),
            DataCell(Text("${s['remain']} EGP")),
            DataCell(_buildStatusChip(s['status'])),
          ]);
        }).toList(),
      ),
    );
  }

  Widget _buildPayrollFilterBar(bool isAr, bool isDark) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: isDark ? Colors.blueGrey[900] : const Color(0xFF0D47A1), borderRadius: const BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15))),
    child: Row(children: [
      Text(isAr ? "نوع التدريس: " : "Filter: ", style: const TextStyle(color: Colors.white)),
      _buildWhiteDrop(teacherTypeFilter, ["All", "Theoretical", "Practical"], (v)=>setState(()=>teacherTypeFilter=v!), isDark),
    ]),
  );

  Widget _buildFullPayrollTable(bool isAr, bool isDark) => Container(
    width: double.infinity,
    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)),
    child: DataTable(
      columns: [
        DataColumn(label: Text(isAr ? "صرف" : "PAY")),
        DataColumn(label: Text(isAr ? "الموظف" : "STAFF")),
        DataColumn(label: Text(isAr ? "الأساسي" : "BASIC")),
        DataColumn(label: Text(isAr ? "الصافي" : "NET")),
      ],
      rows: payrollData.where((p) => teacherTypeFilter == "All" || p['type'] == teacherTypeFilter).map((p) => DataRow(
        color: MaterialStateProperty.resolveWith<Color?>((states) => p['isPaid'] ? Colors.green.withOpacity(0.05) : null),
        cells: [
          DataCell(Checkbox(value: p['isPaid'], activeColor: Colors.green, onChanged: (v)=>setState(()=>p['isPaid']=v!))),
          DataCell(Text(p['name'], style: TextStyle(decoration: p['isPaid'] ? TextDecoration.lineThrough : null))),
          DataCell(Text("${p['basic']} EGP")),
          DataCell(Text("${p['net']} EGP", style: TextStyle(fontWeight: FontWeight.bold, color: p['isPaid'] ? Colors.green : Colors.blueAccent))),
        ],
      )).toList(),
    ),
  );

  Widget _buildSimpleChart(bool isAr, bool isDark) => Container(
    margin: const EdgeInsets.only(top: 20),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)),
    child: Row(children: [
      Expanded(flex: 7, child: Container(height: 20, color: Colors.teal)),
      Expanded(flex: 3, child: Container(height: 20, color: Colors.redAccent)),
    ]),
  );

  Widget _buildFilterItem(String l, String v, List<String> items, Function(String?) onC, bool isDark) => Row(mainAxisSize: MainAxisSize.min, children: [
    Text("$l: ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isDark ? Colors.white70 : Colors.black87)),
    DropdownButton<String>(value: v, underline: const SizedBox(), items: items.map((e)=>DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12)))).toList(), onChanged: onC),
  ]);

  Widget _buildWhiteDrop(String v, List<String> items, Function(String?) onC, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(5)),
    child: DropdownButtonHideUnderline(child: DropdownButton(value: v, dropdownColor: const Color(0xFF0D47A1), iconEnabledColor: Colors.white, style: const TextStyle(color: Colors.white), items: items.map((e)=>DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onC)),
  );

  Widget _buildYearSelector(bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(border: Border.all(color: Colors.blueAccent), borderRadius: BorderRadius.circular(10)),
    child: DropdownButtonHideUnderline(child: DropdownButton(value: selectedYear, items: ["2024/2025", "2025/2026"].map((e)=>DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v)=>setState(()=>selectedYear=v!))),
  );

  Widget _buildStatusChip(String s) {
    Color c = s=="Full"?Colors.green:(s=="Late"?Colors.redAccent:Colors.orange);
    return Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(5)), child: Text(s, style: TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.bold)));
  }

  Widget _buildSectionTitle(String t, IconData i, bool isAr, bool isDark) => Row(children: [Icon(i, color: Colors.blueAccent), const SizedBox(width: 10), Text(t, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87))]);

  Widget _buildExportPdfButton(bool isAr, String reportType, List<Map<String, dynamic>> data) => ElevatedButton.icon(
    onPressed: () => _generatePdf(isAr, reportType, data),
    icon: const Icon(Icons.picture_as_pdf, size: 20, color: Colors.white),
    label: Text(isAr ? "تصدير PDF" : "Export PDF", style: const TextStyle(color: Colors.white)),
    style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
  );
}