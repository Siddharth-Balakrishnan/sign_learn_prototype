import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({Key? key}) : super(key: key);

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool obscurePassword = true;
  bool agreeToTerms = false;

  void _showErrorDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: Colors.red.shade500.withOpacity(0.8),
          title: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              const Text(
                'Oops!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: const Text(
            'Kindly agree to the terms before creating an account.',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Poppins',
              color: Colors.white,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'OK',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _termsAndConditions(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: Colors.white.withOpacity(0.9),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Terms and Conditions',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.6,
            ),
            child: SingleChildScrollView(
              child: Text(
                'Effective Date: [Date]\n\n'
                'Welcome to [App Name]! By using our app, you agree to these Terms and Conditions.\n\n'
                '1. Acceptance\n'
                'By using [App Name], you accept these Terms. If you disagree, do not use the app.\n\n'
                '2. Changes\n'
                'We may update these Terms. Continued use of the app means you accept any changes.\n\n'
                '3. Eligibility\n'
                'You must be at least [age] years old to use the app.\n\n'
                '4. Account\n'
                'You may need to create an account. Keep your account details secure and notify us of any unauthorized use.\n\n'
                '5. Prohibited Use\n'
                'Do not use the app for illegal purposes, disrupt its operation, or impersonate others.\n\n'
                '6. Content\n'
                'The app\'s content is our property. Do not reproduce or distribute it without permission.\n\n'
                '7. Privacy\n'
                'Your use of the app is governed by our [Privacy Policy], available [here].\n\n'
                '8. Disclaimers\n'
                'The app is provided "as is" without warranties. We are not liable for any damages arising from its use.\n\n'
                '9. Indemnification\n'
                'You agree to indemnify us for any claims related to your use of the app or violation of these Terms.\n\n'
                '10. Termination\n'
                'We can terminate your access to the app for any reason.\n\n'
                '11. Governing Law\n'
                'These Terms are governed by the laws of [State/Country]. Disputes will be resolved in [City, State/Country].\n\n'
                '12. Contact\n'
                'For questions, contact us at [Contact Information].',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void signupUser() async {
    // Basic input validation before Firebase call
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    // Email validation regex
    final emailRegex =
        RegExp(r"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$");
    // Password validation regex (at least 8 characters, at least one number)
    final passwordRegex = RegExp(r"^(?=.*\d).{8,}$");

    // Email validation
    if (!emailRegex.hasMatch(email)) {
      _showErrorDialogWithMessage(
          context, 'Please enter a valid email address.');
      return;
    }

    // Password validation
    if (!passwordRegex.hasMatch(password)) {
      _showErrorDialogWithMessage(context,
          'Password must be at least 8 characters long and contain at least one number.');
      return;
    }

    // Show loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const Center(child: CircularProgressIndicator());
      },
    );

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // If login is successful, navigate to homepage
      Navigator.pushReplacementNamed(context, '/signupsuccess');
    } on FirebaseAuthException catch (e) {
      // Close the loading dialog
      Navigator.pop(context);

      // Debug print actual Firebase error code
      print("FirebaseAuthException: ${e.code}");

      // Handle specific Firebase errors
      if (e.code == 'email-already-in-use') {
        _showErrorDialogWithMessage(context, 'This email is already in use.');
      } else if (e.code == 'invalid-email') {
        _showErrorDialogWithMessage(context, 'The email format is invalid.');
      } else if (e.code == 'weak-password') {
        _showErrorDialogWithMessage(context, 'The password is too weak.');
      } else if (e.code == 'operation-not-allowed') {
        _showErrorDialogWithMessage(context, 'Account creation is disabled.');
      } else {
        _showErrorDialogWithMessage(
            context, 'An unexpected error occurred. Please try again.');
      }
    } catch (e) {
      // Catch any other unexpected errors
      Navigator.pop(context); // Close loading spinner
      print("Unknown error: $e");
      _showErrorDialogWithMessage(
          context, 'An unknown error occurred. Please try again later.');
    }
  }

  void _showErrorDialogWithMessage(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: Colors.red.withOpacity(0.8),
          title: Row(
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              const Text(
                'Oops!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 16,
              fontFamily: 'Poppins',
              color: Colors.white,
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'OK',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue[200]!, Colors.blue[300]!, Colors.blue[400]!],
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sign Up',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Enter your details below & free sign up',
                        style: TextStyle(
                          color: Color(0xFF1F1F39),
                          fontSize: 12,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Email Section
                      const Text(
                        'Your Email',
                        style: TextStyle(
                          color: Color(0xFF1F1F39),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity, // Set width to match button
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: emailController,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade900.withOpacity(0.4),
                            hintText: 'Enter your email',
                            hintStyle: const TextStyle(color: Colors.white),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Colors.blue, width: 2),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Password Section
                      const Text(
                        'Password',
                        style: TextStyle(
                          color: Color(0xFF1F1F39),
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity, // Set width to match button
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: passwordController,
                          obscureText: obscurePassword,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.grey.shade900.withOpacity(0.4),
                            hintText: 'Enter your password',
                            hintStyle: const TextStyle(color: Colors.white),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(
                                  color: Colors.blue, width: 2),
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                obscurePassword
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                color: Colors.white,
                              ),
                              onPressed: () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Terms & Conditions Section
                      Row(
                        children: [
                          Checkbox(
                            value: agreeToTerms,
                            onChanged: (bool? value) {
                              setState(() {
                                agreeToTerms = value ?? false;
                              });
                            },
                            activeColor: Colors.blue,
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _termsAndConditions(context);
                              },
                              child: Text(
                                'By creating an account you agree with our terms & conditions.',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 12,
                                  fontFamily: 'Poppins',
                                  fontWeight: FontWeight.w400,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),

                      // Create Account Button
                      Container(
                        width: double.infinity,
                        // Ensure width matches text fields
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue, // Button color
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {
                            if (agreeToTerms) {
                              signupUser();
                            } else {
                              _showErrorDialog(context);
                            }
                          },
                          child: const Text(
                            'Create Account',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Already have an account? ',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 12,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, '/loginpage');
                            },
                            child: Text(
                              'Log In',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 12,
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.w400,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
