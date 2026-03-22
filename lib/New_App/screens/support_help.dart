import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class SupportPage extends StatefulWidget {
  const SupportPage({super.key});

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _categoryController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isAr = lp.isArabic;
    final isDark = themeProvider.isDarkMode;
    final textDirection = isAr ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isAr, isDark),
              const SizedBox(height: 20),

              _buildSectionLabel(isAr ? "نظرة عامة على النظام" : "SYSTEM OVERVIEW", isDark),
              const SizedBox(height: 10),
              _buildTopStats(isAr, isDark),

              const SizedBox(height: 20),
              _buildSystemHealthBar(isAr, isDark),

              const SizedBox(height: 30),

              // تم حذف عمود حالة الأجهزة وتنبيهات البث، وجعل الفورم يتوسط الصفحة بشكل أنيق
              Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 600), // تحديد عرض أقصى للفورم ليظهر بشكل أفضل
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionLabel(isAr ? "فتح تذكرة دعم فني جديدة" : "NEW SUPPORT TICKET", isDark),
                      const SizedBox(height: 10),
                      _buildSupportForm(isAr, isDark),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isAr, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isAr ? "مركز الإدارة التقني" : "Technical Admin Center",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF1A233A))),
        const SizedBox(height: 4),
        Text(isAr ? "مراقبة الأنظمة والبنية التحتية" : "Infrastructure & System Monitoring",
            style: TextStyle(color: isDark ? Colors.white38 : Colors.grey[600], fontSize: 12)),
      ],
    );
  }

  Widget _buildTopStats(bool isAr, bool isDark) {
    return Row(
      children: [
        _statCard(isAr ? "الأسورة النشطة" : "Active Wristbands", "1,240", Icons.watch_rounded, Colors.blueAccent, isDark),
        const SizedBox(width: 12),
        _statCard(isAr ? "كفاءة النظام" : "Efficiency", "98.2%", Icons.speed_rounded, Colors.greenAccent, isDark),
        const SizedBox(width: 12),
        _statCard(isAr ? "أجهزة متصلة" : "Online Devices", "45", Icons.router_rounded, Colors.purpleAccent, isDark),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color.withOpacity(0.1))
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            Text(label, style: TextStyle(fontSize: 11, color: isDark ? Colors.white54 : Colors.grey[600])),
          ],
        ),
      ),
    );
  }

  Widget _buildSystemHealthBar(bool isAr, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.02) : Colors.blueGrey.withOpacity(0.03),
          borderRadius: BorderRadius.circular(10)
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _healthIndicator(isAr ? "سيرفر الأسورة" : "Wristband Server", isAr, isDark),
          _healthIndicator(isAr ? "قاعدة البيانات" : "Database Cluster", isAr, isDark),
        ],
      ),
    );
  }

  Widget _healthIndicator(String label, bool isAr, bool isDark) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black87)),
        const SizedBox(width: 6),
        Text(isAr ? "متصل" : "Online", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.greenAccent)),
      ],
    );
  }

  Widget _buildSupportForm(bool isAr, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [if(!isDark) BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)]
      ),
      child: Column(
        children: [
          _buildTextField(_categoryController, isAr ? "الفئة (مثال: الشبكة)..." : "Category (e.g. Network)...", Icons.category_outlined, isDark),
          const SizedBox(height: 12),
          _buildTextField(_messageController, isAr ? "اشرح المشكلة بالتفصيل..." : "Detail the issue...", Icons.bug_report_outlined, isDark, maxLines: 3),
          const SizedBox(height: 15),
          SizedBox(width: double.infinity, height: 45, child: ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), child: Text(isAr ? "إرسال التذكرة" : "Submit Ticket", style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)))),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, bool isDark, {int maxLines = 1}) {
    return TextField(
        controller: controller,
        maxLines: maxLines,
        style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Colors.black87),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: isDark ? Colors.white30 : Colors.grey[400], fontSize: 13),
          prefixIcon: Icon(icon, size: 18, color: isDark ? Colors.white38 : Colors.grey),
          filled: true,
          fillColor: isDark ? Colors.white.withOpacity(0.03) : const Color(0xFFF9FAFB),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey[300]!)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey[300]!)),
        )
    );
  }

  Widget _buildSectionLabel(String text, bool isDark) {
    return Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: isDark ? Colors.blueAccent : Colors.blueGrey[800], letterSpacing: 1.1));
  }
}