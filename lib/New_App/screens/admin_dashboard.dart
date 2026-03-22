import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استيراد الملفات الضرورية لضمان عمل التنقل
import 'canteen_stock.dart';
import 'attendance_tracking.dart';
import 'notifications.dart';
import 'financial_reports.dart';
import 'staff_screen.dart';
import 'support_help.dart';
import 'settings.dart';      // AdminSettingsPage
import 'settings_page.dart'; // UserSettingsPage
import 'language_provider.dart';
import 'theme_provider.dart';
import 'control_pages.dart';

class AdminDashboard extends StatefulWidget {
  final String userRole;
  const AdminDashboard({super.key, required this.userRole});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  late String _selectedMenu;

  @override
  void initState() {
    super.initState();
    // الشاشة الافتراضية بناءً على الدور
    _selectedMenu = widget.userRole == 'control' ? 'grades_entry' : 'dashboard';
  }

  Widget _getContentScreen(LanguageProvider lp) {
    // 1. واجهات المستخدم لهشام (Control)
    if (widget.userRole == 'control') {
      switch (_selectedMenu) {
      // تم حذف const من هنا لحل مشكلة Error: Not a constant expression
        case 'grades_entry': return GradesEntryScreen();
        case 'student_affairs': return StudentAffairsScreen();
        case 'support': return const SupportPage();
        case 'settings': return const UserSettingsPage();
        default: return GradesEntryScreen();
      }
    }

    // 2. واجهات المستخدم للأدمن (أحمد)
    switch (_selectedMenu) {
      case 'dashboard': return const DashboardScreenContent();
      case 'attendance': return AttendanceTrackingScreen();
      case 'canteen': return CanteenStockScreen();
      case 'notifications': return NotificationsScreen();
      case 'reports': return FinancialReportsScreen();
      case 'staff': return StaffScreen();
      case 'support': return const SupportPage();
      case 'settings': return const AdminSettingsPage();
      default: return const DashboardScreenContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);

    // تم حذف الـ Sidebar والـ Row والـ Top Header الداخلي
    // الصفحة الآن ترجع المحتوى فقط ليعرض بسلاسة داخل الـ MainLayout الأساسي
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _getContentScreen(lp),
    );
  }
}

