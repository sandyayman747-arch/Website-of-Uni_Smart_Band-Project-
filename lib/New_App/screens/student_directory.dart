import 'package:flutter/material.dart';

class StudentDirectory extends StatefulWidget {
  const StudentDirectory({super.key});

  @override
  State<StudentDirectory> createState() => _StudentDirectoryState();
}

class _StudentDirectoryState extends State<StudentDirectory> {
  // المتغيرات الخاصة بالبحث والفلترة
  int filterType = 0; // 0: الكل, 1: معامل, 2: فصول
  String searchQuery = "";
  final TextEditingController _searchController = TextEditingController();

  // الداتا الكاملة لـ 15 طالب (ميكا)
  final List<Map<String, String>> students = [
    {"name": "أحمد محمد علي", "dept": "ذكاء اصطناعي", "phone": "01023456789", "loc": "Lab 1", "grade": "3"},
    {"name": "سارة محمود حسن", "dept": "برمجة", "phone": "01122334455", "loc": "Class 2", "grade": "2"},
    {"name": "ياسين إبراهيم كمال", "dept": "ذكاء اصطناعي", "phone": "01233445566", "loc": "Lab 3", "grade": "1"},
    {"name": "ليلى يوسف أحمد", "dept": "برمجة", "phone": "01555667788", "loc": "Class 4", "grade": "3"},
    {"name": "عمر خالد عبد العزيز", "dept": "صيانة (بنين)", "phone": "01099887766", "loc": "Lab 5", "grade": "2"},
    {"name": "مريم مصطفى نور", "dept": "برمجة", "phone": "01112223334", "loc": "Class 1", "grade": "1"},
    {"name": "يوسف تامر جلال", "dept": "صيانة (بنين)", "phone": "01200001111", "loc": "Lab 7", "grade": "3"},
    {"name": "هنا السيد فؤاد", "dept": "ذكاء اصطناعي", "phone": "01066554433", "loc": "Class 3", "grade": "2"},
    {"name": "حمزة رضا عبده", "dept": "صيانة (بنين)", "phone": "01144332211", "loc": "Lab 2", "grade": "1"},
    {"name": "جنى إيهاب منصور", "dept": "برمجة", "phone": "01512341234", "loc": "Class 5", "grade": "3"},
    {"name": "مصطفى وليد سعد", "dept": "ذكاء اصطناعي", "phone": "01298765432", "loc": "Lab 8", "grade": "2"},
    {"name": "نوران محمد رشاد", "dept": "برمجة", "phone": "01011122233", "loc": "Class 2", "grade": "1"},
    {"name": "كريم هاني شاكر", "dept": "صيانة (بنين)", "phone": "01155664422", "loc": "Lab 4", "grade": "3"},
    {"name": "سلمى إبراهيم حلمي", "dept": "ذكاء اصطناعي", "phone": "01277889900", "loc": "Class 5", "grade": "2"},
    {"name": "زياد بدر الدين", "dept": "برمجة", "phone": "01033442211", "loc": "Lab 6", "grade": "1"},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // منطق الفلترة المحدث (البحث بأول حرف + تصنيف المكان)
    List<Map<String, String>> filteredStudents = students.where((s) {
      // التأكد من أن نص البحث ليس فارغاً قبل المقارنة بالحرف الأول
      bool matchesSearch = true;
      if (searchQuery.isNotEmpty) {
        matchesSearch = s['name']!.startsWith(searchQuery);
      }

      bool matchesFilter = true;
      if (filterType == 1) matchesFilter = s['loc']!.contains("Lab");
      if (filterType == 2) matchesFilter = s['loc']!.contains("Class");

      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            // --- الهيدر (البحث والأزرار) ---
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 45,
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => searchQuery = value),
                      style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 14),
                      decoration: InputDecoration(
                        hintText: "ابحث بأول حرف من الاسم...",
                        hintStyle: TextStyle(fontSize: 13, color: isDark ? Colors.white38 : Colors.grey),
                        prefixIcon: const Icon(Icons.search, size: 18, color: Colors.cyanAccent),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                _buildFilterBtn(Icons.computer, "المعامل", Colors.blue, 1, isDark),
                const SizedBox(width: 10),
                _buildFilterBtn(Icons.school, "الفصول", Colors.orange, 2, isDark),
                if (filterType != 0 || searchQuery.isNotEmpty)
                  IconButton(
                    onPressed: () => setState(() {
                      filterType = 0;
                      searchQuery = "";
                      _searchController.clear();
                    }),
                    icon: const Icon(Icons.refresh, color: Colors.redAccent),
                  ),
              ],
            ),
            const SizedBox(height: 25),

