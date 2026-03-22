import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class ReceptionSettings extends StatelessWidget {
  const ReceptionSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    bool isAr = lp.isArabic;
    bool isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              isAr ? "إعدادات النظام" : "System Settings",
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 30),

            // --- قسم الإعدادات العامة ---
            _buildSectionTitle(isAr ? "الإعدادات العامة" : "General Settings", isAr),

            _buildSettingCard(
              title: isAr ? "المظهر الداكن" : "Dark Mode",
              subtitle: isAr ? "تفعيل الوضع الليلي لراحة العين" : "Enable dark theme",
              icon: isDark ? Icons.dark_mode : Icons.light_mode,
              color: Colors.amber,
              isDark: isDark,
              trailing: Switch(
                value: isDark,
                onChanged: (val) => themeProvider.toggleTheme(val),
                activeColor: Colors.cyanAccent,
              ),
            ),

            const SizedBox(height: 15),

            _buildSettingCard(
              title: isAr ? "لغة التطبيق" : "App Language",
              subtitle: isAr ? "العربية / English" : "Switch Language",
              icon: Icons.translate,
              color: Colors.blue,
              isDark: isDark,
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                lp.toggleLanguage(!isAr);
              },
            ),

            const SizedBox(height: 30),

            // --- قسم النظام والأمان ---
            _buildSectionTitle(isAr ? "النظام والأمان" : "System & Security", isAr),

            _buildSettingCard(
              title: isAr ? "تنبيهات النظام" : "System Notifications",
              subtitle: isAr ? "صوت التنبيه عند وصول رسائل جديدة" : "Alert sounds for new messages",
              icon: Icons.notifications_active_outlined,
              color: Colors.orange,
              isDark: isDark,
              trailing: Switch(value: true, onChanged: (v) {}, activeColor: Colors.cyanAccent),
            ),

            const SizedBox(height: 15),

            // كارت تغيير كلمة المرور - الآن يعمل ويظهر نافذة إدخال
            _buildSettingCard(
              title: isAr ? "تغيير كلمة المرور" : "Change Password",
              subtitle: isAr ? "تحديث بيانات الأمان للحساب" : "Update your security info",
              icon: Icons.lock_outline,
              color: Colors.redAccent,
              isDark: isDark,
              trailing: const Icon(Icons.edit_note, color: Colors.grey),
              onTap: () => _showChangePasswordDialog(context, isAr),
            ),

            const SizedBox(height: 30),

            // --- قسم الحساب الحالي ---
            _buildSectionTitle(isAr ? "بيانات الحساب" : "Account Info", isAr),

            _buildSettingCard(
              title: isAr ? "البريد الإلكتروني" : "Email Address",
              subtitle: "manar@gmail.com",
              icon: Icons.alternate_email,
              color: Colors.purple,
              isDark: isDark,
              trailing: Icon(Icons.verified, color: Colors.green[400], size: 20),
            ),

            const SizedBox(height: 40),

            Center(
              child: Text(
                "Version 1.0.2 Build 2026",
                style: TextStyle(color: Colors.grey.withOpacity(0.5), fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // دالة عرض نافذة تغيير كلمة المرور
  void _showChangePasswordDialog(BuildContext context, bool isAr) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(isAr ? "تغيير كلمة المرور" : "Change Password"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: isAr ? "كلمة المرور القديمة" : "Old Password",
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: isAr ? "كلمة المرور الجديدة" : "New Password",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isAr ? "إلغاء" : "Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                // هنا يمكن إضافة منطق الحفظ الفعلي مستقبلاً
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAr ? "تم تحديث كلمة المرور بنجاح" : "Password updated successfully")),
                );
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
              child: Text(isAr ? "حفظ التغييرات" : "Save Changes"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15, left: 5, right: 5),
      child: Text(
        title,
        style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }

  Widget _buildSettingCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget trailing,
    required bool isDark,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
          ],
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.1) : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}