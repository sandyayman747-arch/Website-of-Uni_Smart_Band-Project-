
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  String staffTypeFilter = "All";
  String staffDeptFilter = "All";
  String attendanceFilter = "All";
  String genderFilter = "All";

  List<Map<String, dynamic>> staffData = [
    {"id": "T001", "name": "Dr. Ahmed Samy", "role": "Teacher", "dept": "AI", "status": "Present", "phone": "01012345678", "gender": "Male"},
    {"id": "T002", "name": "Eng. Sara Ali", "role": "Teacher", "dept": "Programming", "status": "Late", "phone": "01233445566", "gender": "Female"},
    {"id": "A001", "name": "Mr. Yasser Nour", "role": "Admin", "dept": "Management", "status": "Present", "phone": "01122334455", "gender": "Male"},
    {"id": "S001", "name": "Kareem Saad", "role": "Security", "dept": "Maintenance", "status": "Absent", "phone": "01599887744", "gender": "Male"},
    {"id": "T003", "name": "Dr. Khaled Nour", "role": "Teacher", "dept": "Cyber", "status": "Present", "phone": "01099887766", "gender": "Male"},
    {"id": "T004", "name": "Eng. Mona Hassan", "role": "Teacher", "dept": "Programming", "status": "Present", "phone": "01044556677", "gender": "Female"},
    {"id": "A002", "name": "Ms. Reem Ali", "role": "Admin", "dept": "Management", "status": "Present", "phone": "01200998877", "gender": "Female"},
    {"id": "T005", "name": "Dr. Omar Farouk", "role": "Teacher", "dept": "AI", "status": "Late", "phone": "01144332211", "gender": "Male"},
  ];

  // تم الإبقاء على البيانات الأساسية لكن تم حذف قسم السجل من الواجهة
  List<String> activities = [
    "Dr. Ahmed Samy started 'Machine Learning' in Lab 101",
    "Security Shift Change: Kareem Saad (Night Shift)",
    "New Staff Added: Dr. Omar Farouk (AI Dept)"
  ];

  final List<Map<String, dynamic>> scheduleData = [
    {"subject": "Machine Learning", "teacher": "Dr. Ahmed Samy", "location": "Lab 101", "time": "09:00 AM - 11:00 AM", "day": "Sunday"},
    {"subject": "Flutter Mobile", "teacher": "Eng. Sara Ali", "location": "Lab 205", "time": "11:30 AM - 01:30 PM", "day": "Sunday"},
    {"subject": "Python Basics", "teacher": "Eng. Mona Hassan", "location": "Class 302", "time": "09:00 AM - 10:30 AM", "day": "Monday"},
    {"subject": "Cyber Security", "teacher": "Dr. Khaled Nour", "location": "Lab 104", "time": "12:00 PM - 02:00 PM", "day": "Monday"},
    {"subject": "Database Systems", "teacher": "Dr. Omar Farouk", "location": "Class 105", "time": "02:00 PM - 04:00 PM", "day": "Tuesday"},
    {"subject": "Network Security", "teacher": "Dr. Khaled Nour", "location": "Lab 101", "time": "08:00 AM - 10:00 AM", "day": "Wednesday"},
    {"subject": "UI/UX Design", "teacher": "Eng. Sara Ali", "location": "Lab 202", "time": "10:30 AM - 12:30 PM", "day": "Wednesday"},
  ];

  void _addNewStaffDialog(bool isAr, bool isDark) {
    String newName = "";
    String newPhone = "";
    String newRole = "Teacher";
    String newDept = "AI";
    String newGender = "Male";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        title: Row(
          children: [
            const Icon(Icons.person_add, color: Colors.blueAccent, size: 20),
            const SizedBox(width: 10),
            Text(isAr ? "إضافة كادر جديد" : "Add New Staff member", style: const TextStyle(fontSize: 16)),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: isAr ? "الاسم بالكامل" : "Full Name",
                  prefixIcon: const Icon(Icons.badge, size: 18),
                ),
                onChanged: (v) => newName = v,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: isAr ? "رقم الهاتف" : "Phone Number",
                  prefixIcon: const Icon(Icons.phone, size: 18),
                ),
                onChanged: (v) => newPhone = v,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: newRole,
                decoration: InputDecoration(labelText: isAr ? "الوظيفة" : "Role"),
                items: ["Teacher", "Admin", "Security"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => newRole = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: newDept,
                decoration: InputDecoration(labelText: isAr ? "القسم" : "Department"),
                items: ["AI", "Programming", "Management", "Cyber", "Maintenance"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => newDept = v!,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: newGender,
                decoration: InputDecoration(labelText: isAr ? "النوع" : "Gender"),
                items: ["Male", "Female"].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => newGender = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isAr ? "إلغاء" : "Cancel", style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () {
              if (newName.isNotEmpty && newPhone.isNotEmpty) {
                setState(() {
                  staffData.add({
                    "id": "ST${staffData.length + 1}",
                    "name": newName,
                    "role": newRole,
                    "dept": newDept,
                    "status": "Present",
                    "phone": newPhone,
                    "gender": newGender
                  });
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAr ? "تمت إضافة الموظف بنجاح" : "Staff member added successfully!")),
                );
              }
            },
            child: Text(isAr ? "حفظ البيانات" : "Save Data", style: const TextStyle(color: Colors.white, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isAr = lp.isArabic;
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 25),
        child: Column(
          crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            _buildHeader(isAr, isDark),
            const SizedBox(height: 25),
            _buildStaffStats(isAr, isDark),
            const SizedBox(height: 40),

            _buildSectionTitle(isAr ? "دليل الموظفين الشامل" : "Comprehensive Staff Directory", Icons.badge, isAr, isDark),
            const SizedBox(height: 12),
            _buildFilterBar(isAr, isDark),
            _buildStaffTable(isAr, isDark),
            const SizedBox(height: 40),

            _buildSectionTitle(isAr ? "جدول المحاضرات واللابات" : "Academic Schedule & Lab Rotation", Icons.calendar_month, isAr, isDark),
            const SizedBox(height: 12),
            _buildScheduleTable(isAr, isDark),
            const SizedBox(height: 30),
            // تم حذف _buildSideLog من هنا بناءً على طلبك
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isAr, bool isDark) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Column(crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        Text(isAr ? "شؤون الموظفين" : "Staff Management",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
        Text(isAr ? "بيانات المدرسين والجدول الأكاديمي" : "Full teachers data and academic schedule",
            style: TextStyle(color: isDark ? Colors.white38 : Colors.grey[500], fontSize: 12)),
      ]),
      ElevatedButton.icon(
          onPressed: () => _addNewStaffDialog(isAr, isDark),
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
          label: Text(isAr ? "إضافة موظف جديد" : "Add New Staff", style: const TextStyle(color: Colors.white, fontSize: 13)),
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
          )
      ),
    ],
  );

  Widget _buildStaffStats(bool isAr, bool isDark) => Row(children: [
    _buildStatCard(isAr ? "إجمالي الكادر" : "Total Staff", staffData.length.toString(), Colors.blueAccent, isAr, isDark),
    const SizedBox(width: 15),
    _buildStatCard(isAr ? "الحضور اليوم" : "Present Today", staffData.where((e)=>e['status']=="Present").length.toString(), Colors.greenAccent, isAr, isDark),
    const SizedBox(width: 15),
    // تم تغيير "On Leave" إلى "Absent" هنا
    _buildStatCard(isAr ? "غائبون" : "Absent", staffData.where((e)=>e['status']=="Absent").length.toString(), Colors.orangeAccent, isAr, isDark),
  ]);

  Widget _buildFilterBar(bool isAr, bool isDark) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
    decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
    ),
    child: Wrap(
      spacing: 15,
      children: [
        _buildFilterItem(isAr ? "الوظيفة" : "Role", staffTypeFilter, ["All", "Teacher", "Admin", "Security"], (v)=>setState(()=>staffTypeFilter=v!), isDark),
        _buildFilterItem(isAr ? "القسم" : "Dept", staffDeptFilter, ["All", "AI", "Programming", "Management", "Cyber", "Maintenance"], (v)=>setState(()=>staffDeptFilter=v!), isDark),
        // تم تغيير "Absent" ليكون هو الخيار المتاح بدلاً من أي شيء آخر لو لزم الأمر
        _buildFilterItem(isAr ? "الحالة" : "Status", attendanceFilter, ["All", "Present", "Absent", "Late"], (v)=>setState(()=>attendanceFilter=v!), isDark),
        _buildFilterItem(isAr ? "النوع" : "Gender", genderFilter, ["All", "Male", "Female"], (v)=>setState(()=>genderFilter=v!), isDark),
      ],
    ),
  );

  Widget _buildStaffTable(bool isAr, bool isDark) {
    var filtered = staffData.where((s) {
      if (staffTypeFilter != "All" && s['role'] != staffTypeFilter) return false;
      if (staffDeptFilter != "All" && s['dept'] != staffDeptFilter) return false;
      if (attendanceFilter != "All" && s['status'] != attendanceFilter) return false;
      if (genderFilter != "All" && s['gender'] != genderFilter) return false;
      return true;
    }).toList();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
      ),
      child: DataTable(
        horizontalMargin: 15,
        columnSpacing: 20,
        headingTextStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
        dataTextStyle: TextStyle(color: isDark ? Colors.white60 : Colors.black87, fontSize: 12),
        columns: [
          DataColumn(label: Text(isAr ? "الاسم" : "NAME")),
          DataColumn(label: Text(isAr ? "القسم" : "DEPT")),
          DataColumn(label: Text(isAr ? "التليفون" : "PHONE")),
          DataColumn(label: Text(isAr ? "الحالة" : "STATUS")),
        ],
        rows: filtered.map((s) => DataRow(cells: [
          DataCell(Text(s['name'], style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87))),
          DataCell(Text(s['dept'])),
          DataCell(Text(s['phone'])),
          DataCell(_buildAttendanceChip(s['status'], isDark)),
        ])).toList(),
      ),
    );
  }

  Widget _buildScheduleTable(bool isAr, bool isDark) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
    ),
    child: DataTable(
      horizontalMargin: 15,
      headingRowColor: MaterialStateProperty.all(isDark ? Colors.white.withOpacity(0.02) : Colors.grey[50]),
      columns: [
        DataColumn(label: Text(isAr ? "المادة" : "SUBJECT")),
        DataColumn(label: Text(isAr ? "المدرس" : "TEACHER")),
        DataColumn(label: Text(isAr ? "المكان" : "LOCATION")),
        DataColumn(label: Text(isAr ? "التوقيت" : "TIME SLOT")),
      ],
      rows: scheduleData.map((sch) => DataRow(cells: [
        DataCell(Text(sch['subject'], style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12))),
        DataCell(Text(sch['teacher'], style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontSize: 12))),
        DataCell(Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
              color: sch['location'].contains("Lab")
                  ? (isDark ? Colors.purple.withOpacity(0.15) : Colors.purple[50])
                  : (isDark ? Colors.orange.withOpacity(0.15) : Colors.orange[50]),
              borderRadius: BorderRadius.circular(5)
          ),
          child: Text(sch['location'], style: TextStyle(color: sch['location'].contains("Lab") ? Colors.purpleAccent : Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 10)),
        )),
        DataCell(Text(sch['time'], style: const TextStyle(fontSize: 11, color: Colors.grey))),
      ])).toList(),
    ),
  );

  Widget _buildStatCard(String t, String v, Color c, bool isAr, bool isDark) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
      ),
      child: Column(crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
        Text(t, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 11)),
        const SizedBox(height: 5),
        Text(v, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: c)),
      ]),
    ),
  );

  Widget _buildAttendanceChip(String s, bool isDark) {
    Color c = s=="Present"?Colors.greenAccent:(s=="Absent"?Colors.redAccent:Colors.orangeAccent);
    return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: c.withOpacity(isDark ? 0.2 : 0.1), borderRadius: BorderRadius.circular(15)),
        child: Text(s, style: TextStyle(color: c, fontSize: 10, fontWeight: FontWeight.bold))
    );
  }

  Widget _buildSectionTitle(String t, IconData i, bool isAr, bool isDark) => Row(children: [Icon(i, color: Colors.blueAccent, size: 20), const SizedBox(width: 10), Text(t, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87))]);

  Widget _buildFilterItem(String l, String v, List<String> items, Function(String?) onC, bool isDark) => Row(mainAxisSize: MainAxisSize.min, children: [
    Text("$l: ", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: isDark ? Colors.white70 : Colors.black87)),
    DropdownButtonHideUnderline(
      child: DropdownButton<String>(
          value: v,
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          style: TextStyle(color: isDark ? Colors.blueAccent : Colors.blue, fontSize: 11, fontWeight: FontWeight.bold),
          items: items.map((e)=>DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: onC
      ),
    ),
  ]);
}