import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_learn_prototype/services/database.dart';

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
    final passwordRegex = RegExp(r"^(?=.*\d).{8,}$");

    if (!emailRegex.hasMatch(email)) {
      _showErrorDialogWithMessage(
          context, 'Please enter a valid email address.');
      return;
    }

    if (!passwordRegex.hasMatch(password)) {
      _showErrorDialogWithMessage(context,
          'Password must be at least 8 characters long and contain at least one number.');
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
          child: CircularProgressIndicator(color: Color(0xFF4695F1))),
    );

    try {
      UserCredential userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save extra profile data to Firestore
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
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Oops!',
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontFamily: 'Poppins')),
          content: Text(message, style: const TextStyle(fontFamily: 'Poppins')),
          actions: [
            TextButton(
              child: const Text('OK',
                  style: TextStyle(
                      color: Color(0xFF4695F1), fontWeight: FontWeight.bold)),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  void _termsAndConditions(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Terms & Conditions",
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const SingleChildScrollView(
          child: Text(
            "By using this app, you agree to our policies regarding data usage and learning progress tracking. We value your privacy and aim to provide the best sign language learning experience.",
            style: TextStyle(fontFamily: 'Poppins'),
          ),
        ),
        actions: [
          TextButton(
            child: const Text("Close"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Container(
                height: 140,
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFamily: 'Poppins',
                      ),
                    ),
                    Text(
                      "Start your journey with us today",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.9),
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
              // Form
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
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
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 15),
                                    decoration: BoxDecoration(
                                        color: Colors.grey[100],
                                        borderRadius:
                                            BorderRadius.circular(18)),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _selectedGender,
                                        isExpanded: true,
                                        items: ['Male', 'Female', 'Other']
                                            .map((String value) {
                                          return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value,
                                                  style: const TextStyle(
                                                      fontFamily: 'Poppins')));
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

                        // Terms
                        Row(
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: agreeToTerms,
                                onChanged: (val) =>
                                    setState(() => agreeToTerms = val ?? false),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(5)),
                                activeColor: const Color(0xFF4695F1),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => _termsAndConditions(context),
                                child: Text(
                                  "I agree to the Terms & Conditions",
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                      fontFamily: 'Poppins',
                                      decoration: TextDecoration.underline),
                                ),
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
                              gradient: const LinearGradient(colors: [
                                Color(0xFF4695F1),
                                Color(0xFF3B82F6)
                              ]),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                    color: const Color(0xFF4695F1)
                                        .withOpacity(0.3),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8))
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                "Sign Up",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins'),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Already a member? ",
                                style: TextStyle(
                                    color: Colors.grey, fontFamily: 'Poppins')),
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, '/loginpage'),
                              child: const Text(
                                "Sign In",
                                style: TextStyle(
                                    color: Color(0xFF4695F1),
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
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
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF2D3142),
            fontFamily: 'Poppins'),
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
      decoration: BoxDecoration(
          color: Colors.grey[100], borderRadius: BorderRadius.circular(18)),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextFormField(
        controller: controller,
        obscureText: isPassword && !isPasswordVisible,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(fontFamily: 'Poppins'),
        decoration: InputDecoration(
          icon: Icon(icon, color: Colors.grey[400], size: 22),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          border: InputBorder.none,
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                      isPasswordVisible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: Colors.grey[400],
                      size: 20),
                  onPressed: onTogglePassword,
                )
              : null,
        ),
      ),
    );
  }
}
