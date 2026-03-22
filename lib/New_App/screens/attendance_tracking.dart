import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class AttendanceTrackingScreen extends StatefulWidget {
  const AttendanceTrackingScreen({super.key});

  @override
  State<AttendanceTrackingScreen> createState() => _AttendanceTrackingScreenState();
}

class _AttendanceTrackingScreenState extends State<AttendanceTrackingScreen> {
  String _currentFilter = 'all';
  String? _selectedDepartment;
  String? _selectedGrade;
  String _selectedGender = 'All';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  final Set<String> _contactedStudents = {};

  final List<Map<String, String>> boys = [
    {"ar": "أحمد محمد علي", "en": "Ahmed Mohamed Ali", "phone": "01023456781", "status": "present"},
    {"ar": "مروان خالد ممدوح", "en": "Marwan Khaled Mamdouh", "phone": "01123456782", "status": "late"},
    {"ar": "ياسين إبراهيم كمال", "en": "Yassin Ibrahim Kamal", "phone": "01223456783", "status": "absent"},
    {"ar": "يوسف عمر فاروق", "en": "Youssef Omar Farouk", "phone": "01523456784", "status": "present"},
    {"ar": "زياد بدر الدين", "en": "Ziad Badr Eldin", "phone": "01098765432", "status": "outside"},
    {"ar": "عمر خالد وليد", "en": "Omar Khaled Walid", "phone": "01229988771", "status": "present"},
    {"ar": "حمزة إسلام ربيع", "en": "Hamza Islam Rabie", "phone": "01114455662", "status": "late"},
    {"ar": "مصطفى محمود كمال", "en": "Mostafa Mahmoud Kamal", "phone": "01005566773", "status": "absent"},
    {"ar": "كريم هاني شاكر", "en": "Karim Hany Shaker", "phone": "01558899004", "status": "present"},
    {"ar": "آدم تامر حسن", "en": "Adam Tamer Hassan", "phone": "01221122335", "status": "outside"},
  ];

  final List<Map<String, String>> girls = [
    {"ar": "سارة محمود حسن", "en": "Sara Mahmoud Hassan", "phone": "01055443322", "status": "present"},
    {"ar": "ليلى يوسف أحمد", "en": "Layla Youssef Ahmed", "phone": "01166778899", "status": "absent"},
    {"ar": "مريم إيهاب جلال", "en": "Mariam Ehab Galal", "phone": "01288990011", "status": "late"},
    {"ar": "هنا وائل شاكر", "en": "Hana Wael Shaker", "phone": "01511223344", "status": "present"},
    {"ar": "نور الهدى مصطفى", "en": "Nour El-Hoda Mostafa", "phone": "01033221100", "status": "outside"},
    {"ar": "جنى أحمد إبراهيم", "en": "Jana Ahmed Ibrahim", "phone": "01227766551", "status": "present"},
    {"ar": "ليان محمد خالد", "en": "Layan Mohamed Khaled", "phone": "01113322442", "status": "absent"},
    {"ar": "روميساء علي جابر", "en": "Rowmaysaa Ali Jaber", "phone": "01009988773", "status": "late"},
    {"ar": "ملك إسلام يوسف", "en": "Malak Islam Youssef", "phone": "01554433224", "status": "present"},
    {"ar": "فريدة هشام كمال", "en": "Farida Hesham Kamal", "phone": "01228811445", "status": "outside"},
  ];

