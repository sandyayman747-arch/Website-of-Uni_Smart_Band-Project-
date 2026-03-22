import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String selectedFilter = 'All';
  late List<Map<String, dynamic>> allNotifications;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final isAr = Provider.of<LanguageProvider>(context).isArabic;
      allNotifications = [
        {"id": "1", "category": "Critical", "title": isAr ? "حرارة السيرفر" : "Server Heat", "subtitle": "68°C - Threshold Exceeded", "details": "Server rack B04 is overheating.", "time": "04:50 PM", "icon": Icons.thermostat, "color": Colors.red, "isRead": false},
        {"id": "2", "category": "Attendance", "title": isAr ? "تأخير: يوسف" : "Late: Youssef", "subtitle": "Staff - 20m late", "details": "Employee Youssef arrived late at Gate 1.", "time": "04:45 PM", "icon": Icons.timer_outlined, "color": Colors.amber, "isRead": false},
        {"id": "3", "category": "Financial", "title": isAr ? "شحن كبير" : "Large Top-up", "subtitle": "ID: 1045 - 5,000 EGP", "details": "High value transaction detected for student Omar.", "time": "04:30 PM", "icon": Icons.account_balance_wallet, "color": Colors.green, "isRead": false},
        {"id": "4", "category": "Critical", "title": isAr ? "عطل كاميرا 2" : "Cam 02 Down", "subtitle": "Canteen Area - No signal", "details": "Camera in the main canteen lost connection.", "time": "04:15 PM", "icon": Icons.videocam_off, "color": Colors.red, "isRead": false},
        {"id": "5", "category": "Canteen", "title": isAr ? "نقص حليب" : "Milk Low", "subtitle": "Remaining: 5 Liters", "details": "Milk stock is below safety level.", "time": "04:00 PM", "icon": Icons.local_drink, "color": Colors.blue, "isRead": false},
        {"id": "6", "category": "System", "title": isAr ? "نسخة احتياطية" : "Backup Done", "subtitle": "Daily cloud sync complete", "details": "System database successfully backed up.", "time": "03:45 PM", "icon": Icons.cloud_done, "color": Colors.blueGrey, "isRead": true},
        {"id": "7", "category": "Financial", "title": isAr ? "استرداد مرفوض" : "Refund Declined", "subtitle": "ID: 2099 - Insufficient Info", "details": "Refund request #445 was rejected.", "time": "03:20 PM", "icon": Icons.money_off, "color": Colors.orange, "isRead": false},
        {"id": "8", "category": "Attendance", "title": isAr ? "خروج مبكر" : "Early Exit", "subtitle": "Staff: Sara Hassan", "details": "Sara left the premises 30 mins early.", "time": "02:50 PM", "icon": Icons.exit_to_app, "color": Colors.purple, "isRead": false},
        {"id": "9", "category": "Critical", "title": isAr ? "محاولة اختراق" : "Brute Force Alert", "subtitle": "IP: 192.168.1.55", "details": "Multiple failed login attempts on Admin panel.", "time": "02:15 PM", "icon": Icons.security, "color": Colors.red, "isRead": false},
        {"id": "10", "category": "Canteen", "title": isAr ? "انتهاء صلاحية" : "Expiry Alert", "subtitle": "Yogurt - 12 units", "details": "Items expiring in 24 hours.", "time": "01:30 PM", "icon": Icons.event_busy, "color": Colors.redAccent, "isRead": false},
        {"id": "11", "category": "Financial", "title": isAr ? "تقرير يومي" : "Daily Report", "subtitle": "Revenue: 12,400 EGP", "details": "Total daily income has been calculated.", "time": "01:00 PM", "icon": Icons.assessment, "color": Colors.teal, "isRead": true},
        {"id": "12", "category": "System", "title": isAr ? "تحديث متاح" : "Update Available", "subtitle": "Version 3.1.0 Ready", "details": "New features are ready for installation.", "time": "12:15 PM", "icon": Icons.system_update, "color": Colors.indigo, "isRead": false},
        {"id": "13", "category": "Attendance", "title": isAr ? "غياب: مريم" : "Absent: Mariam", "subtitle": "Grade 2 - No excuse", "details": "Student Mariam did not scan her bracelet.", "time": "09:00 AM", "icon": Icons.person_off, "color": Colors.blueGrey, "isRead": true},
        {"id": "14", "category": "Critical", "title": isAr ? "تسريب مياه" : "Water Leak", "subtitle": "Zone A - Kitchen", "details": "Smart sensor detected a leak in Zone A.", "time": "08:30 AM", "icon": Icons.water_drop, "color": Colors.blue, "isRead": false},
        {"id": "15", "category": "Canteen", "title": isAr ? "طلب مورد" : "Vendor Order", "subtitle": "Status: Pending", "details": "Order #992 is waiting for approval.", "time": "08:00 AM", "icon": Icons.shopping_bag, "color": Colors.brown, "isRead": true},
      ];
      _isInitialized = true;
    }
  }

  void _showNotificationDetails(Map<String, dynamic> item, bool isAr, bool isDark) {
    setState(() => item['isRead'] = true);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(children: [Icon(item['icon'], color: item['color']), const SizedBox(width: 10), Text(item['title'])]),
        content: Text(item['details']),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(isAr ? "إغلاق" : "Close")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: item['color']),
            onPressed: () {
              setState(() => allNotifications.removeWhere((n) => n['id'] == item['id']));
              Navigator.pop(context);
            },
            child: Text(isAr ? "حل المشكلة" : "Resolve"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final isAr = lp.isArabic;
    final isDark = Provider.of<ThemeProvider>(context).isDarkMode;

    final filteredList = selectedFilter == 'All'
        ? allNotifications
        : allNotifications.where((n) => n['category'] == selectedFilter).toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: CustomScrollView(
              slivers: [
                _buildSliverHeader(isAr, isDark),
                _buildFilterChips(isAr, isDark),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) => _buildCompactCard(filteredList[index], isAr, isDark),
                      childCount: filteredList.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (MediaQuery.of(context).size.width > 1200)
            Expanded(flex: 2, child: _buildLiveAnalytics(isAr, isDark)),
        ],
      ),
    );
  }

  Widget _buildCompactCard(Map<String, dynamic> item, bool isAr, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isDark ? (item['isRead'] ? Colors.white.withOpacity(0.02) : Colors.white.withOpacity(0.06)) : (item['isRead'] ? Colors.grey.shade50 : Colors.white),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05)),
      ),
      child: ListTile(
        dense: true,
        visualDensity: const VisualDensity(vertical: -3),
        leading: Icon(item['icon'], color: item['isRead'] ? Colors.grey : item['color'], size: 18),
        title: Text(item['title'], style: TextStyle(fontWeight: item['isRead'] ? FontWeight.normal : FontWeight.bold, fontSize: 13)),
        subtitle: Text(item['subtitle'], style: const TextStyle(fontSize: 11, color: Colors.grey)),
        trailing: Text(item['time'], style: const TextStyle(fontSize: 10, color: Colors.grey)),
        onTap: () => _showNotificationDetails(item, isAr, isDark),
      ),
    );
  }

  Widget _buildLiveAnalytics(bool isAr, bool isDark) {
    int unread = allNotifications.where((n) => !n['isRead']).length;
    int critical = allNotifications.where((n) => n['category'] == 'Critical').length;

    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(isAr ? "تحليل النشاط" : "Live Analytics", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _analyticTile(isAr ? "تنبيهات معلقة" : "Pending Alerts", unread.toString(), Colors.blue),
          _analyticTile(isAr ? "بلاغات حرجة" : "Critical Issues", critical.toString(), Colors.red),
          const Divider(height: 30),
          _simpleProgress(isAr ? "سعة التخزين" : "Disk Space", 0.7),
          _simpleProgress(isAr ? "استقرار الشبكة" : "Network stability", 0.95),
          const Spacer(),
          ElevatedButton(
            onPressed: () => setState(() => allNotifications.removeWhere((n) => n['isRead'])),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, minimumSize: const Size(double.infinity, 45)),
            child: Text(isAr ? "تصفية الكل" : "Flush All Read"),
          )
        ],
      ),
    );
  }

  Widget _analyticTile(String l, String v, Color c) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(l, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      Text(v, style: TextStyle(fontWeight: FontWeight.bold, color: c, fontSize: 14)),
    ]),
  );

  Widget _simpleProgress(String l, double v) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      const SizedBox(height: 5),
      LinearProgressIndicator(value: v, minHeight: 3, borderRadius: BorderRadius.circular(10)),
    ]),
  );

  Widget _buildSliverHeader(bool isAr, bool isDark) => SliverAppBar(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    expandedHeight: 80, pinned: true, elevation: 0,
    title: Text(isAr ? "لوحة التنبيهات المكثفة" : "System Monitor", style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
  );

  Widget _buildFilterChips(bool isAr, bool isDark) => SliverToBoxAdapter(
    child: Container(
      height: 50, padding: const EdgeInsets.symmetric(horizontal: 40),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: ['All', 'Critical', 'Financial', 'Attendance', 'Canteen'].map((f) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChoiceChip(
            label: Text(f, style: const TextStyle(fontSize: 11)),
            selected: selectedFilter == f,
            onSelected: (s) => setState(() => selectedFilter = f),
          ),
        )).toList(),
      ),
    ),
  );
}