import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ExamSchedulePage extends StatefulWidget {
  const ExamSchedulePage({Key? key}) : super(key: key);

  @override
  State<ExamSchedulePage> createState() => _ExamSchedulePageState();
}

class _ExamSchedulePageState extends State<ExamSchedulePage> {
  final List<Map<String, dynamic>> _examData = [
    {"day": "Sat", "date": "2026-05-02", "time": "9:00 - 11:00", "subject": "Arabic", "grade": "3rd Sec", "type": "Theoretical"},
    {"day": "Sun", "date": "2026-05-03", "time": "9:00 - 11:00", "subject": "English", "grade": "3rd Sec", "type": "Theoretical"},
    {"day": "Mon", "date": "2026-05-04", "time": "9:00 - 11:00", "subject": "Mathematics", "grade": "3rd Sec", "type": "Theoretical"},
    {"day": "Tue", "date": "2026-05-05", "time": "9:00 - 11:00", "subject": "Mechanics", "grade": "3rd Sec", "type": "Theoretical"},
    {"day": "Wed", "date": "2026-05-06", "time": "9:00 - 11:00", "subject": "Engineering Drawing", "grade": "3rd Sec", "type": "Theoretical"},
    {"day": "Thu", "date": "2026-05-07", "time": "9:00 - 11:00", "subject": "AI Theory", "grade": "3rd Sec", "type": "Theoretical"},
    {"day": "Sat", "date": "2026-05-09", "time": "9:00 - 12:00", "subject": "Maintenance Practical", "grade": "3rd Sec", "type": "Practical"},
    {"day": "Sun", "date": "2026-05-10", "time": "9:00 - 12:00", "subject": "AI Practical", "grade": "3rd Sec", "type": "Practical"},
    {"day": "Mon", "date": "2026-05-11", "time": "9:00 - 12:00", "subject": "Programming Practical", "grade": "3rd Sec", "type": "Practical"},
  ];

  void _showAddExamDialog() {
    String subject = "";
    String date = "";
    String time = "9:00 - 11:00";
    String day = "";
    String grade = "3rd Sec";
    String type = "Theoretical";

    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Add New Exam Entry", style: TextStyle(color: theme.textTheme.titleLarge?.color)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogField("Subject Name", (v) => subject = v, theme),
                _buildDialogField("Day (e.g. Sat)", (v) => day = v, theme),
                _buildDialogField("Date (YYYY-MM-DD)", (v) => date = v, theme),
                _buildDialogField("Time", (v) => time = v, theme),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: grade,
                  dropdownColor: theme.cardColor,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  items: ["1st Sec", "2nd Sec", "3rd Sec"].map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                  onChanged: (v) => setDialogState(() => grade = v!),
                  decoration: InputDecoration(labelText: "Grade", labelStyle: TextStyle(color: theme.hintColor)),
                ),
                DropdownButtonFormField<String>(
                  value: type,
                  dropdownColor: theme.cardColor,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                  items: ["Theoretical", "Practical"].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                  onChanged: (v) => setDialogState(() => type = v!),
                  decoration: InputDecoration(labelText: "Type", labelStyle: TextStyle(color: theme.hintColor)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                if (subject.isNotEmpty) {
                  setState(() => _examData.add({"day": day, "date": date, "time": time, "subject": subject, "grade": grade, "type": type}));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Save", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDialogField(String label, Function(String) onChanged, ThemeData theme) {
    return TextField(
      onChanged: onChanged,
      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: theme.hintColor),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: theme.dividerColor)),
      ),
    );
  }

  Future<void> _exportToPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(12),
              decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFF8BC34A)),
              child: pw.Center(child: pw.Text("Final Exam Schedule - 2026", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: PdfColors.white))),
            ),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(width: 0.5, color: PdfColors.grey300),
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFF1F8E9)),
                  children: ["Day", "Date", "Subject", "Grade", "Type"].map((h) => pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Center(child: pw.Text(h, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))))).toList(),
                ),
                ..._examData.map((e) => pw.TableRow(
                  decoration: pw.BoxDecoration(color: e['type'] == "Theoretical" ? const PdfColor.fromInt(0xFFFFFDE7) : PdfColors.white),
                  children: [e['day'], e['date'], e['subject'], e['grade'], e['type']].map((t) => pw.Padding(padding: const pw.EdgeInsets.all(6), child: pw.Center(child: pw.Text(t.toString())))).toList(),
                )).toList(),
              ],
            ),
          ];
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Exam Schedule", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color)),
                Row(
                  children: [
                    IconButton(onPressed: _exportToPDF, icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent)),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: _showAddExamDialog,
                      icon: const Icon(Icons.add),
                      label: const Text("Add Exam"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),

            // الجدول بعد التعديل ليمتد بالكامل
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: isDark ? Colors.white10 : Colors.grey.shade200),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.05), blurRadius: 10)],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
                      child: DataTable(
                        // التعديل السحري هنا لجعل الجدول يملأ العرض
                        columnSpacing: 0,
                        horizontalMargin: 20,
                        headingRowColor: MaterialStateProperty.all(Colors.green.withOpacity(0.1)),
                        columns: [
                          _buildHeaderColumn(theme, "Day/Date"),
                          _buildHeaderColumn(theme, "Subject"),
                          _buildHeaderColumn(theme, "Type"),
                          _buildHeaderColumn(theme, "Action"),
                        ],
                        rows: _examData.asMap().entries.map((entry) {
                          int idx = entry.key;
                          var e = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(Text("${e['day']} ${e['date']}", style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
                              DataCell(Text(e['subject'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
                              DataCell(_buildTypeBadge(e['type'])),
                              DataCell(IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                onPressed: () => setState(() => _examData.removeAt(idx)),
                              )),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  DataColumn _buildHeaderColumn(ThemeData theme, String label) {
    return DataColumn(
      label: Expanded( // لجعل عناوين الأعمدة تتوزع بالتساوي
        child: Text(label, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildTypeBadge(String type) {
    bool isTheo = type == "Theoretical";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isTheo ? Colors.orange.withOpacity(0.15) : Colors.blue.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isTheo ? Colors.orange.withOpacity(0.5) : Colors.blue.withOpacity(0.5), width: 1),
      ),
      child: Text(
        type,
        style: TextStyle(color: isTheo ? Colors.orange : Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }
}