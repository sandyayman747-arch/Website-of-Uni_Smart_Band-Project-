import 'package:flutter/material.dart';

class StudentAffairsPage extends StatefulWidget {
  const StudentAffairsPage({super.key});

  @override
  State<StudentAffairsPage> createState() => _StudentAffairsScreenState();
}

class _StudentAffairsScreenState extends State<StudentAffairsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // 1. بيانات لوحة الشرف
  final List<Map<String, dynamic>> _honorsData = [
    {"seat": "11342", "name": "Mostafa Mohamed Said", "dept": "AI Systems", "class": "3A", "lab": "Lab.2 G.3", "total": "600", "percent": "100", "rank": "1"},
    {"seat": "11020", "name": "Haneen Hussein Desouky", "dept": "AI Systems", "class": "3G", "lab": "Lab.8 G.1", "total": "600", "percent": "100", "rank": "1"},
    {"seat": "11034", "name": "Sondos Ayman Hashem", "dept": "AI Systems", "class": "3G", "lab": "Lab.8 G.1", "total": "600", "percent": "100", "rank": "1"},
    {"seat": "11042", "name": "Fatma Fahd Badr", "dept": "AI Systems", "class": "3G", "lab": "Lab.8 G.1", "total": "600", "percent": "100", "rank": "1"},
    {"seat": "11029", "name": "Sarah Alaa Abdel Fattah", "dept": "AI Systems", "class": "3G", "lab": "Lab.8 G.1", "total": "599", "percent": "99.83", "rank": "2"},
  ];

  // 2. بيانات التسجيل
  final List<Map<String, dynamic>> _enrollmentData = [
    {"id": "202401", "name": "Ahmed Ali Mansour", "date": "2024-09-01", "status": "Active", "fees": "Paid"},
    {"id": "202402", "name": "Layla Hassan Ibrahem", "date": "2024-09-05", "status": "Active", "fees": "Pending"},
    {"id": "202403", "name": "Youssef Walid", "date": "2024-09-10", "status": "On Leave", "fees": "Paid"},
  ];

  // 3. بيانات الملفات والوثائق
  final List<Map<String, dynamic>> _documentsData = [
    {"doc": "Birth Certificate", "required": "Yes", "submitted": "Yes", "note": "Original"},
    {"doc": "National ID Copy", "required": "Yes", "submitted": "Yes", "note": "Verified"},
    {"doc": "6 Personal Photos", "required": "Yes", "submitted": "No", "note": "Missing 2"},
    {"doc": "High School Diploma", "required": "Yes", "submitted": "No", "note": "Pending"},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  void _showAddStudentDialog() {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: theme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text("Register New Student", style: TextStyle(fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogField("Full Name", Icons.person, theme),
              const SizedBox(height: 15),
              _buildDialogField("Seat Number", Icons.confirmation_number, theme),
              const SizedBox(height: 15),
              _buildDialogField("Department", Icons.school, theme),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogField(String label, IconData icon, ThemeData theme) {
    return TextField(
      style: TextStyle(color: theme.textTheme.bodyLarge?.color),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: theme.hintColor),
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        filled: true,
        fillColor: theme.brightness == Brightness.dark ? Colors.white10 : Colors.grey[100],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Column(
        children: [
          _buildHeader(theme),
          _buildTabBar(theme),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildHonorsTable(theme),
                _buildEnrollmentTable(theme),
                _buildDocumentsTable(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 50, 25, 20),
      color: theme.cardColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Student Affairs", style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color)),
              Text("Comprehensive Student Records", style: TextStyle(color: theme.hintColor, fontSize: 13)),
            ],
          ),
          ElevatedButton.icon(
            onPressed: _showAddStudentDialog,
            icon: const Icon(Icons.person_add),
            label: const Text("Add Student"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      color: theme.cardColor,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blueAccent,
        unselectedLabelColor: theme.hintColor,
        indicatorColor: Colors.blueAccent,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: "Honors List"),
          Tab(text: "Enrollment"),
          Tab(text: "Documents"),
        ],
      ),
    );
  }

  // --- 1. Honors Table (تعديل التمدد) ---
  Widget _buildHonorsTable(ThemeData theme) {
    return _buildTableWrapper(
      theme,
      DataTable(
        columnSpacing: 0,
        horizontalMargin: 20,
        headingRowColor: MaterialStateProperty.all(Colors.blueAccent.withOpacity(0.1)),
        columns: _buildColumns(theme, ["Seat No", "Student Name", "Department", "Class", "Lab", "Total", "%", "Rank", "Actions"]),
        rows: _honorsData.asMap().entries.map((entry) {
          int idx = entry.key;
          var data = entry.value;
          return DataRow(cells: [
            DataCell(Text(data['seat'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['name'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['dept'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['class'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['lab'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(_buildStatusBadge(data['total'], Colors.green)),
            DataCell(_buildStatusBadge(data['percent'], Colors.purple)),
            DataCell(_buildStatusBadge(data['rank'], Colors.orange)),
            DataCell(_buildActions(idx, _honorsData)),
          ]);
        }).toList(),
      ),
    );
  }

  // --- 2. Enrollment Table (تعديل التمدد) ---
  Widget _buildEnrollmentTable(ThemeData theme) {
    return _buildTableWrapper(
      theme,
      DataTable(
        columnSpacing: 0,
        horizontalMargin: 20,
        headingRowColor: MaterialStateProperty.all(Colors.blueAccent.withOpacity(0.1)),
        columns: _buildColumns(theme, ["ID", "Student Name", "Reg. Date", "Status", "Fees", "Actions"]),
        rows: _enrollmentData.asMap().entries.map((entry) {
          int idx = entry.key;
          var data = entry.value;
          return DataRow(cells: [
            DataCell(Text(data['id'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['name'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['date'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(_buildStatusBadge(data['status'], data['status'] == "Active" ? Colors.green : Colors.orange)),
            DataCell(Icon(data['fees'] == "Paid" ? Icons.check_circle : Icons.pending, color: data['fees'] == "Paid" ? Colors.green : Colors.red)),
            DataCell(_buildActions(idx, _enrollmentData)),
          ]);
        }).toList(),
      ),
    );
  }

  // --- 3. Documents Table (تعديل التمدد) ---
  Widget _buildDocumentsTable(ThemeData theme) {
    return _buildTableWrapper(
      theme,
      DataTable(
        columnSpacing: 0,
        horizontalMargin: 20,
        headingRowColor: MaterialStateProperty.all(Colors.blueAccent.withOpacity(0.1)),
        columns: _buildColumns(theme, ["Document Name", "Required", "Submitted", "Notes", "Actions"]),
        rows: _documentsData.asMap().entries.map((entry) {
          int idx = entry.key;
          var data = entry.value;
          return DataRow(cells: [
            DataCell(Text(data['doc'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Text(data['required'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Icon(data['submitted'] == "Yes" ? Icons.check_box : Icons.check_box_outline_blank, color: data['submitted'] == "Yes" ? Colors.blueAccent : theme.hintColor)),
            DataCell(Text(data['note'], style: TextStyle(color: theme.textTheme.bodyMedium?.color))),
            DataCell(Row(
              children: [
                IconButton(icon: const Icon(Icons.file_upload, color: Colors.green, size: 20), onPressed: () {}),
                IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => setState(() => _documentsData.removeAt(idx))),
              ],
            )),
          ]);
        }).toList(),
      ),
    );
  }

  List<DataColumn> _buildColumns(ThemeData theme, List<String> labels) {
    return labels.map((l) => DataColumn(
        label: Expanded(
            child: Text(l, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))
        )
    )).toList();
  }

  Widget _buildStatusBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.4), width: 1),
      ),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 11)),
    );
  }

  Widget _buildActions(int idx, List list) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(icon: const Icon(Icons.edit_outlined, color: Colors.blue, size: 20), onPressed: () {}),
        IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20), onPressed: () => setState(() => list.removeAt(idx))),
      ],
    );
  }

  Widget _buildTableWrapper(ThemeData theme, Widget table) {
    return Container(
      margin: const EdgeInsets.all(20),
      width: double.infinity, // يضمن تمدد الحاوية
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: theme.brightness == Brightness.dark ? Colors.white10 : Colors.grey.shade200),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.05), blurRadius: 10)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 40), // 40 هي مجموع الـ margin اليمين واليسار
            child: SingleChildScrollView(
              child: table,
            ),
          ),
        ),
      ),
    );
  }
}