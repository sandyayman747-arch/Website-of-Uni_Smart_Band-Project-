import 'package:flutter/material.dart';

// 1. شاشة رصد الدرجات
class GradesEntryScreen extends StatelessWidget {
  const GradesEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTopCards(),
          const SizedBox(height: 30),
          const Text("قائمة رصد درجات المواد", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(child: _buildGradesTable()),
        ],
      ),
    );
  }

  Widget _buildTopCards() {
    return Row(
      children: [
        _statCard("مواد لم ترصد", "5", Icons.pending_actions, Colors.orange),
        const SizedBox(width: 20),
        _statCard("نسبة النجاح العامة", "92%", Icons.auto_graph, Colors.green),
        const SizedBox(width: 20),
        _statCard("إجمالي الطلاب", "1,250", Icons.school, Colors.blue),
      ],
    );
  }

  Widget _statCard(String title, String val, IconData icon, Color col) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.grey[200]!)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: col.withOpacity(0.1), child: Icon(icon, color: col)),
          const SizedBox(width: 15),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text(val, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ]),
        ],
      ),
    ),
  );

  Widget _buildGradesTable() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: ListView.builder(
        itemCount: 5,
        itemBuilder: (context, i) => ListTile(
          leading: const CircleAvatar(child: Text("M")),
          title: Text("مادة البرمجة - الفرقة ${i+1}"),
          subtitle: const Text("تم رصد 80% من الدرجات"),
          trailing: ElevatedButton(onPressed: (){}, child: const Text("رصد الآن")),
        ),
      ),
    );
  }
}

// 2. شاشة شؤون الطلاب
class StudentAffairsScreen extends StatelessWidget {
  const StudentAffairsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text("شاشة البحث عن الطلاب وتعديل بياناتهم الأكاديمية"));
}

// 3. شاشة التقارير الأكاديمية
class AcademicReportsScreen extends StatelessWidget {
  const AcademicReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Text("شاشة استخراج بيان الدرجات والشهادات"));
}