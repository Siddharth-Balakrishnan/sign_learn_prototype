import 'package:flutter/material.dart';

class ProfileTest extends StatefulWidget {
  const ProfileTest({super.key});

  @override
  _ProfileTestState createState() => _ProfileTestState();
}

class _ProfileTestState extends State<ProfileTest> {
  int _selectedIndex = 3; // Initialize with the correct index for ProfileTest

  void _onItemTapped(int index) {
    String routeName;

    switch (index) {
      case 0:
        routeName = '/dashboard';
        break;
      case 1:
        routeName = '/testhomepage';
        break;
      case 2:
        routeName = '/quicktranslate';
        break;
      case 3:
        routeName = '/profile';
        break;
      default:
        routeName = '/dashboard'; // Default route
        break;
    }

    // Update the selected index and navigate
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pushReplacementNamed(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile Test',
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
      body: Center(
        child: Text(
          'Hi User',
          style: TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w400,
            letterSpacing: 0.34,
          ),
        ),
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),  // Rounded top-left corner
          topRight: Radius.circular(30), // Rounded top-right corner
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white.withOpacity(0.8), // Semi-transparent to blend with the background gradient
          elevation: 50, // Elevation for the bottom bar
          showSelectedLabels: false, // Hide selected labels
          showUnselectedLabels: false, // Hide unselected labels
          selectedItemColor: Colors.black, // Color of selected icon
          unselectedItemColor: Colors.grey[700], // Color of unselected icons
          type: BottomNavigationBarType.fixed, // Prevent shifting animation for four icons
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: '', // No label
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: '', // No label
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.file_copy),
              label: '', // No label
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: '', // No label
            ),
          ],
        ),
      ),
    );
  }
}
