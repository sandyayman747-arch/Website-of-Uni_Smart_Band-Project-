import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';
import 'support_help.dart';
import 'profile_settings_screen.dart';
import 'staff_screen.dart';
import 'login_page.dart'; // استيراد صفحة اللوجن ضروري لعملية الخروج

// استيراد صفحات المدير (أحمد)
import 'admin_dashboard.dart';
import 'attendance_tracking.dart';
import 'canteen_stock.dart';
import 'notifications.dart';
import 'financial_reports.dart';
import 'settings.dart';
import 'settings_page.dart';

// استيراد صفحات الكنترول (هشام)
import 'band_management.dart';
import 'grades_entry.dart';
import 'student_affairs.dart';
import 'exam_schedules.dart';

class MainLayout extends StatefulWidget {
  final String userEmail;
  const MainLayout({super.key, required this.userEmail});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final tp = Provider.of<ThemeProvider>(context);
    final isDark = tp.isDarkMode;
    final isAr = lp.isArabic;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Row(
        children: [
          // القائمة الجانبية ثابتة في الجهة اليسرى (LTR)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Container(
              width: 260,
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFF1A233A),
              child: _buildSidebarContent(lp, context, isAr),
            ),
          ),
          // منطقة المحتوى
          Expanded(
            child: Column(
              children: [
                _buildTopHeader(context, lp, tp, isDark, isAr),
                Expanded(
                  child: Container(
                    // نطبق الاتجاه المختار (عربي/إنجليزي) على محتوى الصفحة فقط
                    child: Directionality(
                      textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                      child: _buildMainContent(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // دالة عرض الصفحات بناءً على الإيميل والاندكس المختار
  Widget _buildMainContent() {
    String email = widget.userEmail.trim().toLowerCase();

    if (email == "ahmed@gmail.com" || email == "admin@gmail.com") {
      switch (_selectedIndex) {
        case 0: return AdminDashboard(userRole: "admin");
        case 1: return AttendanceTrackingScreen();
        case 2: return const CanteenStockScreen();
        case 3: return NotificationsScreen();
        case 4: return const FinancialReportsScreen();
        case 5: return const StaffScreen();
        case 6: return const SupportPage();
        case 7: return const AdminSettingsPage();
        default: return const SupportPage();
      }
    }

    if (email == "hesham@gmail.com" || email == "hisham@gmail.com") {
      switch (_selectedIndex) {
        case 0: return GradesEntryPage();
        case 1: return StudentAffairsPage();
        case 2: return ExamSchedulePage();
        case 3: return const BandManagementPage();
        case 6: return const SupportPage();
        case 7: return const UserSettingsPage();
        default: return const SupportPage();
      }
    }

    // افتراضي لأي إيميل آخر تم السماح له بالدخول
    return const SupportPage();
  }

  // محتوى القائمة الجانبية
  Widget _buildSidebarContent(LanguageProvider lp, BuildContext context, bool isAr) {
    String email = widget.userEmail.trim().toLowerCase();
    return Column(
      children: [
        const SizedBox(height: 40),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_awesome, color: Colors.blueAccent, size: 20),
            SizedBox(width: 10),
            Text("MICA MANAGER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        const SizedBox(height: 50),

        // خيارات المدير أحمد
        if (email == "ahmed@gmail.com" || email == "admin@gmail.com") ...[
          _sidebarItem(Icons.dashboard_outlined, isAr ? "لوحة التحكم" : "Dashboard", 0),
          _sidebarItem(Icons.check_circle_outline, isAr ? "الحضور" : "Attendance", 1),
          _sidebarItem(Icons.inventory_2_outlined, isAr ? "المخزن" : "Canteen Stock", 2),
          _sidebarItem(Icons.notifications_active_outlined, isAr ? "التنبيهات" : "Notifications", 3),
          _sidebarItem(Icons.bar_chart_outlined, isAr ? "التقارير المالية" : "Financial Reports", 4),
          _sidebarItem(Icons.people_outline, isAr ? "الموظفين" : "Staff/Teachers", 5),
          _sidebarItem(Icons.help_outline, isAr ? "الدعم" : "Support", 6),
          _sidebarItem(Icons.settings_outlined, isAr ? "الإعدادات" : "Settings", 7),
        ],

        // خيارات الكنترول هشام
        if (email == "hesham@gmail.com" || email == "hisham@gmail.com") ...[
          _sidebarItem(Icons.grade_outlined, isAr ? "رصد الدرجات" : "Grades Entry", 0),
          _sidebarItem(Icons.person_search_outlined, isAr ? "شؤون الطلاب" : "Students Affairs", 1),
          _sidebarItem(Icons.event_note, isAr ? "جداول الامتحانات" : "Exam Schedules", 2),
          _sidebarItem(Icons.vibration, isAr ? "ربط السوار" : "Band Management", 3),
          _sidebarItem(Icons.help_outline, isAr ? "الدعم" : "Support", 6),
          _sidebarItem(Icons.settings_outlined, isAr ? "الإعدادات" : "Settings", 7),
        ],

        const Spacer(),
        // زر تسجيل الخروج المعدل
        _sidebarItem(Icons.logout, isAr ? "تسجيل الخروج" : "Logout", 99, isExit: true),
        const SizedBox(height: 30),
      ],
    );
  }

  // ويدجت العنصر الواحد في القائمة
  Widget _sidebarItem(IconData icon, String title, int index, {bool isExit = false}) {
    bool isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        selected: isSelected,
        selectedTileColor: Colors.white10,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
        leading: Icon(icon, color: isExit ? Colors.redAccent : (isSelected ? Colors.blueAccent : Colors.white70), size: 20),
        title: Text(
            title,
            style: TextStyle(
              color: isExit ? Colors.redAccent : (isSelected ? Colors.white : Colors.white70),
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            )
        ),
        onTap: () {
          if (isExit) {
            // الحل النهائي لمشكلة الشاشة البيضاء عند الخروج من المين لاياوت
            Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginPage()),
                  (route) => false,
            );
          } else {
            setState(() => _selectedIndex = index);
          }
        },
      ),
    );
  }

  // الشريط العلوي
  Widget _buildTopHeader(BuildContext context, LanguageProvider lp, ThemeProvider tp, bool isDark, bool isAr) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border(bottom: BorderSide(color: isDark ? Colors.white10 : Colors.grey[200]!)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // زر تبديل الثيم
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.amber, size: 20),
            onPressed: () => tp.toggleTheme(!isDark),
          ),
          // زر تبديل اللغة
          TextButton(
            onPressed: () => lp.toggleLanguage(!isAr),
            child: Text(
                isAr ? "English" : "العربية",
                style: TextStyle(color: isDark ? Colors.white70 : Colors.black87, fontWeight: FontWeight.bold)
            ),
          ),
          const SizedBox(width: 15),
          // بيانات البروفايل المصغرة
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                  widget.userEmail.split('@')[0],
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)
              ),
              const Text("Authorized Access", style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          const SizedBox(width: 10),
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.blueAccent,
            child: Text(
                widget.userEmail.isNotEmpty ? widget.userEmail[0].toUpperCase() : "U",
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)
            ),
          ),
        ],
      ),
    );
  }
}