  List<Map<String, String>> _getFilteredStudents() {
    List<Map<String, String>> baseList = [];
    if (_selectedGender == 'Boys' || _selectedGender == 'أولاد') {
      baseList = List.from(boys);
    } else if (_selectedGender == 'Girls' || _selectedGender == 'بنات') {
      baseList = List.from(girls);
    } else {
      baseList = [...boys, ...girls];
    }
    if (_currentFilter != 'all') {
      baseList = baseList.where((s) => s['status'] == _currentFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      baseList = baseList.where((s) {
        return s['ar']!.contains(_searchQuery) ||
            s['en']!.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }
    return baseList;
  }

  // دالة تصدير الـ PDF - نسخة إنجليزية صافية لحل مشكلة المربعات والخطأ
  Future<void> _exportToPDF() async {
    try {
      final pdf = pw.Document();
      final List<Map<String, String>> data = _getFilteredStudents();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          build: (context) => [
            pw.Header(
              level: 0,
              child: pw.Center(
                child: pw.Text("Student Attendance Report",
                    style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: ['Status', 'Phone Number', 'Student Name'],
              data: data.map((s) {
                return [s['status']!.toUpperCase(), s['phone'], s['en']];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey800),
              cellAlignment: pw.Alignment.centerLeft,
              cellStyle: const pw.TextStyle(fontSize: 10),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 20),
              child: pw.Text("Generated on: ${DateTime.now().toString().split('.')[0]}",
                  style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
            )
          ],
        ),
      );

      await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
    } catch (e) {
      debugPrint("PDF Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bool isAr = lp.isArabic;
    final bool isDark = themeProvider.isDarkMode;
    List<Map<String, String>> currentStudents = _getFilteredStudents();

    return Directionality(
      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Row(
          children: [
            Expanded(
              flex: 5,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 40.0, vertical: 30.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(isAr, isDark),
                    const SizedBox(height: 25),
                    _buildStatsGrid(isAr, isDark),
                    const SizedBox(height: 25),
                    _buildControlBar(isAr, isDark),
                    const SizedBox(height: 20),
                    _buildMainTable(isAr, isDark, currentStudents),
                  ],
                ),
              ),
            ),
            if (MediaQuery.of(context).size.width > 1200)
              Expanded(flex: 2, child: _buildRightSidebar(isAr, isDark)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isAr, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isAr ? "نظام الحضور الذكي" : "Smart Attendance System",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1A233A))),
            const SizedBox(height: 5),
            Text(isAr ? "تحكم كامل في متابعة الغياب وتحديث الحالة" : "Full control over absence follow-up",
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        Container(
          width: 300,
          height: 40,
          decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, borderRadius: BorderRadius.circular(10)),
          child: TextField(
            controller: _searchController,
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: isAr ? "ابحث عن اسم..." : "Search name...",
              hintStyle: const TextStyle(fontSize: 12),
              prefixIcon: const Icon(Icons.search, size: 18),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(bool isAr, bool isDark) {
    int total = boys.length + girls.length;
    int lateCount = [...boys, ...girls].where((s) => s['status'] == 'late').length;
    int absentCount = [...boys, ...girls].where((s) => s['status'] == 'absent').length;
    return SizedBox(
      height: 90,
      child: Row(
        children: [
          _statCard(isAr ? "الكل" : "Total", "$total", Icons.group_outlined, Colors.blue, 'all', isDark),
          const SizedBox(width: 15),
          _statCard(isAr ? "متأخر" : "Late", "$lateCount", Icons.timer_outlined, Colors.orange, 'late', isDark),
          const SizedBox(width: 15),
          _statCard(isAr ? "غائب" : "Absent", "$absentCount", Icons.person_off_outlined, Colors.red, 'absent', isDark),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color, String filter, bool isDark) {
    bool isActive = _currentFilter == filter;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(right: 15),
        child: InkWell(
          onTap: () => setState(() => _currentFilter = filter),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(
              color: isActive ? color.withOpacity(0.1) : (isDark ? Colors.white.withOpacity(0.02) : Colors.white),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isActive ? color : (isDark ? Colors.white10 : Colors.grey.shade200), width: 1.5),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 12),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1A233A))),
                    Text(title, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlBar(bool isAr, bool isDark) {
    return Row(
      children: [
        _dropdown(isAr ? "القسم" : "Dept", ['Ai', 'Programming', 'Maintenance'], (v) => setState(() => _selectedDepartment = v), isDark),
        const SizedBox(width: 10),
        _dropdown(isAr ? "الصف" : "Grade", ['Grade 1', 'Grade 2', 'Grade 3'], (v) => setState(() => _selectedGrade = v), isDark),
        const SizedBox(width: 10),
        _dropdown(isAr ? "النوع" : "Gender", [isAr ? 'الكل' : 'All', isAr ? 'بنات' : 'Girls', isAr ? 'أولاد' : 'Boys'], (v) => setState(() => _selectedGender = v ?? 'All'), isDark),
        const Spacer(),
        _actionButton(isAr ? "تصدير PDF" : "Export PDF", Icons.picture_as_pdf, const Color(0xFFD32F2F), () => _exportToPDF()),
      ],
    );
  }

  Widget _dropdown(String hint, List<String> items, Function(String?) onChg, bool isDark) {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          dropdownColor: isDark ? const Color(0xFF1A233A) : Colors.white,
          hint: Text(hint, style: TextStyle(fontSize: 11, color: isDark ? Colors.white70 : Colors.blueGrey)),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: TextStyle(fontSize: 11, color: isDark ? Colors.white : Colors.black87)))).toList(),
          onChanged: onChg,
        ),
      ),
    );
  }

  Widget _buildMainTable(bool isAr, bool isDark, List<Map<String, String>> students) {
    bool isAbsentFilter = _currentFilter == 'absent';
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A233A).withOpacity(0.5) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade100),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(color: isDark ? Colors.white.withOpacity(0.02) : Colors.grey.shade50, borderRadius: const BorderRadius.vertical(top: Radius.circular(15))),
            child: Row(
              children: [
                if (isAbsentFilter) const SizedBox(width: 45),
                Expanded(flex: 3, child: Text(isAr ? "اسم الطالب" : "STUDENT NAME", style: _headStyle())),
                if (isAbsentFilter) Expanded(flex: 2, child: Text(isAr ? "رقم ولي الأمر" : "PHONE", style: _headStyle())),
                Text(isAr ? "الحالة" : "STATUS", style: _headStyle()),
                const SizedBox(width: 40),
              ],
            ),
          ),
          if (students.isEmpty) const Padding(padding: EdgeInsets.all(40.0), child: Text("No Results Found")),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: students.length,
            separatorBuilder: (c, i) => Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey.shade100),
            itemBuilder: (c, i) => _studentRow(isAr, i, isDark, students[i]),
          ),
        ],
      ),
    );
  }

  TextStyle _headStyle() => const TextStyle(fontWeight: FontWeight.bold, fontSize: 10, color: Colors.grey);

  Widget _studentRow(bool isAr, int index, bool isDark, Map<String, String> student) {
    bool isAbsentFilter = _currentFilter == 'absent';
    Color statusColor;
    String statusTxt;
    switch(student['status']) {
      case 'late': statusColor = Colors.orange; statusTxt = isAr ? "متأخر" : "Late"; break;
      case 'absent': statusColor = Colors.red; statusTxt = isAr ? "غائب" : "Absent"; break;
      case 'outside': statusColor = Colors.blueGrey; statusTxt = isAr ? "خارج" : "Outside"; break;
      default: statusColor = Colors.green; statusTxt = isAr ? "حاضر" : "Present";
    }
    String studentKey = "${student['en']}_${student['phone']}";
    bool isStriked = _contactedStudents.contains(studentKey);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (isAbsentFilter)
            Checkbox(
              value: isStriked,
              activeColor: Colors.blueAccent,
              onChanged: (val) {
                setState(() {
                  if (val == true) { _contactedStudents.add(studentKey); }
                  else { _contactedStudents.remove(studentKey); }
                });
              },
            ),
          if (isAbsentFilter) const SizedBox(width: 10),
          Expanded(flex: 3, child: Text(isAr ? student['ar']! : student['en']!, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: (isStriked && isAbsentFilter) ? Colors.grey : (isDark ? Colors.white : Colors.black87), decoration: (isStriked && isAbsentFilter) ? TextDecoration.lineThrough : TextDecoration.none))),
          if (isAbsentFilter) Expanded(flex: 2, child: Text(student['phone']!, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.blueGrey))),
          _badge(statusTxt, statusColor),
          const SizedBox(width: 10),
          Icon(Icons.more_vert, size: 18, color: Colors.grey[400]),
        ],
      ),
    );
  }

  Widget _badge(String txt, Color col) => Container(width: 75, padding: const EdgeInsets.symmetric(vertical: 6), decoration: BoxDecoration(color: col.withOpacity(0.1), borderRadius: BorderRadius.circular(6)), child: Center(child: Text(txt, style: TextStyle(color: col, fontSize: 9, fontWeight: FontWeight.bold))));

  Widget _actionButton(String txt, IconData icon, Color col, VoidCallback onTap) => ElevatedButton.icon(
    onPressed: onTap,
    icon: Icon(icon, size: 16),
    label: Text(txt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
    style: ElevatedButton.styleFrom(backgroundColor: col, foregroundColor: Colors.white, elevation: 2, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
  );

  Widget _buildRightSidebar(bool isAr, bool isDark) {
    int absentTotal = [...boys, ...girls].where((s) => s['status'] == 'absent').length;
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1A233A) : Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isAr ? "إحصائيات التواصل" : "Contact Stats", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 25),
          _statRow(isAr ? "تم التواصل معهم" : "Contacted", "${_contactedStudents.length}", Colors.green),
          _statRow(isAr ? "متبقي للمتابعة" : "Pending", "${absentTotal - _contactedStudents.length}", Colors.red),
          const Divider(height: 40),
          _buildSystemHealth(isAr),
          const Spacer(),
          _aiPanel(isAr),
        ],
      ),
    );
  }

  Widget _statRow(String label, String val, Color col) => Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)), Text(val, style: TextStyle(fontWeight: FontWeight.bold, color: col, fontSize: 18))]));

  Widget _buildSystemHealth(bool isAr) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(isAr ? "استجابة النظام" : "System Response", style: const TextStyle(fontSize: 11, color: Colors.grey)), const SizedBox(height: 10), LinearProgressIndicator(value: 0.95, color: Colors.teal, backgroundColor: Colors.teal.withOpacity(0.1), minHeight: 4, borderRadius: BorderRadius.circular(10))]);

  Widget _aiPanel(bool isAr) => Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.blue.withOpacity(0.05), borderRadius: BorderRadius.circular(10)), child: Row(children: [const Icon(Icons.info_outline, color: Colors.blue, size: 16), const SizedBox(width: 10), Expanded(child: Text(isAr ? "تم تحديث البيانات تلقائياً." : "Data updated automatically.", style: const TextStyle(fontSize: 10, color: Colors.blueGrey)))]));
}