import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

// استيراد الـ Providers الخاصة بك
import 'language_provider.dart';
import 'theme_provider.dart';

class UserSettingsPage extends StatefulWidget {
  const UserSettingsPage({super.key});

  @override
  State<UserSettingsPage> createState() => _UserSettingsPageState();
}

class _UserSettingsPageState extends State<UserSettingsPage> {
  final TextEditingController _nameController = TextEditingController(text: "Eng. Admin Name");
  final TextEditingController _emailController = TextEditingController(text: "admin@school.com");
  final TextEditingController _phoneController = TextEditingController(text: "+20 1012345678");
  final TextEditingController _passController = TextEditingController(text: "123456789");

  Uint8List? _imageBytes;

  // دالة اختيار الصورة من المعرض
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      var bytes = await image.readAsBytes();
      setState(() => _imageBytes = bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    // استدعاء الـ Providers
    final lp = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    bool isAr = lp.isArabic;
    bool isDark = themeProvider.isDarkMode;

    return Scaffold(
      // التفاعل مع الثيم المختار
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildAppBar(isAr, isDark),
              const SizedBox(height: 30),
              _buildAvatar(isDark),
              const SizedBox(height: 30),

              // قسم التحكم في النظام (المظهر واللغة)
              _buildSystemControls(isAr, isDark, lp, themeProvider),

              const SizedBox(height: 20),
              const Divider(indent: 40, endIndent: 40),
              const SizedBox(height: 20),

              _buildFields(isAr, isDark),
              const SizedBox(height: 40),
              _buildActions(isAr),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(bool isAr, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      color: isDark ? Colors.black12 : const Color(0xFFF8FAFC),
      child: Row(
        children: [
          Text(
            isAr ? "إعدادات الملف الشخصي" : "Profile Settings",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isDark) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomLeft,
          children: [
            CircleAvatar(
              radius: 60,
              backgroundColor: isDark ? Colors.white10 : Colors.grey[100],
              backgroundImage: _imageBytes != null ? MemoryImage(_imageBytes!) : null,
              child: _imageBytes == null
                  ? Icon(Icons.person, size: 70, color: isDark ? Colors.white30 : Colors.grey)
                  : null,
            ),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFF4285F4), shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        const Text("Eng. Admin Name", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text("Control Panel Manager", style: TextStyle(color: Color(0xFF4285F4), fontSize: 14)),
      ],
    );
  }

  // ويدجت التحكم في اللغة والمظهر (هنا الشغل كله)
  Widget _buildSystemControls(bool isAr, bool isDark, LanguageProvider lp, ThemeProvider tp) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          // التحكم في المظهر
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(isDark ? Icons.dark_mode : Icons.light_mode, color: Colors.amber),
            title: Text(isAr ? "المظهر الداكن" : "Dark Mode"),
            trailing: Switch(
              value: isDark,
              onChanged: (val) => tp.toggleTheme(val),
              activeColor: const Color(0xFF4285F4),
            ),
          ),
          // التحكم في اللغة
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.language, color: Colors.blue),
            title: Text(isAr ? "لغة التطبيق" : "App Language"),
            trailing: DropdownButton<bool>(
              value: isAr,
              underline: const SizedBox(),
              items: [
                DropdownMenuItem(value: true, child: Text(isAr ? "العربية" : "Arabic")),
                DropdownMenuItem(value: false, child: Text(isAr ? "English" : "English")),
              ],
              onChanged: (val) {
                if (val != null) lp.toggleLanguage(val);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFields(bool isAr, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        children: [
          _field(isAr ? "الاسم بالكامل" : "Full Name", _nameController, isDark),
          const SizedBox(height: 20),
          _field(isAr ? "البريد الإلكتروني" : "Email", _emailController, isDark),
          const SizedBox(height: 20),
          _field(isAr ? "رقم الهاتف" : "Phone Number", _phoneController, isDark),
          const SizedBox(height: 20),
          _field(isAr ? "كلمة المرور" : "Password", _passController, isDark, isPass: true),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, bool isDark, {bool isPass = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: isPass,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            suffixIcon: const Icon(Icons.edit, color: Color(0xFF4285F4), size: 18),
            filled: true,
            fillColor: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: isDark ? Colors.white10 : Colors.grey.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF4285F4)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActions(bool isAr) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(isAr ? "تم حفظ التعديلات بنجاح" : "Changes saved successfully")),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4285F4),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                isAr ? "حفظ التغييرات" : "Save Changes",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}