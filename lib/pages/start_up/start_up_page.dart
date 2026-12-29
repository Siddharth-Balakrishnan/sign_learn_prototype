import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

class StartUpPage extends StatelessWidget {
  const StartUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: Stack(
          children: [
            // Background Decorative Elements - Improved
            Positioned(
              top: -80,
              right: -80,
              child: FadeInDown(
                duration: const Duration(seconds: 3),
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),

            Positioned(
              bottom: -120,
              left: -120,
              child: FadeInUp(
                duration: const Duration(seconds: 3),
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FadeInDown(
                    duration: const Duration(seconds: 1),
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: AppColors.glowShadow(AppColors.primary),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.05)),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          "assets/images/StartUp/sign_lang_logo.png",
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(Icons.sign_language_rounded,
                                size: 80, color: Colors.white);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Column(
                      children: [
                        const Text(
                          'Sign Learn',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 52,
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Master the art of silence',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 18,
                            fontFamily: 'Poppins',
                            letterSpacing: 1,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Positioned(
              left: 40,
              right: 40,
              bottom: 80,
              child: FadeInUp(
                delay: const Duration(milliseconds: 800),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, '/startpage3');
                  },
                  child: Container(
                    height: 65,
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppColors.glowShadow(AppColors.primary),
                    ),
                    child: const Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Get Started',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontFamily: 'Poppins',
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          SizedBox(width: 10),
                          Icon(Icons.arrow_forward_rounded,
                              color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
