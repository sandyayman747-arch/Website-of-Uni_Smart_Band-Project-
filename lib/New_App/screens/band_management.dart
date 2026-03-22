import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class BandManagementPage extends StatefulWidget {
  const BandManagementPage({super.key});

  @override
  State<BandManagementPage> createState() => _BandManagementPageState();
}

class _BandManagementPageState extends State<BandManagementPage> {
  final List<String> _departments = ["AI", "Programming", "Maintenance"];
  String _searchQuery = "";

  // قائمة الطلاب الديناميكية
  final List<Map<String, String>> _students = [
    {"id": "2024101", "name": "Ahmed Mohamed", "dept": "AI", "status": "Active"},
    {"id": "2024105", "name": "Sara Ahmed", "dept": "Programming", "status": "Active"},
    {"id": "2024110", "name": "Yassin Omar", "dept": "Maintenance", "status": "Pending"},
    {"id": "2024114", "name": "Omar Khaled", "dept": "Maintenance", "status": "Active"},
    {"id": "2024115", "name": "Layla Youssef", "dept": "Programming", "status": "Inactive"},
    {"id": "2024120", "name": "Mahmoud Ibrahim", "dept": "AI", "status": "Active"},
    {"id": "2024125", "name": "Mariam Ali", "dept": "Programming", "status": "Active"},
    {"id": "2024130", "name": "Youssef Hassan", "dept": "Maintenance", "status": "Pending"},
  ];

  // دالة تصدير PDF
  Future<void> _exportToPDF() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("MICA School - Band Management Report", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 20),
              pw.TableHelper.fromTextArray(
                headers: ['ID', 'Name', 'Department', 'Status'],
                data: _students.map((s) => [s['id'], s['name'], s['dept'], s['status']]).toList(),
              ),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // نافذة إضافة/ربط سوار جديد
  void _showAddStudentDialog() {
    String name = "";
    String id = "";
    String selectedDept = _departments[0];
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: theme.cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text("Link New Band", style: TextStyle(color: theme.textTheme.titleLarge?.color)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField("Student Name", (v) => name = v, theme),
              _buildDialogField("Student ID", (v) => id = v, theme),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                dropdownColor: theme.cardColor,
                isExpanded: true,
                value: selectedDept,
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                decoration: InputDecoration(
                  labelText: "Department",
                  labelStyle: TextStyle(color: theme.hintColor),
                ),
                items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (v) => setDialogState(() => selectedDept = v!),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                if (name.isNotEmpty && id.isNotEmpty) {
                  setState(() => _students.add({"id": id, "name": name, "dept": selectedDept, "status": "Active"}));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
              child: const Text("Save & Link", style: TextStyle(color: Colors.white)),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final filteredStudents = _students.where((s) => s['name']!.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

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
                Text("Smart Band Manager", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color)),
                Row(
                  children: [
                    IconButton(onPressed: _exportToPDF, icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent)),
                    const SizedBox(width: 10),
                    ElevatedButton.icon(
                      onPressed: _showAddStudentDialog,
                      icon: const Icon(Icons.add_link),
                      label: const Text("Link New Band"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Stat Cards
            Row(
              children: [
                _buildStatCard("12", "Missing", Icons.warning, Colors.orange, theme),
                const SizedBox(width: 15),
                _buildStatCard("45", "Unlinked", Icons.link_off, Colors.redAccent, theme),
              ],
            ),
            const SizedBox(height: 25),

            // Search Bar
            TextField(
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
              decoration: InputDecoration(
                hintText: "Search for a student...",
                hintStyle: TextStyle(color: theme.hintColor),
                prefixIcon: Icon(Icons.search, color: theme.hintColor),
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            const SizedBox(height: 20),

            // Table Section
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
                      constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 50),
                      child: DataTable(
                        columnSpacing: 0,
                        horizontalMargin: 20,
                        headingRowColor: MaterialStateProperty.all(Colors.blueAccent.withOpacity(0.1)),
                        columns: [
                          _buildHeaderColumn(theme, "Student"),
                          _buildHeaderColumn(theme, "ID/Dept"),
                          _buildHeaderColumn(theme, "Status"),
                          _buildHeaderColumn(theme, "Actions"),
                        ],
                        rows: filteredStudents.asMap().entries.map((entry) {
                          final s = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(
                                  Row(
                                    children: [
                                      const CircleAvatar(radius: 12, child: Icon(Icons.person, size: 14)),
                                      const SizedBox(width: 10),
                                      Text(s['name']!, style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontWeight: FontWeight.w500)),
                                    ],
                                  )
                              ),
                              DataCell(Text("${s['id']} - ${s['dept']}", style: TextStyle(color: theme.hintColor, fontSize: 12))),
                              DataCell(_buildStatusBadge(s['status']!, theme)),
                              DataCell(
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                    onPressed: () => setState(() => _students.remove(s)),
                                  )
                              ),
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
        label: Expanded(child: Text(label, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)))
    );
  }

  Widget _buildStatCard(String val, String label, IconData icon, Color color, ThemeData theme) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: theme.brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade100),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 15),
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(val, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color)),
                  Text(label, style: TextStyle(fontSize: 12, color: theme.hintColor)),
                ]
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status, ThemeData theme) {
    Color color = status == "Active" ? Colors.green : (status == "Pending" ? Colors.orange : Colors.grey);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }
}