            // --- الجدول الرئيسي ---
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
                ),
                child: Column(
                  children: [
                    _buildTableHeader(isDark),
                    const Divider(height: 1),
                    Expanded(
                      child: filteredStudents.isEmpty
                          ? const Center(child: Text("لا توجد أسماء تبدأ بهذا الحرف"))
                          : ListView.separated(
                        itemCount: filteredStudents.length,
                        separatorBuilder: (context, index) => Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey[100]),
                        itemBuilder: (context, index) {
                          var s = filteredStudents[index];
                          return _buildMicaStudentRow(context, isDark, s['name']!, s['dept']!, s['phone']!, s['loc']!, s['grade']!);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت زر الفلترة
  Widget _buildFilterBtn(IconData icon, String label, Color color, int type, bool isDark) {
    bool isSelected = filterType == type;
    return GestureDetector(
      onTap: () => setState(() => filterType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: isSelected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, color: isSelected ? Colors.white : color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  // عناوين الجدول
  Widget _buildTableHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      color: isDark ? Colors.white.withOpacity(0.02) : Colors.grey[50],
      child: const Row(
        children: [
          Expanded(flex: 3, child: Text("الاسم الكامل", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          Expanded(flex: 2, child: Text("التخصص", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          Expanded(flex: 2, child: Text("الموقع الحالي", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          Expanded(flex: 1, child: Text("الصف", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
          SizedBox(width: 80, child: Text("إجراءات", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
        ],
      ),
    );
  }

  // سطر بيانات الطالب
  Widget _buildMicaStudentRow(BuildContext context, bool isDark, String name, String dept, String phone, String location, String grade) {
    bool isLab = location.contains("Lab");
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Expanded(flex: 2, child: Text(dept, style: TextStyle(fontSize: 12, color: isDark ? Colors.grey[400] : Colors.grey[600]))),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Icon(isLab ? Icons.biotech : Icons.meeting_room, size: 14, color: isLab ? Colors.blue : Colors.orange),
                const SizedBox(width: 6),
                Text(location, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isLab ? Colors.blue : Colors.orange)),
              ],
            ),
          ),
          Expanded(flex: 1, child: Text("الصف $grade", style: const TextStyle(fontSize: 12))),
          SizedBox(
            width: 80,
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 18, color: Colors.blue),
                const SizedBox(width: 15),
                InkWell(
                  onTap: () => _showPhoneDialog(context, name, phone, isDark),
                  child: const Icon(Icons.phone_in_talk_outlined, size: 18, color: Colors.green),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // نافذة بيانات الاتصال (البوكس)
  void _showPhoneDialog(BuildContext context, String studentName, String phoneNumber, bool isDark) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          title: Row(
            children: [
              const Icon(Icons.contact_phone, color: Colors.green),
              const SizedBox(width: 10),
              Text("بيانات ولي الأمر", style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("رقم التواصل الخاص بالطالب: $studentName", textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.phone, color: Colors.green),
                    const SizedBox(width: 15),
                    SelectableText(
                      phoneNumber,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green, letterSpacing: 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.cyan,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text("تم", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}