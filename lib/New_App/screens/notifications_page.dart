
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme_provider.dart';
import 'language_provider.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // قائمة الإشعارات (خليناها داخل الـ State عشان نقدر نغير حالتها)
  late List<Map<String, dynamic>> notifications;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final isAr = Provider.of<LanguageProvider>(context).isArabic;
      notifications = [
        {
          "id": 1,
          "title": isAr ? "طلب صيانة" : "Maintenance",
          "desc": isAr ? "عطل في معمل 1" : "Issue in Lab 01",
          "time": "2m ago",
          "icon": Icons.build_circle_rounded,
          "color": Colors.orange,
          "isRead": false,
        },
        {
          "id": 2,
          "title": isAr ? "تنبيه إداري" : "Admin Alert",
          "desc": isAr ? "اجتماع طارئ الساعة 4" : "Meeting at 4 PM",
          "time": "1h ago",
          "icon": Icons.campaign_rounded,
          "color": Colors.redAccent,
          "isRead": false,
        },
        {
          "id": 3,
          "title": isAr ? "تحديث مالي" : "Payment Update",
          "desc": isAr ? "تم شحن محفظة الطالب أحمد" : "Wallet recharged for Ahmed",
          "time": "3h ago",
          "icon": Icons.account_balance_wallet_rounded,
          "color": Colors.teal,
          "isRead": true,
        },
        {
          "id": 4,
          "title": isAr ? "تسجيل دخول" : "Login Activity",
          "desc": isAr ? "تم الدخول من جهاز جديد" : "New login detected",
          "time": "5h ago",
          "icon": Icons.security_rounded,
          "color": Colors.blue,
          "isRead": true,
        },
        {
          "id": 5,
          "title": isAr ? "حالة المعامل" : "Labs Status",
          "desc": isAr ? "معمل 3 متاح الآن" : "Lab 03 is now free",
          "time": "Yesterday",
          "icon": Icons.laptop_chromebook_rounded,
          "color": Colors.purple,
          "isRead": true,
        },
      ];
      _initialized = true;
    }
  }

  // دالة تحديد الكل كمقروء (الزرار الشغال)
  void _markAllAsRead() {
    setState(() {
      for (var item in notifications) {
        item['isRead'] = true;
      }
    });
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
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
        child: Column(
          crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            // الهيدر مع الزرار الشغال
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isAr ? "الإشعارات" : "Notifications",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: _markAllAsRead,
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: Text(
                    isAr ? "تحديد الكل كمقروء" : "Mark all as read",
                    style: const TextStyle(fontSize: 13),
                  ),
                  style: TextButton.styleFrom(foregroundColor: Colors.cyan),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // قائمة الإشعارات
            Expanded(
              child: ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final item = notifications[index];
                  return _buildNotificationItem(item, isDark, isAr);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(Map<String, dynamic> item, bool isDark, bool isAr) {
    bool isRead = item['isRead'];

    return GestureDetector(
      onTap: () {
        setState(() {
          item['isRead'] = true;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10), // تقليل المسافات
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12), // تصغير البوكس
        decoration: BoxDecoration(
          color: isDark
              ? (isRead ? Colors.white.withOpacity(0.02) : Colors.white.withOpacity(0.08))
              : (isRead ? Colors.grey[50] : Colors.white),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isRead
                ? (isDark ? Colors.white10 : Colors.grey[200]!)
                : Colors.cyan.withOpacity(0.3),
          ),
          boxShadow: [
            if (!isRead && !isDark)
              BoxShadow(color: Colors.cyan.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))
          ],
        ),
        child: Row(
          children: [
            // أيقونة أصغر وأبسط
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: item['color'].withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(item['icon'], color: item['color'], size: 18),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'],
                    style: TextStyle(
                      fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    item['desc'],
                    style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                        fontWeight: isRead ? FontWeight.normal : FontWeight.w500
                    ),
                  ),
                ],
              ),
            ),
            // الوقت ونقطة التنبيه
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  item['time'],
                  style: const TextStyle(color: Colors.grey, fontSize: 10),
                ),
                if (!isRead)
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(color: Colors.cyan, shape: BoxShape.circle),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}