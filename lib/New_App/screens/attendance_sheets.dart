import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class AttendanceSheetsScreen extends StatefulWidget {
  const AttendanceSheetsScreen({super.key});

  @override
  State<AttendanceSheetsScreen> createState() => _AttendanceSheetsScreenState();
}

class _AttendanceSheetsScreenState extends State<AttendanceSheetsScreen> {
  // متغيرات الفلترة
  String? selectedYear = "2026";
  String? selectedMonth = "مارس";
  String? selectedDept = "البرمجة";
  String? selectedGender = "الكل";

  // داتا الجدول التجريبية
  final List<Map<String, dynamic>> attendanceData = [
    {"code": "ID-500", "name": "أحمد محمد علي", "gender": "ولد", "payment": "خالص"},
    {"code": "ID-501", "name": "سارة محمود حسن", "gender": "بنت", "payment": "خالص"},
    {"code": "ID-502", "name": "ياسين إبراهيم", "gender": "ولد", "payment": "متبقي"},
    {"code": "ID-503", "name": "ليلى يوسف", "gender": "بنت", "payment": "خالص"},
    {"code": "ID-504", "name": "اسم طالب تجريبي", "gender": "بنت", "payment": "خالص"},
  ];

  // 1. دالة توليد بيانات الـ PDF
  Future<Uint8List> _generatePdfData(PdfPageFormat format) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.cairoRegular();
    final boldFont = await PdfGoogleFonts.cairoBold();

    pdf.addPage(
      pw.Page(
        pageFormat: format,
        theme: pw.ThemeData.withFont(base: font, bold: boldFont),
        build: (pw.Context context) {
          return pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text("تقرير حضور وانصراف المعهد", style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                    pw.Text("تاريخ التصدير: 2026", style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
                  ],
                ),
                pw.Divider(thickness: 1),
                pw.SizedBox(height: 10),
                pw.Text("القسم: $selectedDept | الشهر: $selectedMonth", style: pw.TextStyle(fontSize: 12)),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  border: pw.TableBorder.all(color: PdfColors.grey400),
                  headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold),
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.indigo700),
                  cellAlignment: pw.Alignment.centerRight,
                  data: <List<String>>[
                    ['الكود', 'الاسم', 'النوع', 'الموقف المالي'],
                    ...attendanceData.map((st) => [
                      st['code'].toString(),
                      st['name'].toString(),
                      st['gender'].toString(),
                      st['payment'].toString()
                    ]).toList(),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
    return pdf.save();
  }

  // 2. دالة الطباعة وتصدير PDF (تفتح نافذة الطباعة في المتصفح)
  Future<void> _handlePrintAndExport() async {
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => _generatePdfData(format),
        name: 'تقرير_الحضور_$selectedDept',
      );
    } catch (e) {
      debugPrint("خطأ: $e");
    }
  }

  // 3. دالة إرسال للريسبشن
  void _sendToReception() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("تم إرسال كشف الحضور لمكتب الاستقبال بنجاح ✅", textAlign: TextAlign.center),
        backgroundColor: Colors.indigo,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(20),
      ),
    );
  }

  // 4. دالة تنبيه المانجر
  void _alertManager() {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text("تنبيه الإدارة"),
          content: const Text("هل تريد إرسال إشعار فوري للمدير بخصوص تأخيرات أو مشاكل الدفع في هذا القسم؟"),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("إلغاء")),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("تم إرسال التنبيه للمدير 🔔"), backgroundColor: Colors.orange),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800),
              child: const Text("إرسال التنبيه", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            _buildTopHeader(),
            _buildFilterToolbar(),
            _buildActionButtons(),
            Expanded(child: _buildReportTable()),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 40, 25, 15),
      color: Colors.white,
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("وحدة التقارير الذكية", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2B3674))),
              Text("إدارة شؤون الطلاب والمتابعة", style: TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          Icon(Icons.analytics_outlined, color: Colors.indigo, size: 28),
        ],
      ),
    );
  }

  Widget _buildFilterToolbar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: Row(
        children: [
          _buildDropdown("السنة", ["2026"], selectedYear),
          const SizedBox(width: 15),
          _buildDropdown("الشهر", ["مارس"], selectedMonth),
          const SizedBox(width: 15),
          _buildDropdown("القسم", ["البرمجة"], selectedDept),
          const SizedBox(width: 15),
          _buildDropdown("النوع", ["الكل", "بنات", "ولاد"], selectedGender),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      child: Row(
        children: [
          _styledButton("تصدير PDF", Icons.picture_as_pdf, Colors.redAccent, _handlePrintAndExport),
          const SizedBox(width: 10),
          _styledButton("طباعة", Icons.print, const Color(0xFF607D8B), _handlePrintAndExport),
          const SizedBox(width: 10),
          _styledButton("إرسال للريسبشن", Icons.send_rounded, Colors.indigo, _sendToReception),
          const SizedBox(width: 10),
          _styledButton("تنبيه المانجر", Icons.admin_panel_settings, Colors.orange.shade800, _alertManager),
          const Spacer(),
          Text("نتائج: $selectedDept", style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildReportTable() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF7F9FF)),
            columns: const [
              DataColumn(label: Text("كود الطالب", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("الاسم", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("النوع", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("الموقف المالي", style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text("تواصل", style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: attendanceData.map((data) => DataRow(cells: [
              DataCell(Text(data['code'])),
              DataCell(Text(data['name'])),
              DataCell(Text(data['gender'])),
              DataCell(Icon(
                data['payment'] == "خالص" ? Icons.check_circle : Icons.error,
                color: data['payment'] == "خالص" ? Colors.green : Colors.red,
                size: 22,
              )),
              DataCell(Row(
                children: [
                  _circleAction(Icons.phone, Colors.blue),
                  const SizedBox(width: 8),
                  _circleAction(Icons.chat_bubble, Colors.green),
                ],
              )),
            ])).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextButton(
        onPressed: () {},
        child: const Text("تسجيل الخروج ←", style: TextStyle(color: Colors.redAccent, fontSize: 12)),
      ),
    );
  }

  Widget _buildDropdown(String label, List<String> items, String? value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.blueGrey, fontWeight: FontWeight.bold)),
        DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            icon: const Icon(Icons.keyboard_arrow_down, size: 16),
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 12)))).toList(),
            onChanged: (v) {},
          ),
        ),
      ],
    );
  }

  Widget _styledButton(String text, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 14, color: Colors.white),
      label: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11)),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  Widget _circleAction(IconData icon, Color col) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: col.withOpacity(0.1), shape: BoxShape.circle),
      child: Icon(icon, size: 14, color: col),
    );
  }
}