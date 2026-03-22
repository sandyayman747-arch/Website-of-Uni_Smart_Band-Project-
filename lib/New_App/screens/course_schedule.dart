
import 'package:flutter/material.dart';

class CourseScheduleScreen extends StatefulWidget {
  const CourseScheduleScreen({super.key});

  @override
  State<CourseScheduleScreen> createState() => _CourseScheduleScreenState();
}

class _CourseScheduleScreenState extends State<CourseScheduleScreen> {
  // القسم المختار حالياً
  String selectedCategory = "البرمجة";

  // خريطة البيانات (كل قسم جواه الكورسات بتاعته)
  final Map<String, List<Map<String, dynamic>>> departments = {
    "الذكاء الاصطناعي": [
      {"name": "Python Programming", "dr": "د. سمير يوسف", "price": "2000 ج.م", "days": "السبت", "time": "04:00 م"},
      {"name": "Machine Learning", "dr": "د. هبة محمد", "price": "3500 ج.م", "days": "الأحد", "time": "06:00 م"},
      {"name": "Data Analysis", "dr": "م. وائل عز", "price": "2800 ج.م", "days": "الاثنين", "time": "05:00 م"},
      {"name": "Arduino Fundamentals", "dr": "م. خالد حسن", "price": "1500 ج.م", "days": "الخميس", "time": "03:00 م"},
      {"name": "C Programming", "dr": "د. منى زكي", "price": "1200 ج.م", "days": "الثلاثاء", "time": "07:00 م"},
    ],
    "البرمجة": [
      {"name": "Flutter Framework", "dr": "م. أحمد علي", "price": "3000 ج.م", "days": "الأحد", "time": "05:00 م"},
      {"name": "Java Language", "dr": "د. ليلى حسن", "price": "2200 ج.م", "days": "الاثنين", "time": "04:00 م"},
      {"name": "JavaScript Pro", "dr": "م. يحيى زكريا", "price": "1800 ج.م", "days": "الاربعاء", "time": "06:00 م"},
      {"name": "Game Development", "dr": "م. سيف النصر", "price": "4000 ج.م", "days": "السبت", "time": "08:00 م"},
      {"name": "C Programming", "dr": "د. منى زكي", "price": "1200 ج.م", "days": "الثلاثاء", "time": "07:00 م"},
    ],
    "الصيانة": [
      {"name": "CompTIA A+ (Hardware)", "dr": "مهندس الدعم الفني", "price": "2500 ج.م", "days": "السبت", "time": "10:00 ص"},
      {"name": "Network Administration", "dr": "د. عاصم فوزي", "price": "3200 ج.م", "days": "الاثنين", "time": "01:00 م"},
      {"name": "Operating Systems Setup", "dr": "م. تامر ممدوح", "price": "1500 ج.م", "days": "الثلاثاء", "time": "11:00 ص"},
      {"name": "Mobile Repairing", "dr": "م. حسن مرشد", "price": "2000 ج.م", "days": "الاربعاء", "time": "02:00 م"},
      {"name": "Cloud Computing", "dr": "د. رامي يوسف", "price": "3800 ج.م", "days": "الخميس", "time": "12:00 م"},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FBFF),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            _buildHeader(),
            _buildCategorySelector(), // شريط اختيار التخصص
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: departments[selectedCategory]!.length,
                itemBuilder: (context, index) {
                  var course = departments[selectedCategory]![index];
                  return _buildSlimRow(course);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 55, 25, 10),
      color: Colors.white,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("الأقسام التدريبية", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          Text("اختر التخصص لعرض الكورسات المتاحة", style: TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  // شريط الاختيار (Tabs)
  Widget _buildCategorySelector() {
    return Container(
      height: 60,
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        children: departments.keys.map((cat) {
          bool isSelected = selectedCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = cat),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(25),
              ),
              child: Center(
                child: Text(cat, style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSlimRow(Map<String, dynamic> course) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: Colors.blue.shade50, child: const Icon(Icons.code, color: Colors.blue, size: 18)),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(course['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(course['dr'], style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(course['price'], style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: () => _showPopUp(course),
                child: const Text("التفاصيل", style: TextStyle(color: Colors.blue, fontSize: 10, decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showPopUp(Map<String, dynamic> course) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(course['name'], textAlign: TextAlign.right),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rowInfo(Icons.calendar_month, "اليوم:", course['days']),
            _rowInfo(Icons.timer, "الوقت:", course['time']),
            _rowInfo(Icons.person, "المدرب:", course['dr']),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("فهمت"))],
      ),
    );
  }

  Widget _rowInfo(IconData i, String l, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(children: [Icon(i, size: 18), const SizedBox(width: 10), Text(l), const Spacer(), Text(v)]),
    );
  }
}