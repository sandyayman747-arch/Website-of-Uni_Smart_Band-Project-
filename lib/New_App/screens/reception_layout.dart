import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استدعاء كافة الملفات المطلوبة
import 'notifications_page.dart';
import 'recharge_wallet.dart';
import 'reception_dashboard.dart';
import 'student_directory.dart';
import 'reception_settings.dart';
import 'support_page.dart';
import 'language_provider.dart';
import 'theme_provider.dart';
import 'login_page.dart';

class ReceptionLayout extends StatefulWidget {
  const ReceptionLayout({super.key});

  @override
  State<ReceptionLayout> createState() => _ReceptionLayoutState();
}

class _ReceptionLayoutState extends State<ReceptionLayout> {
  String _selectedMenu = 'dashboard';

  // دالة تحديد المحتوى المعروض بناءً على الخيار المختار
  Widget _getContentScreen() {
    switch (_selectedMenu) {
      case 'dashboard':
        return const ReceptionDashboard();
      case 'recharge':
        return RechargeWallet(userEmail: 'manar@gmail.com');
      case 'students':
        return const StudentDirectory();
      case 'notifications':
        return NotificationsPage();
      case 'settings':
        return const ReceptionSettings();
      case 'support':
        return const SupportPage();
      default:
        return const ReceptionDashboard();
    }
  }

  // دالة معالجة الضغط على عناصر القائمة الجانبية (تم التعديل هنا)
  void _onMenuSelected(String key) {
    if (key == 'logout') {
      // الحل النهائي لمنع الشاشة البيضاء عند تسجيل الخروج
      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
      );
    } else {
      setState(() => _selectedMenu = key);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isDark = themeProvider.isDarkMode;
    bool isAr = lp.isArabic;

    return Scaffold(
      body: Row(
        children: [
          // أولاً: القائمة الجانبية (Sidebar)
          Container(
            width: 260,
            color: const Color(0xFF1E293B),
            child: Column(
              children: [
                const SizedBox(height: 50),
                _buildSidebarHeader(isAr),
                const SizedBox(height: 40),
                _buildMenuItem(Icons.dashboard_customize_outlined, 'dashboard', isAr ? "الرئيسية" : "Dashboard"),
                _buildMenuItem(Icons.account_balance_wallet_outlined, 'recharge', isAr ? "شحن المحفظة" : "Recharge Wallet"),
                _buildMenuItem(Icons.badge_outlined, 'students', isAr ? "دليل الطلاب" : "Student Directory"),
                _buildMenuItem(Icons.notifications_none_outlined, 'notifications', isAr ? "الإشعارات" : "Notifications"),
                _buildMenuItem(Icons.settings_outlined, 'settings', isAr ? "الإعدادات" : "Settings"),
                _buildMenuItem(Icons.help_outline, 'support', isAr ? "الدعم الفني" : "Support"),
                const Spacer(),
                const Divider(color: Colors.white10, indent: 20, endIndent: 20),
                _buildMenuItem(Icons.logout, 'logout', isAr ? "تسجيل الخروج" : "Logout", isLogout: true),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // ثانياً: منطقة المحتوى المتغير
          Expanded(
            child: Column(
              children: [
                // الشريط العلوي (Header)
                Container(
                  height: 70,
                  color: Theme.of(context).cardColor,
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Row(
                    children: [
                      // عنوان الصفحة الحالية
                      Text(
                          _getPageTitle(isAr),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                      ),
                      const Spacer(),
                      // زر تبديل الثيم
                      IconButton(
                        icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
                        onPressed: () => themeProvider.toggleTheme(!isDark),
                      ),
                      const SizedBox(width: 15),
                      // صورة المستخدم
                      const CircleAvatar(
                        backgroundColor: Colors.cyan,
                        child: Text("M", style: TextStyle(color: Colors.white)),
                      ),
                      const SizedBox(width: 10),
                      Text(isAr ? "المسؤول" : "Admin"),
                    ],
                  ),
                ),

                // عرض الصفحة المختارة
                Expanded(
                  child: Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: Directionality(
                        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
                        child: _getContentScreen()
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

  // ويدجت رأس القائمة الجانبية
  Widget _buildSidebarHeader(bool isAr) {
    return Column(
      children: [
        const Icon(Icons.support_agent, color: Colors.cyanAccent, size: 40),
        const SizedBox(height: 10),
        Text(
            isAr ? "قسم الاستقبال" : "RECEPTION DESK",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)
        ),
      ],
    );
  }

  // ويدجت عناصر القائمة
  Widget _buildMenuItem(IconData icon, String key, String title, {bool isLogout = false}) {
    bool isSelected = _selectedMenu == key;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      child: ListTile(
        onTap: () => _onMenuSelected(key),
        leading: Icon(
            icon,
            color: isLogout ? Colors.redAccent : (isSelected ? Colors.cyanAccent : Colors.grey[400])
        ),
        title: Text(
            title,
            style: TextStyle(
              color: isLogout ? Colors.redAccent : (isSelected ? Colors.white : Colors.grey[400]),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            )
        ),
        tileColor: isSelected ? Colors.cyanAccent.withOpacity(0.1) : Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // دالة جلب عنوان الصفحة
  String _getPageTitle(bool isAr) {
    switch (_selectedMenu) {
      case 'dashboard':
        return isAr ? "لوحة التحكم" : "Dashboard";
      case 'recharge':
        return isAr ? "شحن رصيد الطلاب" : "Recharge Student Wallet";
      case 'students':
        return isAr ? "البحث عن الطلاب" : "Student Directory";
      case 'settings':
        return isAr ? "إعدادات النظام" : "System Settings";
      case 'notifications':
        return isAr ? "الإشعارات" : "Notifications";
      case 'support':
        return isAr ? "الدعم الفني" : "Technical Support";
      default:
        return "";
    }
  }
}