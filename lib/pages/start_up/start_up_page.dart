import 'package:flutter/material.dart';

class StartUpPage extends StatelessWidget {
  const StartUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 375,
      height: 812,
      clipBehavior: Clip.antiAlias,
      decoration: ShapeDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.20, -0.98),
          end: Alignment(-0.2, 0.98),
          colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(0),
        ),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/StartUp/sign_lang_logo.png"),
                      // Local asset image
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                SizedBox(height: 20), // Space between image and text
                // Text with Poppins font
                Text(
                  'Sign Learn',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.34,
                  ),
                ),
              ],
            ),
          ),
          // Continue button at the bottom
          Positioned(
            left: 16,
            right: 16,
            bottom: 50, // Adjust position to move the button upwards
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/startpage3');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10), // Less rounded corners for a boxy look
                ),
                padding: EdgeInsets.zero, // Removes default padding
              ),
              child: Container(
                height: 60,
                decoration: BoxDecoration(
                  color: Color(0xFFFF6905), // Updated color
                  borderRadius: BorderRadius.circular(40), // Less rounded corners
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 20,
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.w400,
                      letterSpacing: 0.34,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
