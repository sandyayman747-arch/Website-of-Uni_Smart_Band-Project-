import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'language_provider.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  // قائمة التذاكر - خليناها داخل الـ State عشان نقدر نزود عليها
  List<Map<String, dynamic>> tickets = [
    {"id": "#1024", "title": "عطل في طابعة الكروت", "date": "2024-05-20", "status": "Pending", "priority": "High"},
    {"id": "#1021", "title": "تحديث بيانات معمل الـ AI", "date": "2024-05-18", "status": "Solved", "priority": "Medium"},
    {"id": "#1019", "title": "طلب كشوف غياب إضافية", "date": "2024-05-15", "status": "Solved", "priority": "Low"},
  ];

  // دالة لفتح تذكرة جديدة (شغالة فعلياً)
  void _openNewTicketDialog(bool isAr) {
    TextEditingController titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(isAr ? "فتح تذكرة دعم جديدة" : "Open New Ticket"),
        content: TextField(
          controller: titleController,
          decoration: InputDecoration(
            hintText: isAr ? "ما هي المشكلة؟" : "Describe the issue",
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? "إلغاء" : "Cancel")),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                setState(() {
                  tickets.insert(0, {
                    "id": "#${1025 + tickets.length}",
                    "title": titleController.text,
                    "date": "Today",
                    "status": "Pending",
                    "priority": "Normal"
                  });
                });
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
            child: Text(isAr ? "إرسال" : "Submit"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isAr = lp.isArabic;
    bool isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // الهيدر
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAr ? "مركز الدعم الفني" : "Technical Support",
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      isAr ? "تابع تذاكر الدعم الخاصة بك" : "Track your support tickets",
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openNewTicketDialog(isAr),
                  icon: const Icon(Icons.add_circle_outline),
                  label: Text(isAr ? "تذكرة جديدة" : "New Ticket"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // إحصائيات سريعة
            Row(
              children: [
                _buildStatBox(isAr ? "الكل" : "Total", tickets.length.toString(), Colors.blue, isDark),
                const SizedBox(width: 15),
                _buildStatBox(isAr ? "قيد الانتظار" : "Pending", tickets.where((t) => t['status'] == 'Pending').length.toString(), Colors.orange, isDark),
                const SizedBox(width: 15),
                _buildStatBox(isAr ? "تم الحل" : "Solved", tickets.where((t) => t['status'] == 'Solved').length.toString(), Colors.green, isDark),
              ],
            ),
            const SizedBox(height: 30),

            // قائمة التذاكر
            Expanded(
              child: ListView.builder(
                itemCount: tickets.length,
                itemBuilder: (context, index) {
                  final ticket = tickets[index];
                  return _buildTicketCard(ticket, isDark, isAr);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketCard(Map<String, dynamic> ticket, bool isDark, bool isAr) {
    bool isPending = ticket['status'] == 'Pending';

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: (isPending ? Colors.orange : Colors.green).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPending ? Icons.hourglass_empty_rounded : Icons.check_circle_outline_rounded,
              color: isPending ? Colors.orange : Colors.green,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(ticket['id'], style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(5)),
                      child: Text(ticket['priority'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(ticket['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                Text(ticket['date'], style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
          ),
          // زر "عرض التفاصيل" - شغال
          TextButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isAr ? "سيتم فتح تفاصيل التذكرة قريباً" : "Opening ticket details...")),
              );
            },
            child: Text(isAr ? "التفاصيل" : "Details"),
          ),
        ],
      ),
    );
  }
}