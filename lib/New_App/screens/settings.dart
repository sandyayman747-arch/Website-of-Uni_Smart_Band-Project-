
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'language_provider.dart';
import 'theme_provider.dart';

class AdminSettingsPage extends StatefulWidget {
  const AdminSettingsPage({super.key});

  @override
  State<AdminSettingsPage> createState() => _AdminSettingsPageState();
}

class _AdminSettingsPageState extends State<AdminSettingsPage> {
  Uint8List? _webImage;
  bool _notificationsEnabled = true;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _displayName = "أحمد محمد سامي";
  String _displayEmail = "admin@micamanager.com";

  @override
  void initState() {
    super.initState();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      final String? base64Image = prefs.getString('user_profile_image');
      if (base64Image != null) _webImage = base64Decode(base64Image);
      _displayName = prefs.getString('user_name') ?? _displayName;
      _displayEmail = prefs.getString('user_email') ?? _displayEmail;
      _notificationsEnabled = prefs.getBool('notifications_on') ?? true;
      _nameController.text = _displayName;
      _emailController.text = _displayEmail;
    });
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      final Uint8List bytes = await pickedFile.readAsBytes();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_profile_image', base64Encode(bytes));
      setState(() => _webImage = bytes);
    }
  }

  void _showEditSheet(bool isAr, {bool changePassword = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: const BorderRadius.vertical(top: Radius.circular(30))),
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 20, top: 20, left: 25, right: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(changePassword ? (isAr ? "تغيير كلمة المرور" : "Change Password") : (isAr ? "تعديل الملف" : "Edit Profile"),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            if (!changePassword) ...[
              TextField(controller: _nameController, decoration: InputDecoration(labelText: isAr ? "الاسم" : "Name", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
              const SizedBox(height: 15),
              TextField(controller: _emailController, decoration: InputDecoration(labelText: isAr ? "الإيميل" : "Email", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
            ] else ...[
              TextField(obscureText: true, decoration: InputDecoration(labelText: isAr ? "كلمة المرور الجديدة" : "New Password", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
            ],
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: () async {
                if (!changePassword) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setString('user_name', _nameController.text);
                  await prefs.setString('user_email', _emailController.text);
                  setState(() {
                    _displayName = _nameController.text;
                    _displayEmail = _emailController.text;
                  });
                }
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 55), backgroundColor: Colors.indigo, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              child: Text(isAr ? "حفظ" : "Save", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final tp = Provider.of<ThemeProvider>(context);
    final isAr = lp.isArabic;
    final isDark = tp.isDarkMode;

    return Scaffold(
      body: Directionality(
        textDirection: isAr ? TextDirection.rtl : TextDirection.ltr,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(isAr ? "الإعدادات العامة" : "General Settings", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.indigo[900])),
              const SizedBox(height: 25),
              _card([
                ListTile(
                  contentPadding: const EdgeInsets.all(15),
                  leading: _buildAvatarWithPicker(),
                  title: Text(_displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text(_displayEmail, style: const TextStyle(fontSize: 12)),
                  trailing: IconButton(onPressed: () => _showEditSheet(isAr), icon: const Icon(Icons.edit_rounded, color: Colors.indigo, size: 22)),
                ),
              ]),
              const SizedBox(height: 25),
              _header(isAr ? "إعدادات الحساب" : "Account Settings"),
              _card([
                _action(isAr ? "تغيير كلمة المرور" : "Change Password", Icons.lock_outline, Colors.redAccent, "", () => _showEditSheet(isAr, changePassword: true)),
                const Divider(height: 1),
                _toggle(isAr ? "الإشعارات" : "Notifications", Icons.notifications_active_outlined, Colors.blue, _notificationsEnabled, (v) async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.setBool('notifications_on', v);
                  setState(() => _notificationsEnabled = v);
                }),
                const Divider(height: 1),
                _toggle(isAr ? "الوضع الليلي" : "Dark Mode", Icons.dark_mode_outlined, Colors.indigo, isDark, (v) => tp.toggleTheme(v)),
                const Divider(height: 1),
                _action(isAr ? "اللغة" : "Language", Icons.language_outlined, Colors.orange, isAr ? "العربية" : "English", () => lp.toggleLanguage(!isAr)),
              ]),
              const SizedBox(height: 25),
              _header(isAr ? "النشاط الأخير" : "Recent Activity"),
              _card([
                _item("Payment for Mazen", "2m ago", Icons.payment, Colors.green, isDark),
                _item("Staff update: Ahmed", "15m ago", Icons.person, Colors.blue, isDark),
              ]),
              const SizedBox(height: 30),
              Center(child: Text(isAr ? "الإصدار v1.0.0" : "Version v1.0.0", style: const TextStyle(color: Colors.grey, fontSize: 11))),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarWithPicker() {
    return Stack(
      children: [
        CircleAvatar(radius: 35, backgroundColor: Colors.indigo.withOpacity(0.1), backgroundImage: _webImage != null ? MemoryImage(_webImage!) : null, child: _webImage == null ? const Icon(Icons.person, size: 30) : null),
        Positioned(bottom: 0, right: 0, child: GestureDetector(onTap: _pickImage, child: const CircleAvatar(radius: 12, backgroundColor: Colors.white, child: Icon(Icons.camera_alt, size: 14, color: Colors.indigo)))),
      ],
    );
  }

  Widget _card(List<Widget> children) => Container(decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(20)), child: Column(children: children));
  Widget _header(String t) => Padding(padding: const EdgeInsets.only(bottom: 10, left: 10, right: 10), child: Text(t, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueGrey)));
  Widget _item(String t, String s, IconData i, Color c, bool d) => ListTile(leading: Icon(i, color: c, size: 20), title: Text(t, style: TextStyle(fontSize: 12, color: d ? Colors.white70 : Colors.black87)), trailing: Text(s, style: const TextStyle(fontSize: 10, color: Colors.grey)));
  Widget _action(String t, IconData i, Color c, dynamic trail, VoidCallback onTap) => ListTile(onTap: onTap, leading: Icon(i, color: c), title: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)), trailing: trail is String && trail.isNotEmpty ? Text(trail) : const Icon(Icons.chevron_right, size: 20));
  Widget _toggle(String t, IconData i, Color c, bool v, Function(bool) on) => ListTile(leading: Icon(i, color: c), title: Text(t, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)), trailing: Switch(value: v, onChanged: on, activeColor: Colors.indigo));
}