// --- كود محتوى الداشبورد التفصيلي (الرسومات والبيانات) ---
class DashboardScreenContent extends StatelessWidget {
  const DashboardScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final parentState = context.findAncestorStateOfType<_AdminDashboardState>();
    bool isAr = lp.isArabic;
    bool isDark = themeProvider.isDarkMode;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
      child: Column(
        crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          _buildSectionTitle(isAr ? "إجراءات سريعة" : "Quick Actions", Icons.bolt, isDark),
          SizedBox(
            height: 60,
            child: Row(
              children: [
                _buildActionButton(isAr ? "إضافة موظف" : "Add Staff", Icons.person_add, Colors.purple, isDark, () => parentState?.setState(() => parentState._selectedMenu = 'staff')),
                _buildActionButton(isAr ? "جرد الكانتين" : "Stock Count", Icons.inventory_2, Colors.orange, isDark, () => parentState?.setState(() => parentState._selectedMenu = 'canteen')),
                _buildActionButton(isAr ? "التقارير" : "Reports", Icons.summarize, Colors.red, isDark, () => parentState?.setState(() => parentState._selectedMenu = 'reports')),
              ],
            ),
          ),
          const SizedBox(height: 30),

          Row(
            children: [
              _buildStatCard(isAr ? "إجمالي الدخل" : "Total Income", "42,500 EGP", Icons.trending_up, Colors.green, isDark),
              const SizedBox(width: 20),
              _buildStatCard(isAr ? "الطلاب النشطين" : "Active Students", "1,120", Icons.school, Colors.blue, isDark),
              const SizedBox(width: 20),
              _buildStatCard(isAr ? "نواقص الكانتين" : "Low Stock", "8 Items", Icons.warning_amber, Colors.orange, isDark),
            ],
          ),
          const SizedBox(height: 30),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildMainChart(isAr)),
              const SizedBox(width: 25),
              Expanded(flex: 1, child: _buildDeepDataCard(
                isDark: isDark,
                title: isAr ? "تحليل المبيعات" : "Sales Analytics",
                content: Column(children: [
                  _progressRow("Canteen", 0.7, Colors.orange),
                  _progressRow("Recharge", 0.4, Colors.blue),
                  _progressRow("Other", 0.2, Colors.green),
                  _progressRow("Fees", 0.85, Colors.purple),
                ]),
              )),
            ],
          ),
          const SizedBox(height: 30),

          _buildElegantFinancialBar(isAr),
          const SizedBox(height: 30),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 2, child: _buildActivityLog(isAr, isDark)),
              const SizedBox(width: 25),
              Expanded(flex: 1, child: _buildSystemAlerts(isAr, isDark)),
            ],
          ),
          const SizedBox(height: 30),

          _buildSectionTitle(isAr ? "إدارة شؤون الموظفين" : "Staff Management", Icons.badge_outlined, isDark),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
            ),
            child: Table(
              columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(1), 2: FlexColumnWidth(1)},
              children: [
                TableRow(children: [
                  _tableHeader(isAr ? "الموظف" : "STAFF"),
                  _tableHeader(isAr ? "الأساسي" : "BASIC"),
                  _tableHeader(isAr ? "الصافي" : "NET"),
                ]),
                _staffRow("Dr. Ahmed Samy", "12,000", "13,200", Colors.blue, isDark),
                _staffRow("Eng. Sara Ali", "9,000", "9,900", Colors.blue, isDark),
                _staffRow("Mazen Khaled", "7,500", "8,100", Colors.blue, isDark),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // --- دوال مساعدة لبناء الواجهة ---
  Widget _buildSectionTitle(String title, IconData icon, bool isDark) => Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(children: [
        Icon(icon, size: 18, color: Colors.blueAccent),
        const SizedBox(width: 10),
        Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87))
      ])
  );

  Widget _buildActionButton(String title, IconData icon, Color col, bool isDark, VoidCallback onTap) => Expanded(
      child: Container(
          margin: const EdgeInsetsDirectional.only(end: 12),
          child: ElevatedButton.icon(
              onPressed: onTap,
              icon: Icon(icon, size: 16),
              label: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                  foregroundColor: col,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: col.withOpacity(0.2)))
              )
          )
      )
  );

  Widget _buildStatCard(String title, String val, IconData icon, Color col, bool isDark) => Expanded(
      child: Container(
          height: 90,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)
          ),
          child: Row(
              children: [
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: col.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: col, size: 20)),
                const SizedBox(width: 15),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                    Text(val, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87))
                  ],
                )
              ]
          )
      )
  );

  Widget _buildMainChart(bool isAr) => Container(
      height: 220,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(20)),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isAr ? "إحصائيات الإيرادات" : "Revenue Stats", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            const Spacer(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(12, (i) => Container(width: 14, height: (i % 5 + 3) * 18.0, decoration: BoxDecoration(color: Colors.blueAccent.withOpacity(0.7), borderRadius: BorderRadius.circular(3)))))
          ]
      )
  );

  Widget _buildElegantFinancialBar(bool isAr) => Container(
    height: 70,
    padding: const EdgeInsets.symmetric(horizontal: 40),
    decoration: BoxDecoration(color: const Color(0xFF1A233A), borderRadius: BorderRadius.circular(15)),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _finInfo(isAr ? "إجمالي الأصول" : "Total Assets", "1.2M EGP"),
        Container(width: 1, height: 25, color: Colors.white10),
        _finInfo(isAr ? "الربح الشهري" : "Monthly Profit", "750K EGP"),
      ],
    ),
  );

  Widget _finInfo(String label, String val) => Row(children: [Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)), const SizedBox(width: 15), Text(val, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))]);

  Widget _buildActivityLog(bool isAr, bool isDark) => Container(
    height: 200,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E293B) : Colors.white,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!),
    ),
    child: Column(
      crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(isAr ? "سجل النشاط" : "Activity Log", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        const Divider(height: 25),
        Expanded(
          child: ListView(
            children: [
              _activityItem("New payment recorded for Mazen", Colors.blueAccent),
              _activityItem("Attendance marked for Staff", Colors.greenAccent),
              _activityItem("Canteen stock updated", Colors.orangeAccent),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _activityItem(String text, Color dotColor) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [Container(width: 6, height: 6, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)), const SizedBox(width: 12), Text(text, style: const TextStyle(fontSize: 12, color: Colors.grey))])
  );

  Widget _buildSystemAlerts(bool isAr, bool isDark) => Container(
    height: 200,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.redAccent.withOpacity(0.05),
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: Colors.redAccent.withOpacity(0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [const Icon(Icons.notifications_active, color: Colors.redAccent, size: 18), const SizedBox(width: 10), Text(isAr ? "تنبيهات النظام" : "System Alerts", style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 14))]),
        const SizedBox(height: 15),
        _alertText(isAr ? "رصيد الكانتين منخفض" : "Low stock in canteen"),
        _alertText(isAr ? "فشل تحديث السيرفر" : "Server update failed"),
        _alertText(isAr ? "تأخير اعتماد الرواتب" : "Payroll approval delay"),
      ],
    ),
  );

  Widget _alertText(String t) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text("• $t", style: const TextStyle(fontSize: 11, color: Colors.blueGrey)));
  Widget _tableHeader(String txt) => Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(txt, style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)));

  TableRow _staffRow(String n, String b, String net, Color c, bool isDark) => TableRow(children: [
    Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(n, style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Colors.black87))),
    Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(b, style: TextStyle(fontSize: 12, color: Colors.grey))),
    Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(net, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c))),
  ]);

  Widget _buildDeepDataCard({required bool isDark, required String title, required Widget content}) => Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: isDark ? const Color(0xFF1E293B) : Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: isDark ? Colors.white10 : Colors.grey[200]!)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const Divider(height: 25),
        content
      ])
  );

  Widget _progressRow(String n, double v, Color c) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(n, style: const TextStyle(fontSize: 11)), Text("${(v*100).toInt()}%", style: TextStyle(fontSize: 10, color: c))]),
    const SizedBox(height: 5),
    LinearProgressIndicator(value: v, color: c, backgroundColor: c.withOpacity(0.1), minHeight: 3, borderRadius: BorderRadius.circular(10))
  ]));
}