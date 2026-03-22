import 'forgot_password_page.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'main_layout.dart';      // التصميم الخاص بالمدير والكنترول
import 'reception_layout.dart'; // التصميم الجديد الخاص بالريسبشن
import 'language_provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isCodeSent = false;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  // قائمة الإيميلات المسموح لها بالدخول فقط
  final List<String> _allowedEmails = [
    'manar@gmail.com',
    'ahmed@gmail.com',
    'hesham@gmail.com'
  ];

  // ميثود معالجة تسجيل الدخول المعدلة بالكامل
  void _handleLogin() async {
    final lp = Provider.of<LanguageProvider>(context, listen: false);
    final isAr = lp.isArabic;
    String email = _emailController.text.toLowerCase().trim();

    // المرحلة الأولى: إرسال الكود
    if (!_isCodeSent) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        setState(() {
          _isLoading = false;
          _isCodeSent = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isAr ? "تم إرسال كود التحقق (تخطي للمعاينة)" : "Verification code sent (Bypass enabled)"),
            backgroundColor: Colors.blueAccent,
          ),
        );
      }
      return;
    }

    // المرحلة الثانية: التحقق الفعلي من الحسابات المسموحة
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) {
      setState(() => _isLoading = false);

      // الفحص الصارم: هل الإيميل موجود في القائمة المسموحة؟
      if (_allowedEmails.contains(email)) {

        if (email == 'manar@gmail.com') {
          // منار تدخل صفحة الاستقبال
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const ReceptionLayout()),
                (route) => false,
          );
        } else {
          // أحمد وهشام يدخلون صفحة المدير/الكنترول
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => MainLayout(userEmail: email)),
                (route) => false,
          );
        }
      } else {
        // إظهار رسالة خطأ في حالة الإيميلات غير المصرح لها
        _showAccessDeniedDialog(isAr);
      }
    }
  }

  // نافذة تنبيه لرفض الدخول
  void _showAccessDeniedDialog(bool isAr) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            const Icon(Icons.gpp_bad, color: Colors.redAccent),
            const SizedBox(width: 10),
            Text(isAr ? "وصول مرفوض" : "Access Denied", style: const TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          isAr
              ? "عذراً، هذا الحساب غير مسجل في النظام. يرجى مراجعة الإدارة."
              : "Sorry, this account is not registered in the system. Please contact admin.",
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isAr ? "حسناً" : "OK", style: const TextStyle(color: Colors.cyanAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final isAr = lp.isArabic;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: TextButton.icon(
              onPressed: () => lp.toggleLanguage(!lp.isArabic),
              icon: const Icon(Icons.language, color: Colors.cyanAccent, size: 20),
              label: Text(
                isAr ? "English" : "العربية",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              style: TextButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black,
            child: Image.asset(
              'assets/img.png',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFF1A1A1A)),
            ),
          ),
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.8),
                  Colors.black.withOpacity(0.6),
                  Colors.black.withOpacity(0.9),
                ],
              ),
            ),
          ),
          CustomPaint(size: MediaQuery.of(context).size, painter: ParticlePainter()),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  _buildMicaLogo(isAr),
                  const SizedBox(height: 30),
                  _buildGlassCard(isAr),
                  const SizedBox(height: 40),
                  Text(
                    isAr ? "دعم ميكا الفني © 2026" : "MICA Technical Support © 2026",
                    style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMicaLogo(bool isAr) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            boxShadow: [
              BoxShadow(color: Colors.blueAccent.withOpacity(0.4), blurRadius: 30, spreadRadius: 5)
            ],
          ),
          child: ClipOval(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset(
                'assets/logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.business, size: 50, color: Colors.blue),
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          "MICA - MANAGER",
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.5),
        ),
        Text(
          isAr ? "لوحة تحكم الإدارة العليا" : "Upper Management Control Panel",
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildGlassCard(bool isAr) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          width: 420,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInputLabel(isAr ? "البريد الإلكتروني" : "Email Address"),
              _buildTextField(
                controller: _emailController,
                hint: "admin@mica.com",
                icon: Icons.alternate_email_rounded,
              ),
              const SizedBox(height: 20),
              _buildInputLabel(isAr ? "كلمة المرور" : "Password"),
              _buildTextField(
                controller: _passwordController,
                hint: "********",
                icon: Icons.lock_outline_rounded,
                isPass: true,
              ),
              if (_isCodeSent) ...[
                const SizedBox(height: 20),
                _buildInputLabel(isAr ? "كود التحقق (تخطي للمعاينة)" : "Verification Code"),
                _buildTextField(
                  controller: _otpController,
                  hint: isAr ? "أدخل أي كود" : "Any code works",
                  icon: Icons.security_rounded,
                ),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: isAr ? Alignment.centerLeft : Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordPage()));
                  },
                  child: Text(
                    isAr ? "نسيت كلمة السر؟" : "Forgot Password?",
                    style: const TextStyle(color: Colors.cyanAccent, fontSize: 12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildLoginButton(isAr),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 5, right: 5),
      child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String hint, required IconData icon, bool isPass = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPass && !_isPasswordVisible,
        style: const TextStyle(color: Colors.black87, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF007EF4), size: 18),
          suffixIcon: isPass
              ? IconButton(
              icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.grey, size: 18),
              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible))
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
        ),
      ),
    );
  }

  Widget _buildLoginButton(bool isAr) {
    String buttonText = isAr ? "دخول النظام" : "ENTER SYSTEM";
    if (!_isCodeSent) {
      buttonText = isAr ? "إرسال كود التحقق" : "SEND CODE";
    }

    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: const LinearGradient(colors: [Color(0xFF007EF4), Color(0xFF00ADFF)]),
        boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
        ),
        child: _isLoading
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(buttonText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.1);
    final random = Random(42);
    for (int i = 0; i < 50; i++) {
      canvas.drawCircle(Offset(random.nextDouble() * size.width, random.nextDouble() * size.height), random.nextDouble() * 1.5, paint);
    }
  }
  @override bool shouldRepaint(CustomPainter oldDelegate) => false;
}