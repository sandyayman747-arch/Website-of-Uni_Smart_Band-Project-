import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'language_provider.dart';
import 'theme_provider.dart';

class ReceptionDashboard extends StatefulWidget {
  const ReceptionDashboard({super.key});

  @override
  State<ReceptionDashboard> createState() => _ReceptionDashboardState();
}

class _ReceptionDashboardState extends State<ReceptionDashboard> {
  late Timer _timer;
  String _timeString = "";

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) => _updateTime());
  }

  void _updateTime() {
    final DateTime now = DateTime.now();
    final String hour = now.hour > 12 ? (now.hour - 12).toString().padLeft(2, '0') : (now.hour == 0 ? "12" : now.hour.toString().padLeft(2, '0'));
    final String minute = now.minute.toString().padLeft(2, '0');
    final String second = now.second.toString().padLeft(2, '0');
    final String period = now.hour >= 12 ? "PM" : "AM";

    if (mounted) {
      setState(() {
        _timeString = "$hour:$minute:$second $period";
      });
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isAr = lp.isArabic;
    bool isDark = themeProvider.isDarkMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // الساعة الرقمية
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _timeString,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyan, letterSpacing: 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),

          // الصف الأول: كروت الإحصائيات (شحن، حضور، صيانة)
          Row(
            children: [
              _buildStatCard(isAr ? "شحن اليوم" : "Today's Recharge", "2,450 EGP", Icons.account_balance_wallet, Colors.teal, isDark),
              const SizedBox(width: 20),
              _buildStatCard(isAr ? "الحضور الإجمالي" : "Total Attendance", "94%", Icons.how_to_reg_rounded, Colors.orange, isDark),
              const SizedBox(width: 20),
              _buildStatCard(isAr ? "طلبات صيانة" : "Maintenance", "5", Icons.handyman_rounded, Colors.blue, isDark),
            ],
          ),
          const SizedBox(height: 25),

          // الصف الثاني: كارت المعامل النشطة
          Row(
            children: [
              _buildStatCard(isAr ? "المعامل النشطة" : "Active Labs", "6 / 8", Icons.computer_rounded, Colors.purple, isDark),
              const Expanded(flex: 2, child: SizedBox()),
            ],
          ),
          const SizedBox(height: 35),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // العمود الأكبر: تم حذف سجل الزوار والإبقاء على حالة المعامل فقط
              Expanded(
                flex: 2,
                child: _buildLabsLiveStatus(isAr, isDark),
              ),
              const SizedBox(width: 20),

              // العمود الأصغر: الإجراءات السريعة + تنبيه الإدارة
              Expanded(
                flex: 1,
                child: Column(
                  children: [
                    _buildQuickActions(context, isAr, isDark),
                    const SizedBox(height: 20),
                    _buildAdminAnnouncements(isAr, isDark),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, bool isDark) {
    return Expanded(
      child: Container(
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
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 15),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11), overflow: TextOverflow.ellipsis),
                  Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabsLiveStatus(bool isAr, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(isAr ? "معدل إشغال المعامل" : "Labs Occupancy", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Divider(height: 30),
          _labProgressRow("Lab 01 (AI Section)", 0.90, Colors.blue),
          _labProgressRow("Lab 02 (Coding Section)", 0.45, Colors.green),
          _labProgressRow("Lab 03 (Electronics)", 0.75, Colors.orange),
        ],
      ),
    );
  }

  Widget _labProgressRow(String label, double val, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
              Text("${(val * 100).toInt()}%", style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: val, color: color, backgroundColor: color.withOpacity(0.1), minHeight: 7, borderRadius: BorderRadius.circular(5)),
        ],
      ),
    );
  }

  Widget _buildAdminAnnouncements(bool isAr, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.cyan.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.campaign_rounded, color: Colors.cyan, size: 20),
            const SizedBox(width: 10),
            Text(isAr ? "تنبيه الإدارة" : "Admin Alert", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyan)),
          ]),
          const SizedBox(height: 15),
          Text(isAr ? "تذكير: تسليم كشوف الغياب اليوم" : "Reminder: Submit logs today", style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, bool isAr, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.cyan.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.cyan.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Text(isAr ? "إجراءات سريعة" : "Quick Actions", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyan)),
          const SizedBox(height: 20),
          _actionBtn(context, isAr ? "إضافة طالب جديد" : "Add New Student", Icons.person_add_alt_1_rounded, Colors.cyan, isAr),
          _actionBtn(context, isAr ? "بلاغ عطل فني" : "Technical Report", Icons.report_problem_rounded, Colors.redAccent, isAr),
        ],
      ),
    );
  }

  Widget _actionBtn(BuildContext context, String txt, IconData icon, Color col, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ElevatedButton.icon(
        onPressed: () => _showActionForm(context, txt, isAr),
        icon: Icon(icon, size: 18),
        label: Text(txt, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white, foregroundColor: col,
          minimumSize: const Size(double.infinity, 60),
          elevation: 0,
          alignment: isAr ? Alignment.centerRight : Alignment.centerLeft,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: col.withOpacity(0.2))),
        ),
      ),
    );
  }

  void _showActionForm(BuildContext context, String title, bool isAr) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(decoration: InputDecoration(hintText: isAr ? "الاسم / الموضوع" : "Name / Subject", border: const OutlineInputBorder())),
            const SizedBox(height: 15),
            TextField(maxLines: 2, decoration: InputDecoration(hintText: isAr ? "التفاصيل" : "Details", border: const OutlineInputBorder())),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? "إلغاء" : "Cancel")),
          ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan), child: Text(isAr ? "تأكيد" : "Confirm")),
        ],
      ),
    );
  }
}