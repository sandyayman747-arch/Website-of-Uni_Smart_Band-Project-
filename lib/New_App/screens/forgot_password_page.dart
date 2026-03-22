import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  bool _isEmailValid(String email) {
    return RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
        .hasMatch(email);
  }

  void _handleReset() async {
    final isAr = Provider.of<LanguageProvider>(context, listen: false).isArabic;
    final email = _emailController.text.trim();

    if (email.isEmpty) {
      setState(() => _errorMessage = isAr ? "حقل البريد مطلوب" : "Email is required");
      return;
    }

    if (!_isEmailValid(email)) {
      setState(() => _errorMessage = isAr ? "صيغة البريد غير صحيحة" : "Invalid email format");
      return;
    }

    setState(() {
      _errorMessage = null;
      _isLoading = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF00ADFF),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.blueAccent.withOpacity(0.3), blurRadius: 10)],
            ),
            child: Row(
              children: [
                const Icon(Icons.send_rounded, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isAr
                        ? "تم إرسال تعليمات الاستعادة بنجاح"
                        : "Instructions sent to your email successfully",
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lp = Provider.of<LanguageProvider>(context);
    final isAr = lp.isArabic;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(image: AssetImage('img.png'), fit: BoxFit.cover),
            ),
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(color: Colors.black.withOpacity(0.75)),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  _buildAnimatedIcon(),
                  const SizedBox(height: 30),
                  Container(
                    width: 450,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(35),
                      border: Border.all(color: _errorMessage != null ? Colors.redAccent.withOpacity(0.5) : Colors.white.withOpacity(0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: isAr ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAr ? "أمن الحساب" : "Account Security",
                          style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          isAr ? "يرجى تأكيد بريدك الإلكتروني المسجل" : "Please confirm your registered email",
                          style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 13),
                        ),
                        const SizedBox(height: 35),

                        _buildInputLabel(isAr ? "البريد الإلكتروني" : "Admin Email", isAr),
                        _buildTextField(isAr),

                        if (_errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, right: 5, left: 5),
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                          ),

                        const SizedBox(height: 35),
                        _buildActionButton(isAr),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  _buildBackButton(isAr),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedIcon() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.3), blurRadius: 50, spreadRadius: 5)],
      ),
      child: const Icon(Icons.shield_moon_rounded, size: 90, color: Colors.cyanAccent),
    );
  }

  Widget _buildInputLabel(String label, bool isAr) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 13)),
    );
  }

  Widget _buildTextField(bool isAr) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _errorMessage != null ? Colors.redAccent : Colors.white.withOpacity(0.1)),
      ),
      child: TextField(
        controller: _emailController,
        textAlign: isAr ? TextAlign.right : TextAlign.left,
        style: const TextStyle(color: Colors.white),
        onChanged: (value) {
          if (_errorMessage != null) setState(() => _errorMessage = null);
        },
        decoration: InputDecoration(
          hintText: "admin@mica.com",
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.1), fontSize: 14),
          prefixIcon: isAr ? null : const Icon(Icons.email_outlined, color: Colors.cyanAccent, size: 20),
          suffixIcon: isAr ? const Icon(Icons.email_outlined, color: Colors.cyanAccent, size: 20) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        ),
      ),
    );
  }

  Widget _buildActionButton(bool isAr) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(
            colors: _isLoading ? [Colors.grey, Colors.grey] : [const Color(0xFF007EF4), const Color(0xFF00ADFF)]
        ),
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : _handleReset,
        style: ElevatedButton.styleFrom(backgroundColor: Colors.transparent, shadowColor: Colors.transparent),
        child: _isLoading
            ? const SizedBox(width: 25, height: 25, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(isAr ? "تأكيد وإرسال" : "CONFIRM & SEND", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildBackButton(bool isAr) {
    return TextButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: Icon(isAr ? Icons.arrow_forward_ios : Icons.arrow_back_ios, size: 14, color: Colors.cyanAccent),
      label: Text(isAr ? "رجوع للوج إن" : "Back to Login", style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
    );
  }
}
