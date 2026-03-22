import 'package:flutter/material.dart';

class GradesEntryPage extends StatefulWidget {
  const GradesEntryPage({super.key});

  @override
  State<GradesEntryPage> createState() => _GradesEntryPageState();
}

class _GradesEntryPageState extends State<GradesEntryPage> {
  // القوائم الخاصة بالمواد
  final List<String> theoreticalSubjects = ["Project Management", "Arabic", "English", "Engineering Drawing", "Mechanics"];
  final List<String> practicalSubjects = ["Programming", "AI", "Maintenance"];

  String selectedSubject = "Programming";
  String selectedSemester = "First Term";
  String selectedLevel = "Level 3";

  // بيانات الطلاب مع المتحكمات
  List<Map<String, dynamic>> students = [
    {"id": "11342", "name": "Mostafa Mohamed Said", "mid": TextEditingController(text: "20"), "prac": TextEditingController(text: "10"), "fin": TextEditingController(text: "70")},
    {"id": "11020", "name": "Haneen Hussein Desouky", "mid": TextEditingController(text: "18"), "prac": TextEditingController(text: "9"), "fin": TextEditingController(text: "65")},
    {"id": "11034", "name": "Sondos Ayman Hashem", "mid": TextEditingController(text: "15"), "prac": TextEditingController(text: "8"), "fin": TextEditingController(text: "60")},
    {"id": "11042", "name": "Fatma Fahd Badr", "mid": TextEditingController(text: "20"), "prac": TextEditingController(text: "10"), "fin": TextEditingController(text: "70")},
  ];

  // وظيفة حساب المجموع
  int calculateTotal(int index) {
    int mid = int.tryParse(students[index]['mid'].text) ?? 0;
    int fin = int.tryParse(students[index]['fin'].text) ?? 0;
    int prac = isPractical() ? (int.tryParse(students[index]['prac'].text) ?? 0) : 0;
    return mid + fin + prac;
  }

  // هل المادة المختارة عملي؟
  bool isPractical() => practicalSubjects.contains(selectedSubject);

  @override
  Widget build(BuildContext context) {
    // استخدام ألوان الثيم بدلاً من الألوان الثابتة
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // خلفية متغيرة حسب الثيم
      body: Column(
        children: [
          _buildHeader(theme),
          _buildFilters(theme),
          Expanded(child: _buildGradesTable(theme)),
          _buildFooter(theme),
        ],
      ),
    );
  }

  Widget _buildHeader(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 50, 25, 20),
      color: theme.cardColor, // يتغير للرمادي الغامق في الدارك مود
      child: Row(
        children: [
          const Icon(Icons.edit_note, color: Colors.blueAccent, size: 35),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                  "Grades Entry",
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.titleLarge?.color // لون النص يتغير تلقائياً
                  )
              ),
              Text(
                  "Record student marks for theoretical and practical subjects",
                  style: TextStyle(color: theme.hintColor, fontSize: 12)
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: theme.cardColor.withOpacity(0.6),
          border: Border(bottom: BorderSide(color: theme.dividerColor))
      ),
      child: Row(
        children: [
          _filterDrop(theme, "Subject", [...practicalSubjects, ...theoreticalSubjects], selectedSubject, (v) => setState(() => selectedSubject = v!)),
          const SizedBox(width: 20),
          _filterDrop(theme, "Semester", ["First Term", "Second Term"], selectedSemester, (v) => setState(() => selectedSemester = v!)),
          const SizedBox(width: 20),
          _filterDrop(theme, "Level", ["Level 1", "Level 2", "Level 3"], selectedLevel, (v) => setState(() => selectedLevel = v!)),
          const Spacer(),
          ElevatedButton.icon(
            onPressed: () => setState(() {}),
            icon: const Icon(Icons.sync, size: 18),
            label: const Text("Load List"),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15)
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradesTable(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.05),
                blurRadius: 10
            )
          ]
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            child: DataTable(
              headingRowColor: MaterialStateProperty.all(Colors.blue.withOpacity(0.1)),
              dataRowHeight: 60,
              columns: [
                DataColumn(label: Text("Seat No", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Student Name", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Mid (20)", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
                if (isPractical()) DataColumn(label: Text("Prac (10)", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Final", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
                DataColumn(label: Text("Total", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold))),
              ],
              rows: List.generate(students.length, (index) {
                int total = calculateTotal(index);
                return DataRow(cells: [
                  DataCell(Text(students[index]['id'])),
                  DataCell(Text(students[index]['name'])),
                  DataCell(_gradeField(theme, students[index]['mid'])),
                  if (isPractical()) DataCell(_gradeField(theme, students[index]['prac'])),
                  DataCell(_gradeField(theme, students[index]['fin'])),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(5)
                    ),
                    child: Text(
                        "$total",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.greenAccent)
                    ),
                  )),
                ]);
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: theme.cardColor,
          border: Border(top: BorderSide(color: theme.dividerColor))
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => setState(() {
              for (var s in students) {
                s['mid'].clear(); s['prac'].clear(); s['fin'].clear();
              }
            }),
            child: const Text("Clear All Fields", style: TextStyle(color: Colors.redAccent)),
          ),
          const SizedBox(width: 25),
          ElevatedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Grades Posted Successfully!"), backgroundColor: Colors.green)
              );
            },
            icon: const Icon(Icons.cloud_upload),
            label: const Text("Save & Post Grades"),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
            ),
          ),
        ],
      ),
    );
  }

  Widget _gradeField(ThemeData theme, TextEditingController controller) {
    return SizedBox(
      width: 60,
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        onChanged: (v) => setState(() {}),
        style: TextStyle(color: theme.textTheme.bodyLarge?.color),
        decoration: InputDecoration(
          filled: true,
          fillColor: theme.brightness == Brightness.dark ? Colors.white10 : Colors.grey[100],
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _filterDrop(ThemeData theme, String label, List<String> items, String value, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: theme.hintColor)),
        DropdownButton<String>(
          value: value,
          dropdownColor: theme.cardColor, // مهم جداً عشان القائمة المنسدلة تظهر بلون غامق في الدارك مود
          style: TextStyle(color: theme.textTheme.bodyMedium?.color, fontSize: 13),
          underline: Container(height: 1, color: Colors.blueAccent),
          items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}