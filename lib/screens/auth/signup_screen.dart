import 'package:college_helpdesk/screens/admin/admin_dashboard.dart';
import 'package:college_helpdesk/screens/student/student_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'verify_email_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with SingleTickerProviderStateMixin {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final phoneController = TextEditingController();
  final departmentController = TextEditingController();

  bool loading = false;
  bool hidePassword = true;
  bool acceptTerms = false;

  /// 🔐 ADMIN EMAILS
  final List<String> adminEmails = [
    "admin@college.com",
    "principal@college.com",
    "hod@college.com",
    "adianzaassistant@gmail.com"
    "kaashcloud@gmail.com"
  ];

  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    departmentController.dispose();
    _controller.dispose();
    super.dispose();
  }

  // ================= SIGNUP FUNCTION =================
  Future<void> signupUser() async {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.length < 6 ||
        phoneController.text.isEmpty ||
        departmentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("All fields are required")),
      );
      return;
    }

    if (!acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please accept Terms & Conditions"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      setState(() => loading = true);

      final cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      /// 📧 SEND EMAIL VERIFICATION
      await cred.user!.sendEmailVerification();

      await cred.user!.updateDisplayName(
        nameController.text.trim(),
      );

      final email = emailController.text.trim();
      final bool isAdmin = adminEmails.contains(email);
      final String role = isAdmin ? "admin" : "student";

      await FirebaseFirestore.instance
          .collection("users")
          .doc(cred.user!.uid)
          .set({
        "uid": cred.user!.uid,
        "name": nameController.text.trim(),
        "email": email,
        "phone": phoneController.text.trim(),

        /// 🔥 DEPARTMENT → ALL CAPITAL LETTERS
        "department": departmentController.text.trim().toUpperCase(),

        "role": role,
        "emailVerified": false,
        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Verification email sent. Please verify your email.",
          ),
          backgroundColor: Colors.green,
        ),
      );

      /// 👉 GO TO VERIFY EMAIL SCREEN
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const VerifyEmailScreen(),
        ),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? "Signup failed")),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0F2027),
              Color(0xFF203A43),
              Color(0xFF2C5364),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(22),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.person_add_alt_1,
                          size: 70, color: Colors.indigo),
                      const SizedBox(height: 10),

                      const Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 24),

                      _input(nameController, "Full Name",
                          Icons.person_outline),
                      const SizedBox(height: 14),
                      _input(emailController, "Email",
                          Icons.email_outlined),
                      const SizedBox(height: 14),
                      _input(phoneController, "Phone Number",
                          Icons.phone),
                      const SizedBox(height: 14),
                      _input(departmentController, "Department",
                          Icons.apartment),
                      const SizedBox(height: 14),

                      _input(
                        passwordController,
                        "Password",
                        Icons.lock_outline,
                        obscure: hidePassword,
                        suffix: IconButton(
                          icon: Icon(
                            hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => hidePassword = !hidePassword),
                        ),
                      ),

                      const SizedBox(height: 12),

                      /// ✅ TERMS & CONDITIONS
                      Row(
                        children: [
                          Checkbox(
                            value: acceptTerms,
                            onChanged: (val) =>
                                setState(() => acceptTerms = val ?? false),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(
                                      () => acceptTerms = !acceptTerms),
                              child: const Text(
                                "I agree to the Terms & Conditions",
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: loading ? null : signupUser,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.indigo,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: loading
                              ? const CircularProgressIndicator(
                              color: Colors.white)
                              : const Text(
                            "CREATE ACCOUNT",
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child:
                        const Text("Already have an account? Login"),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= INPUT FIELD =================
  Widget _input(
      TextEditingController controller,
      String label,
      IconData icon, {
        bool obscure = false,
        Widget? suffix,
      }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
