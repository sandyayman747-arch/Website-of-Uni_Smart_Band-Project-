
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isAr = lp.isArabic;
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isAr ? "إعدادات الملف الشخصي" : "Profile Settings",
          style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 70,
                      backgroundColor: isDark ? Colors.white10 : Colors.grey[200],
                      backgroundImage: const NetworkImage('https://via.placeholder.com/150'), // صورتك هنا
                    ),
                    PositionRectangle(isAr),
                  ],
                ),
                const SizedBox(height: 15),
                Text(
                  "Eng. Admin Name",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                ),
                Text(
                  "Super Admin",
                  style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 40),

                _buildInfoSection(isAr, isDark),
                const SizedBox(height: 30),

                _buildActionButtons(isAr),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget PositionRectangle(bool isAr) {
    return Positioned(
      bottom: 0,
      right: isAr ? null : 0,
      left: isAr ? 0 : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
        child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildInfoSection(bool isAr, bool isDark) {
    return Column(
      children: [
        _buildTextField(isAr ? "الاسم بالكامل" : "Full Name", "Eng. Admin Name", isDark),
        const SizedBox(height: 20),
        _buildTextField(isAr ? "البريد الإلكتروني" : "Email Address", "admin@school.com", isDark),
        const SizedBox(height: 20),
        _buildTextField(isAr ? "رقم الهاتف" : "Phone Number", "+20 1012345678", isDark),
        const SizedBox(height: 20),
        _buildTextField(isAr ? "كلمة المرور" : "Password", "••••••••••••", isDark, isPassword: true),
      ],
    );
  }

  Widget _buildTextField(String label, String value, bool isDark, {bool isPassword = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          obscureText: isPassword,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: value,
            hintStyle: TextStyle(color: isDark ? Colors.white70 : Colors.black87),
            filled: true,
            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            suffixIcon: const Icon(Icons.edit_outlined, size: 18, color: Colors.blueAccent),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(bool isAr) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blueAccent,
              padding: const EdgeInsets.symmetric(vertical: 20),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(isAr ? "حفظ التغييرات" : "Save Changes", style: const TextStyle(color: Colors.white)),
          ),
        ),
        const SizedBox(width: 15),
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 25),
            side: const BorderSide(color: Colors.redAccent),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: Text(isAr ? "خروج" : "Logout", style: const TextStyle(color: Colors.redAccent)),
        ),
      ],
    );
  }
}