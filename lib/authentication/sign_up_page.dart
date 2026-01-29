import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();

  String _selectedGender = 'Male';
  bool obscurePassword = true;
  bool agreeToTerms = false;

  void signupUser() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String name = nameController.text.trim();
    String age = ageController.text.trim();

    if (name.isEmpty || age.isEmpty) {
      _showErrorDialogWithMessage(
          context, 'Please fill in all profile details.');
      return;
    }

    final emailRegex =
        RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
    if (!emailRegex.hasMatch(email)) {
      _showErrorDialogWithMessage(
          context, 'Please enter a valid email address.');
      return;
    }

    if (!agreeToTerms) {
      _showErrorDialogWithMessage(
          context, 'Kindly agree to the terms before creating an account.');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppColors.primary)),
    );

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        await DatabaseService().syncUserProfile(
          userCredential.user!,
          extraData: {
            'name': name,
            'age': int.tryParse(age) ?? 0,
            'gender': _selectedGender,
          },
        );
      }

      Navigator.pop(context); // Close loading
      Navigator.pushReplacementNamed(context, '/signupsuccess');
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context);
      _showErrorDialogWithMessage(context, e.message ?? 'An error occurred');
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialogWithMessage(context, 'An unknown error occurred.');
    }
  }

  void _showErrorDialogWithMessage(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return ElasticIn(
          child: AlertDialog(
            backgroundColor: AppColors.surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('Oops!',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            content: Text(message,
                style: const TextStyle(color: AppColors.textSecondary)),
            actions: [
              TextButton(
                child: const Text('Retry',
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  height: 120,
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Create Account",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        "Join our learning community",
                        style: TextStyle(
                            fontSize: 16, color: Colors.white.withOpacity(0.6)),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: FadeInUp(
                  duration: const Duration(milliseconds: 800),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Full Name"),
                          _buildInputField(
                              controller: nameController,
                              hint: "John Doe",
                              icon: Icons.person_outline),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Age"),
                                    _buildInputField(
                                        controller: ageController,
                                        hint: "25",
                                        icon: Icons.calendar_today,
                                        isNumber: true),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Gender"),
                                    Container(
                                      height: 55,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 15),
                                      decoration: BoxDecoration(
                                        color: AppColors.surface,
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.1)),
                                      ),
                                      child: DropdownButtonHideUnderline(
                                        child: DropdownButton<String>(
                                          value: _selectedGender,
                                          dropdownColor: AppColors.surface,
                                          isExpanded: true,
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontFamily: 'Poppins'),
                                          icon: const Icon(
                                              Icons.keyboard_arrow_down,
                                              color: AppColors.primary),
                                          items: ['Male', 'Female', 'Other']
                                              .map((String value) {
                                            return DropdownMenuItem<String>(
                                                value: value,
                                                child: Text(value));
                                          }).toList(),
                                          onChanged: (val) => setState(
                                              () => _selectedGender = val!),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          _buildLabel("Email Address"),
                          _buildInputField(
                              controller: emailController,
                              hint: "example@mail.com",
                              icon: Icons.email_outlined),
                          const SizedBox(height: 20),
                          _buildLabel("Password"),
                          _buildInputField(
                            controller: passwordController,
                            hint: "••••••••",
                            icon: Icons.lock_outline_rounded,
                            isPassword: true,
                            isPasswordVisible: !obscurePassword,
                            onTogglePassword: () => setState(
                                () => obscurePassword = !obscurePassword),
                          ),
                          const SizedBox(height: 25),
                          Row(
                            children: [
                              Transform.scale(
                                scale: 0.9,
                                child: Checkbox(
                                  value: agreeToTerms,
                                  onChanged: (val) => setState(
                                      () => agreeToTerms = val ?? false),
                                  activeColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(5)),
                                  side: BorderSide(
                                      color: Colors.white.withOpacity(0.3)),
                                ),
                              ),
                              const Expanded(
                                child: Text(
                                  "I agree to the Terms & Conditions",
                                  style: TextStyle(
                                      fontSize: 13, color: Colors.white60),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          GestureDetector(
                            onTap: signupUser,
                            child: Container(
                              height: 60,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: AppColors.primaryGradient,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow:
                                    AppColors.glowShadow(AppColors.primary),
                              ),
                              child: const Center(
                                child: Text(
                                  "Sign Up",
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text("Already a member? ",
                                    style: TextStyle(color: Colors.white60)),
                                GestureDetector(
                                  onTap: () => Navigator.pushReplacementNamed(
                                      context, '/loginpage'),
                                  child: const Text("Sign In",
                                      style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white70),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    bool isNumber = false,
    VoidCallback? onTogglePassword,
  }) {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !isPasswordVisible,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          icon: Icon(icon, color: AppColors.primary.withOpacity(0.7), size: 20),
          hintText: hint,
          hintStyle:
              TextStyle(color: Colors.white.withOpacity(0.2), fontSize: 14),
          border: InputBorder.none,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    isPasswordVisible
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    color: Colors.white38,
                    size: 18,
                  ),
                  onPressed: onTogglePassword,
                )
              : null,
        ),
      ),
    );
  }
}
